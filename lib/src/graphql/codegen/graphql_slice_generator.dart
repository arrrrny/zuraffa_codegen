import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';

import '../../core/builder/shared/naming.dart';
import '../../core/transaction/source_formatter.dart';
import '../../plugins/emitter_support.dart';
import '../document/graphql_document.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';
import 'graphql_custom_fields_emitter.dart';
import 'graphql_data_source_emitter.dart';
import 'graphql_document_validator.dart';
import 'graphql_entity_emitter.dart';
import 'graphql_enum_emitter.dart';
import 'graphql_operation_emitter.dart';
import 'graphql_union_emitter.dart';

/// What one GraphQL slice run generates.
final class GraphqlSliceConfig {
  const GraphqlSliceConfig({
    this.typeNames,
    this.documents = const [],
    this.customFields = const {},
    this.emitDataSources = true,
    this.coreVersion,
  });

  /// Restricts the generated schema types to these names plus their
  /// reference closure; `null` generates every non-root type.
  final Set<String>? typeNames;

  /// Executable documents whose operations are emitted.
  final List<GraphqlDocument> documents;

  /// Typed custom-field declarations, entity name → (field → Dart type).
  final Map<String, Map<String, String>> customFields;

  /// Whether each operation also gets its datasource/repository/fake file.
  final bool emitDataSources;

  /// The consumer's pinned `zuraffa_core` version, when known.
  final String? coreVersion;
}

/// One generated file: its path relative to the output root, and its bytes.
final class GraphqlGeneratedFile {
  const GraphqlGeneratedFile(this.path, this.content);

  /// Path relative to the output root (`types/product.dart`).
  final String path;

  /// The Dart source.
  final String content;
}

/// Composes the GraphQL emitters into the file set of one slice.
///
/// Every schema type the slice names is emitted exactly once, with its
/// siblings imported by relative URI, so the result is a self-contained
/// library set: the golden gate pins its bytes and the compiles-clean gate
/// resolves and analyzes it.
final class GraphqlSliceGenerator {
  GraphqlSliceGenerator({required this.schema, TypeMapper? typeMapper})
    : typeMapper = typeMapper ?? TypeMapper();

  /// The schema the slice is generated from.
  final GraphQLSchema schema;

  /// The scalar/composite mapping shared by every emitter.
  final TypeMapper typeMapper;

  /// Generates the slice described by [config].
  List<GraphqlGeneratedFile> generate(GraphqlSliceConfig config) {
    final operationEmitter = GraphqlOperationEmitter(
      schema: schema,
      typeMapper: typeMapper,
      coreVersion: config.coreVersion,
    );
    // Fail closed before emitting: reject any document that spreads a type the
    // schema does not declare or a spread impossible on its parent, so a dead
    // operation never reaches the operation library (issue #2179).
    GraphqlDocumentValidator(schema: schema).validateAll(config.documents);
    // operation + referenced type names, computed before types are emitted so
    // the closure contains everything the operation libraries import.
    final operations = <(GraphqlOperationNode, GraphqlDocument, Set<String>)>[];
    for (final document in config.documents) {
      for (final operation in document.operations) {
        operations.add((
          operation,
          document,
          operationEmitter.referencedTypes(
            operation,
            fragments: document.fragments,
          ),
        ));
      }
    }

    final included = _closure(config, operations);
    final files = <GraphqlGeneratedFile>[];

    for (final name in included) {
      final type = schema.getType(name)!;
      final path = _typePath(name);
      final partName = _partName(path);
      final imports = {
        for (final reference in _memberNames(type))
          if (_isGenerated(reference) && reference != name)
            reference: _relative(path, _typePath(reference)),
      };
      final Library? library = switch (type) {
        GraphQLObjectType() => GraphqlEntityEmitter(
          typeMapper: typeMapper,
          coreVersion: config.coreVersion,
        ).emitObject(type, partName: partName, imports: imports),
        GraphQLInputObjectType() => GraphqlEntityEmitter(
          typeMapper: typeMapper,
          coreVersion: config.coreVersion,
        ).emitInput(type, partName: partName, imports: imports),
        GraphQLEnumType() => const GraphqlEnumEmitter().emit(type),
        GraphQLUnionType() => GraphqlUnionEmitter(
          typeMapper: typeMapper,
          coreVersion: config.coreVersion,
        ).emit(type, partName: partName, imports: imports),
        GraphQLInterfaceType() => GraphqlEntityEmitter(
          typeMapper: typeMapper,
          coreVersion: config.coreVersion,
        ).emitObject(type, partName: partName, imports: imports),
        _ => null,
      };
      if (library != null) {
        files.add(
          GraphqlGeneratedFile(
            path,
            _stripRedundantGraphqlAnnotation(
              _render(library),
              config.coreVersion,
            ),
          ),
        );
      }
    }

    // Sort the custom-field declarations by key: the emitted file set must
    // not depend on map insertion order (deterministic output).
    final customFieldEntries = config.customFields.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final entry in customFieldEntries) {
      final type = schema.getType(entry.key);
      if (type is! GraphQLObjectType) {
        throw ArgumentError(
          "customFields declared for '${entry.key}', which the schema does "
          'not declare as an object type.',
        );
      }
      final path = _customFieldsPath(entry.key);
      files.add(
        GraphqlGeneratedFile(
          path,
          _render(
            GraphqlCustomFieldsEmitter(
              typeMapper: typeMapper,
              coreVersion: config.coreVersion,
            ).emit(
              type,
              // The emitter declares one getter per field in map order, so
              // the inner map is sorted too — file bytes must be stable.
              Map<String, String>.fromEntries(
                entry.value.entries.toList()
                  ..sort((a, b) => a.key.compareTo(b.key)),
              ),
              partName: _partName(path),
              imports: {entry.key: _relative(path, _typePath(entry.key))},
            ),
          ),
        ),
      );
    }

    for (final (operation, document, referenced) in operations) {
      final operationPath = _operationPath(operation.name);
      files.add(
        GraphqlGeneratedFile(
          operationPath,
          _render(
            operationEmitter.emit(
              operation,
              fragments: document.fragments,
              partName: _partName(operationPath),
              imports: {
                for (final name in referenced)
                  if (_isGenerated(name))
                    name: _relative(operationPath, _typePath(name)),
              },
            ),
          ),
        ),
      );
      if (config.emitDataSources) {
        final dataSourcePath = _dataSourcePath(operation.name);
        files.add(
          GraphqlGeneratedFile(
            dataSourcePath,
            _render(
              const GraphqlDataSourceEmitter().emit(
                operationName: operation.name,
                operationImport: _relative(dataSourcePath, operationPath),
                operationConstant: '${_fieldBase(operation.name)}Operation',
                hasVariables: operation.variables.isNotEmpty,
                subscription:
                    operation.kind == GraphqlDocumentKind.subscription,
              ),
            ),
          ),
        );
      }
    }

    return files;
  }

  /// Strips the redundant `zorphy_annotation` import from a generated type file
  /// when `zuraffa_core` supplies the archetypes the file uses.
  ///
  /// Precedent: the axis emitters' `_stripRedundantZorroAnnotation` (#2004),
  /// which the graphql slice never routed through. The umbrella re-exports the
  /// zorphy surface (entity/value/union) from dev.68 but withholds `Field` from
  /// dev.72, so below dev.72 the whole annotation import is redundant once the
  /// kernel barrel is imported; from dev.72 the import is still required for
  /// `ZorphyField` and only the non-`ZorphyField` files are stripped.
  static String _stripRedundantGraphqlAnnotation(
    String emitted,
    String? coreVersion,
  ) {
    if (coreVersion == null) return emitted;
    if (!emitted.contains("import 'package:zuraffa_core/zuraffa_core.dart';")) {
      return emitted;
    }
    const zorroImport =
        "import 'package:zorphy_annotation/zorphy_annotation.dart';\n";
    if (!emitted.contains(zorroImport)) return emitted;
    final version = Version.parse(coreVersion.trim());
    if (version >= Version(8, 0, 0, pre: 'dev.72') &&
        emitted.contains('ZorphyField(')) {
      return emitted; // `Field` is withheld from the umbrella; the import is required.
    }
    return emitted.replaceAll(zorroImport, '');
  }

  /// Every generated type when `typeNames` is null (the documented
  /// "generate all"), else the seeds plus every type they reference, in
  /// schema order.
  Set<String> _closure(
    GraphqlSliceConfig config,
    List<(GraphqlOperationNode, GraphqlDocument, Set<String>)> operations,
  ) {
    final included = <String>{};
    if (config.typeNames == null) {
      for (final name in schema.types.keys) {
        if (_isGenerated(name)) included.add(name);
      }
      return included;
    }
    // A type name the schema does not declare is a hard error, not a silent
    // no-op: dropping it hides a config typo in a generated slice.
    for (final name in config.typeNames ?? const <String>[]) {
      if (!schema.types.containsKey(name)) {
        throw ArgumentError(
          'GraphqlSliceConfig.typeNames contains "$name", which the schema '
          'does not declare.',
        );
      }
    }
    final queue = <String>[
      ...?config.typeNames,
      ...config.customFields.keys,
      for (final (_, _, referenced) in operations) ...referenced,
    ];
    while (queue.isNotEmpty) {
      final name = queue.removeLast();
      final type = schema.getType(name);
      // Only generated types are emitted: the query/mutation/subscription
      // roots and scalars are not generated types and must not enter the
      // closure (a root emitted as an entity is wrong, a scalar never makes a
      // file anyway).
      if (type == null || !_isGenerated(name)) continue;
      if (!included.add(name)) continue;
      queue.addAll(_referencedNames(type));
    }
    return {
      for (final name in schema.types.keys)
        if (included.contains(name)) name,
    };
  }

  /// The generated type names [type] names in its members.
  Iterable<String> _referencedNames(GraphQLType type) sync* {
    Iterable<String> ofFields(Iterable<GraphQLField> fields) sync* {
      for (final field in fields) {
        // A deprecated field is omitted from the emitted contract, so the
        // types only it references are not needed and must not be pulled into
        // the slice. (Args/input fields carry no deprecation in this model.)
        if (field.isDeprecated) continue;
        yield field.type.innerType.name;
        for (final arg in field.args) {
          yield arg.type.innerType.name;
        }
      }
    }

    switch (type) {
      case GraphQLObjectType():
        yield* ofFields(type.fields);
      case GraphQLInterfaceType():
        yield* ofFields(type.fields);
      case GraphQLInputObjectType():
        for (final field in type.inputFields) {
          yield field.type.innerType.name;
        }
      case GraphQLUnionType():
        yield* type.possibleTypes;
      case GraphQLEnumType() || GraphQLScalarType():
        break;
    }
  }

  /// The generated type names [type]'s emitted members actually reference.
  ///
  /// Distinct from [_referencedNames], which keeps the generation closure
  /// whole: a field ARGUMENT type must be generated but is never named by the
  /// emitted contract, so importing it would be an unused import.
  Iterable<String> _memberNames(GraphQLType type) sync* {
    Iterable<String> ofFields(Iterable<GraphQLField> fields) sync* {
      for (final field in fields) {
        if (field.isDeprecated) continue;
        yield field.type.innerType.name;
      }
    }

    switch (type) {
      case GraphQLObjectType():
        yield* ofFields(type.fields);
      case GraphQLInterfaceType():
        yield* ofFields(type.fields);
      case GraphQLInputObjectType():
        for (final field in type.inputFields) {
          yield field.type.innerType.name;
        }
      case GraphQLUnionType():
        yield* type.possibleTypes;
      case GraphQLEnumType() || GraphQLScalarType():
        break;
    }
  }

  bool _isGenerated(String name) {
    if (!schema.types.containsKey(name)) return false;
    if (name.startsWith('__')) return false;
    if (name == schema.queryTypeName ||
        name == schema.mutationTypeName ||
        name == schema.subscriptionTypeName) {
      return false;
    }
    return schema.getType(name) is! GraphQLScalarType;
  }

  static String _typePath(String name) => 'types/${snakeCase(name)}.dart';

  static String _customFieldsPath(String name) =>
      'custom_fields/${snakeCase(name)}_custom_fields.dart';

  static String _operationPath(String name) =>
      'operations/${snakeCase(name)}_operation.dart';

  static String _dataSourcePath(String name) =>
      'datasources/${snakeCase(name)}_data_source.dart';

  static String _fieldBase(String name) => DartTypeNamer.fieldName(name);

  static String _partName(String path) =>
      '${p.url.basenameWithoutExtension(path)}.zorphy.dart';

  static String _relative(String from, String to) {
    final relative = p.url.relative(to, from: p.url.dirname(from));
    return relative.startsWith('.') ? relative : './$relative';
  }

  static String _render(Library library) {
    final seen = <String>{};
    final deduped = Library((b) {
      if (library.name != null) b.name = library.name;
      b.comments.addAll(library.comments);
      b.docs.addAll(library.docs);
      b.annotations.addAll(library.annotations);
      if (library.generatedByComment != null) {
        b.generatedByComment = library.generatedByComment;
      }
      b.ignoreForFile.addAll(library.ignoreForFile);
      b.directives.addAll(
        library.directives.where(
          (d) =>
              d.type != DirectiveType.import ||
              d.as != null ||
              d.show.isNotEmpty ||
              d.hide.isNotEmpty ||
              seen.add(d.url),
        ),
      );
      b.body.addAll(library.body);
    });
    return '$generatedFileHeader\n\n${const DartFormatterSeam().formatDart(deduped.accept(DartEmitter()).toString())}';
  }
}
