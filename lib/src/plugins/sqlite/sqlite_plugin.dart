/// `SqlitePlugin` — typed SQLite `DataSource` emission.
///
/// For every [EntityDescriptor] it plans a
/// `sqlite_<entity>_data_source.dart` whose `Sqlite<Entity>DataSource` exposes
/// a typed accessor per field (the entity's columns) and a CRUD surface over a
/// `ZfaStore`-shaped backend. Emission is 100% `package:code_builder` and
/// deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/type_library_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// The typed SQLite data-source emitter.
final class SqlitePlugin extends ZuraffaCodegenPlugin {
  /// Creates a SQLite plugin for [entities].
  SqlitePlugin({required this.entities, this.root});

  /// The entities to emit a typed SQLite data source for.
  final List<EntityDescriptor> entities;

  /// The package root non-core field types are resolved against, or null to
  /// rely on the entity's own imports. [plan] falls back to the root of the
  /// session [GenerationContext] when this is null, which is how the CLI
  /// resolves a non-core field type's import.
  final String? root;

  @override
  String get id => 'sqlite';

  @override
  String get name => 'v8 SQLite data source emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final sessionRoot = root ?? _rootFrom(context);
    // Resolve every distinct non-core field type across the entities once, so
    // each emitted data source imports the library that declares its types
    // (the old emission omitted the import and left the type undefined).
    final typeToUri = <String, String>{};
    if (sessionRoot != null) {
      final requested = <String>{};
      for (final entity in entities) {
        for (final field in entity.fields) {
          for (final name in _typeIdentifiers(field.valueType)) {
            if (name == entity.name) continue; // entity imported relatively
            requested.add(name);
          }
        }
      }
      if (requested.isNotEmpty) {
        final resolution = await TypeLibraryResolver(root: sessionRoot)
            .resolve(requested);
        if (resolution.ambiguous.isNotEmpty) {
          throw ZfaMisuseError(
            'field type(s) declared by multiple libraries: '
            '${resolution.ambiguous.entries.map((e) => '${e.key} (${e.value.join(', ')})').join(', ')}',
            fixHint:
                'keep one declaration of each field type reachable from the '
                'app, or alias the import you mean',
          );
        }
        typeToUri.addAll(resolution.imports);
      }
    }
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path:
              'lib/src/data/datasources/sqlite_${entity.snakeName}_data_source.dart',
          spec: _sqliteDataSource(entity, _importsFor(entity, typeToUri)),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The session root when the context's filesystem is a rooted disk
  /// filesystem, else null. The CLI builds a rooted context, so non-core field
  /// types resolve there without any wiring change; an in-memory context
  /// carries no root and relies on the entity's own imports.
  String? _rootFrom(GenerationContext context) {
    final fs = context.fileSystem;
    return fs is DefaultFileSystem ? fs.root : null;
  }

  static final RegExp _typeIdentifier = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');

  /// The type identifiers [type] names (`ZfaMoney?`, `Map<String, Money>`).
  static Set<String> _typeIdentifiers(String type) => {
    for (final match in _typeIdentifier.allMatches(type)) match.group(0)!,
  };

  /// The import URIs for [entity]'s non-core field types, resolved in
  /// [typeToUri]. The entity itself is imported relatively and skipped.
  static Set<String> _importsFor(
    EntityDescriptor entity,
    Map<String, String> typeToUri,
  ) {
    final uris = <String>{};
    for (final field in entity.fields) {
      for (final name in _typeIdentifiers(field.valueType)) {
        if (name == entity.name) continue;
        final uri = typeToUri[name];
        if (uri != null) uris.add(uri);
      }
    }
    return uris;
  }

  /// The accessor method name for [field], renamed when it collides with a
  /// generated member (`row` map field, `_store`, the `get`/`upsert` methods)
  /// so the class does not get a duplicate definition.
  static String _accessorName(String field, Set<String> reserved) {
    if (!reserved.contains(field)) return field;
    final base = 'column${field[0].toUpperCase()}${field.substring(1)}';
    var candidate = base;
    var i = 1;
    while (reserved.contains(candidate)) {
      candidate = '${base}_$i';
      i++;
    }
    return candidate;
  }

  /// Escapes [value] for embedding inside a single-quoted Dart string literal
  /// that becomes a column key: an unescaped `$` would be read as string
  /// interpolation and the emitted file would not compile.
  static String _escapeDartKey(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$');

  Library _sqliteDataSource(EntityDescriptor entity, Set<String> importUris) {
    // One typed column accessor per field: the column name is the field name.
    // A field named like a generated member (`row`, `get`, `upsert`, `_store`)
    // gets a renamed accessor so it does not duplicate that member
    // (`duplicate_definition`); an `Object?` field drops the redundant
    // `as Object?` cast (`unnecessary_cast`); and the column key is
    // string-escaped so a `$` in the field name stays a literal.
    final reserved = <String>{'_store', 'row', 'get', 'upsert'};
    final columnMethods = <Method>[];
    for (final field in entity.fields) {
      final name = _accessorName(field.name, reserved);
      reserved.add(name);
      final cast = field.valueType == 'Object?' ? '' : ' as ${field.valueType}';
      columnMethods.add(
        method(
          name: name,
          returns: refer(field.valueType),
          body: "return row['${_escapeDartKey(field.name)}']$cast;",
        ),
      );
    }

    final upsertMethod = method(
      name: 'upsert',
      returns: refer('void'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'value'
            ..type = refer(entity.name),
        ),
      ],
      body: '_store.upsert<${entity.name}>(${entity.name}.descriptor, value);',
    );

    final getMethod = method(
      name: 'get',
      returns: refer('${entity.name}?'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'key'
            ..type = refer('Object'),
        ),
      ],
      body:
          'return _store.read<${entity.name}>(${entity.name}.descriptor, key);',
    );

    return Library((b) {
      // The non-core field types' libraries first, then the entity's own
      // library: the descriptor the store resolves the type through is a member
      // of the generated class, and no facade re-exports it.
      for (final uri in importUris) {
        b.directives.add(Directive.import(uri));
      }
      b.directives.add(
        Directive.import(
          '../../domain/entities/${entity.snakeName}/${entity.snakeName}.dart',
        ),
      );
      b.body.add(
        finalClass(
          name: 'Sqlite${entity.name}DataSource',
          fields: [
            finalField(name: '_store', type: core('ZfaStore')),
            finalField(name: 'row', type: refer('Map<String, Object?>')),
          ],
          methods: [...columnMethods, upsertMethod, getMethod],
          constructors: [
            Constructor((c) {
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = '_store'
                    ..toThis = true,
                ),
              );
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'row'
                    ..toThis = true,
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}
