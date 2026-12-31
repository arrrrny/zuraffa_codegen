import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/spec_library.dart';
import '../document/graphql_document.dart';
import '../document/graphql_document_printer.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';
part 'graphql_operation_emitter_part.dart';
part 'graphql_operation_dart_types.dart';

/// Emits one typed `GraphqlOperation<TVariables, TData>` library from a parsed
/// GraphQL operation.
///
/// The library declares, as Zorphy v3 archetypes:
///
/// * `$<Op>Variables` (`@ZorphyValue`) from the operation's variable
///   declarations, when it has any;
/// * `$<Op>Data` and one nested `@ZorphyValue` per selected object path,
///   mirroring the selection set.
///
/// and then the pre-printed document, its SHA-256 APQ hash, and the
/// `GraphqlOperation` constant wiring `encodeVariables` (the variables DTO's
/// `toWire`) to `decodeData` (the data DTO's generated `fromWire` boundary
/// codec). A field whose selected type is a GraphQL union is typed as the
/// emitted sealed union root (`<Union>`), so its `fromWire` decodes through the
/// union's `__typename` codec and the mock seeds it — no consumer cast
/// (zuraffa_codegen#1983).
///
/// Output is 100% `package:code_builder`.
class GraphqlOperationEmitter {
  GraphqlOperationEmitter({
    required this.schema,
    required this.typeMapper,
    this.coreVersion,
  });

  /// The schema the operation is typed against.
  final GraphQLSchema schema;

  /// Maps GraphQL types to Dart type strings.
  final TypeMapper typeMapper;

  /// The consumer's pinned `zuraffa_core` version, when known.
  final String? coreVersion;

  /// Emits the operation library.
  ///
  /// [partName] is the generated `<operation>.zorphy.dart` part; [imports]
  /// are sibling generated libraries this operation names (enums, entities),
  /// keyed by URI.
  ///
  /// Throws [ArgumentError] naming the field for an unknown field, a leaf
  /// selection on an object, or a selection on a scalar; and
  /// [GraphqlDocumentError] for an undeclared fragment.
  Library emit(
    GraphqlOperationNode operation, {
    required Map<String, GraphqlFragmentNode> fragments,
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final root = _rootType(operation.kind);
    final document = GraphqlDocumentPrinter.print(operation, fragments);
    final apqHash = GraphqlDocumentPrinter.apqHash(document);
    final classBase = TypeMapper.className(operation.name);
    final fieldBase = DartTypeNamer.fieldName(operation.name);
    final dataClass = '${classBase}Data';

    final memberTypes = <String>{};
    final classes = <Class>[
      if (operation.variables.isNotEmpty)
        _variablesClass(classBase, operation, memberTypes),
      ..._dataClasses(
        operation: operation,
        fragments: fragments,
        root: root,
        classBase: classBase,
        memberTypes: memberTypes,
      ),
    ];

    final variablesType = operation.variables.isEmpty
        ? 'Map<String, Object?>'
        : '${classBase}Variables';
    final operationType = 'GraphqlOperation<$variablesType, $dataClass>';

    return Library(
      (b) => b
        ..directives.add(Directive.import(zorphyRootAnnotationUri(coreVersion)))
        ..directives.addAll([
          for (final uri in typeMapper.packageImportsFor(memberTypes))
            Directive.import(uri),
        ])
        ..directives.add(Directive.import(SpecUrls.zuraffaGraphql))
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.addAll([
          ...classes,
          Field(
            (f) => f
              ..name = '${fieldBase}Document'
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = literalString(document, raw: true).code,
          ),
          Field(
            (f) => f
              ..name = '${fieldBase}ApqHash'
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = literalString(apqHash).code,
          ),
          Field(
            (f) => f
              ..name = '${fieldBase}Operation'
              ..modifier = FieldModifier.constant
              ..type = refer(operationType)
              ..assignment = refer(operationType).call([], {
                'document': refer('${fieldBase}Document'),
                'operationName': literalString(operation.name),
                if (operation.kind != GraphqlDocumentKind.query)
                  'kind': refer('GraphqlOperationKind')
                      .property(operation.kind.name),
                if (operation.variables.isNotEmpty)
                  'encodeVariables': refer('_encode${classBase}Variables'),
                'decodeData': refer(dataClass).property('fromWire'),
              }).code,
          ),
          if (operation.variables.isNotEmpty)
            Method(
              (m) => m
                ..name = '_encode${classBase}Variables'
                ..returns = refer('Map<String, Object?>')
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'variables'
                      ..type = refer('${classBase}Variables'),
                  ),
                )
                ..lambda = true
                ..body = refer('variables').property('toWire').call([]).code,
            ),
        ]),
    );
  }

  /// The generated type names [operation]'s library references, and so must
  /// import: variable types (input objects and enums) and every selected enum
  /// leaf. Nested selection classes live in the same library; a union field
  /// is typed as the emitted sealed union root — a referenced generated type
  /// from another library — so it adds an import.
  ///
  /// Throws the same errors as [emit] for an unknown field or fragment.
  Set<String> referencedTypes(
    GraphqlOperationNode operation, {
    required Map<String, GraphqlFragmentNode> fragments,
  }) {
    final names = <String>{};
    void collectNamed(GraphQLType type) {
      if (type is GraphQLNonNullType) return collectNamed(type.ofType);
      if (type is GraphQLListType) return collectNamed(type.ofType);
      if (type is! GraphQLScalarType) names.add(type.name);
    }

    for (final variable in operation.variables) {
      collectNamed(_parseTypeReference(variable.type));
    }

    void walk(GraphQLType type, GraphqlSelectionSet selection) {
      for (final entry in _flattenFields(type, selection, fragments)) {
        final field = entry.node;
        // `__typename` is an introspection scalar, never a named generated
        // type; aliased or not it contributes no import (#2193).
        if (field.name == '__typename') continue;
        final inner = _fieldOf(type, field.name).type.innerType;
        final nested = field.selection;
        if (nested == null) {
          if (inner is GraphQLEnumType) names.add(inner.name);
          continue;
        }
        if (inner is GraphQLUnionType) {
          // #1983: the sealed union root is a referenced generated type — the
          // operation imports its library and the slice closure generates it.
          names.add(inner.name);
          continue;
        }
        if (inner is GraphQLObjectType || inner is GraphQLInterfaceType) {
          walk(inner, nested);
        }
      }
    }

    walk(_rootType(operation.kind), operation.selection);
    return names;
  }

  GraphQLType _rootType(GraphqlDocumentKind kind) {
    final root = switch (kind) {
      GraphqlDocumentKind.query => schema.getQueryType(),
      GraphqlDocumentKind.mutation => schema.getMutationType(),
      GraphqlDocumentKind.subscription => schema.getSubscriptionType(),
    };
    if (root == null) {
      throw ArgumentError(
        'The schema declares no ${kind.name} root type for this operation.',
      );
    }
    return root;
  }

  Class _variablesClass(
    String classBase,
    GraphqlOperationNode operation,
    Set<String> memberTypes,
  ) {
    return _valueClass('\$${classBase}Variables', [
      for (final variable in operation.variables)
        _Getter(
          TypeMapper.fieldName(variable.name),
          _dartType(_parseTypeReference(variable.type)),
          wireName: TypeMapper.wireName(variable.name),
        ),
    ], memberTypes);
  }

  /// The root data class and one nested class per selected object path.
  static List<_FlattenedField> _flattenFields(
    GraphQLType type,
    GraphqlSelectionSet selection,
    Map<String, GraphqlFragmentNode> fragments, {
    Set<String>? activeFragments,
  }) {
    final active = activeFragments ?? <String>{};
    final byKey = <String, _FlattenedField>{};
    void collect(GraphqlSelectionSet set, {required bool conditional}) {
      for (final node in set.selections) {
        switch (node) {
          case GraphqlFieldNode():
            final fieldConditional =
                conditional || _hasConditionalDirective(node);
            final prior = byKey[node.responseKey];
            if (prior == null) {
              byKey[node.responseKey] = _FlattenedField(node, fieldConditional);
            } else {
              final bothHaveSub =
                  prior.node.selection != null && node.selection != null;
              GraphqlFieldNode merged;
              if (bothHaveSub && prior.conditional != fieldConditional) {
                // Mixed conditional: the merged field is unconditional (AND is
                // false) but the conditional occurrence's sub-fields may be
                // omitted by the server, so they must be tagged nullable
                // (#2193 finding 1). Rebuild the merged sub-selection with the
                // conditional occurrence's plain fields carrying the directive,
                // in the original prior-then-node order; the field itself takes
                // the unconditional occurrence's directives.
                final condField = prior.conditional ? prior.node : node;
                final condDirective = _conditionalDirective(
                  condField.directives,
                );
                GraphqlSelectionSet tagCond(GraphqlSelectionSet sel) =>
                    GraphqlSelectionSet([
                      for (final s in sel.selections)
                        s is GraphqlFieldNode
                            ? GraphqlFieldNode(
                                name: s.name,
                                alias: s.alias,
                                arguments: s.arguments,
                                directives: _withDirective(
                                  s.directives,
                                  condDirective,
                                ),
                                selection: s.selection,
                              )
                            : s,
                    ]);
                final mergedPrior = prior.conditional
                    ? tagCond(prior.node.selection!)
                    : prior.node.selection!;
                final mergedNodeSel = fieldConditional
                    ? tagCond(node.selection!)
                    : node.selection!;
                merged = GraphqlFieldNode(
                  name: prior.node.name,
                  alias: prior.node.alias,
                  arguments: prior.node.arguments,
                  directives: prior.conditional
                      ? node.directives
                      : prior.node.directives,
                  selection: GraphqlSelectionSet([
                    ...mergedPrior.selections,
                    ...mergedNodeSel.selections,
                  ]),
                );
              } else if (bothHaveSub) {
                merged = GraphqlFieldNode(
                  name: prior.node.name,
                  alias: prior.node.alias,
                  arguments: prior.node.arguments,
                  directives: prior.node.directives,
                  selection: GraphqlSelectionSet([
                    ...prior.node.selection!.selections,
                    ...node.selection!.selections,
                  ]),
                );
              } else {
                merged = prior.node;
              }
              // An unconditional occurrence guarantees presence, so the merged
              // field is unconditional unless every occurrence was conditional.
              byKey[node.responseKey] = _FlattenedField(
                merged,
                prior.conditional && fieldConditional,
              );
            }
          case GraphqlFragmentSpreadNode():
            final fragment = fragments[node.name];
            if (fragment == null) {
              throw GraphqlDocumentError(
                "Fragment '${node.name}' is spread but never declared.",
              );
            }
            if (active.contains(node.name)) {
              throw FormatException('cyclic fragment spread: ${node.name}');
            }
            if (_appliesTo(type, fragment.onType)) {
              active.add(node.name);
              collect(
                fragment.selection,
                conditional:
                    conditional || _isNarrowerSelection(type, fragment.onType),
              );
              active.remove(node.name);
            }
          case GraphqlInlineFragmentNode():
            if (node.onType.isEmpty || _appliesTo(type, node.onType)) {
              collect(
                node.selection,
                conditional:
                    conditional ||
                    (node.onType.isNotEmpty &&
                        _isNarrowerSelection(type, node.onType)),
              );
            }
        }
      }
    }

    collect(selection, conditional: false);
    return byKey.values.toList();
  }

  /// Whether [node] carries an `@include` or `@skip` directive, which lets the
  /// server omit the field from the response.
  static bool _hasConditionalDirective(GraphqlFieldNode node) =>
      node.directives.any(_isConditionalDirective);

  static bool _isConditionalDirective(String directive) {
    final open = directive.indexOf('(');
    final name = open < 0
        ? directive.substring(1)
        : directive.substring(1, open);
    return name == 'include' || name == 'skip';
  }

  /// The first `@include`/`@skip` directive in [directives], or null when the
  /// node carries none — e.g. a field made conditional by a narrower fragment
  /// rather than by a directive.
  static String? _conditionalDirective(List<String> directives) {
    for (final d in directives) {
      if (_isConditionalDirective(d)) return d;
    }
    return null;
  }

  /// [directives] with [directive] appended, or [directives] unchanged when it
  /// is null — tags a merged duplicate field's conditional sub-fields (#2193).
  static List<String> _withDirective(
    List<String> directives,
    String? directive,
  ) => directive == null ? directives : [...directives, directive];

  /// Whether a selection on [onType] is conditional relative to a selection
  /// over [type]: it is guaranteed only when [type] is exactly [onType] or a
  /// concrete type implementing [onType]; otherwise the runtime value may be a
  /// different possible type and the fields are absent (#2193).
  static bool _isNarrowerSelection(GraphQLType type, String onType) {
    if (type.name == onType) return false;
    if (type is GraphQLObjectType && type.interfaces.contains(onType)) {
      return false;
    }
    return true;
  }

  /// Whether a fragment conditioned on [onType] contributes fields to a
  /// selection over [type].
  static bool _appliesTo(GraphQLType type, String onType) {
    if (type.name == onType) return true;
    if (type is GraphQLObjectType) return type.interfaces.contains(onType);
    if (type is GraphQLInterfaceType) {
      return type.possibleTypes.contains(onType);
    }
    return false;
  }
}
