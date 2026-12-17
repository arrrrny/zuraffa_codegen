import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../document/graphql_document.dart';
import '../document/graphql_document_printer.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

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
/// codec). A field whose selected type is a GraphQL union is carried as its
/// raw `Object` map: the union root's `fromGraphqlWire` owns that decode, and
/// guessing one member here would be wrong for every other member.
///
/// Output is 100% `package:code_builder`.
class GraphqlOperationEmitter {
  GraphqlOperationEmitter({required this.schema, required this.typeMapper});

  /// The schema the operation is typed against.
  final GraphQLSchema schema;

  /// Maps GraphQL types to Dart type strings.
  final TypeMapper typeMapper;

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
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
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
  /// leaf. Nested selection classes live in the same library, and a union
  /// field is carried as a raw map, so neither adds an import.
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
      for (final field in _flattenFields(type, selection, fragments)) {
        if (field.responseKey == '__typename') continue;
        final inner = _fieldOf(type, field.name).type.innerType;
        final nested = field.selection;
        if (nested == null) {
          if (inner is GraphQLEnumType) names.add(inner.name);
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
  List<Class> _dataClasses({
    required GraphqlOperationNode operation,
    required Map<String, GraphqlFragmentNode> fragments,
    required GraphQLType root,
    required String classBase,
    required Set<String> memberTypes,
  }) {
    final classes = <Class>[];
    void walk(
      GraphQLType type,
      GraphqlSelectionSet selection,
      String className,
    ) {
      final fields = _flattenFields(type, selection, fragments);
      final getters = <_Getter>[];
      final nested = <(String, GraphQLType, GraphqlSelectionSet)>[];
      for (final field in fields) {
        // `__typename` is not a schema field of the typed class: a getter
        // named `__typename` makes zorphy derive a private `_$__typename`
        // named parameter, which no constructor can declare. The wire map
        // keeps it for the union discriminator, which reads it directly.
        if (field.responseKey == '__typename') continue;
        final declared = _fieldOf(type, field.name);
        final fieldType = declared.type;
        final selectionSet = field.selection;
        final inner = fieldType.innerType;
        final dartName = TypeMapper.fieldName(field.responseKey);
        if (selectionSet == null) {
          if (inner is GraphQLObjectType ||
              inner is GraphQLInterfaceType ||
              inner is GraphQLUnionType) {
            throw ArgumentError(
              "Field '${field.name}' on ${type.name} is a composite and needs "
              'a selection set.',
            );
          }
          getters.add(
            _Getter(
              dartName,
              _dartType(fieldType),
              wireName: TypeMapper.wireName(field.responseKey),
            ),
          );
          continue;
        }
        if (inner is GraphQLUnionType) {
          // The union root's `fromGraphqlWire` owns this decode.
          getters.add(
            _Getter(
              dartName,
              _wrap(fieldType, 'Object'),
              wireName: TypeMapper.wireName(field.responseKey),
            ),
          );
          continue;
        }
        if (inner is GraphQLObjectType || inner is GraphQLInterfaceType) {
          final nestedName =
              '$className${TypeMapper.className(field.responseKey)}';
          getters.add(
            _Getter(
              dartName,
              _wrap(fieldType, nestedName),
              wireName: TypeMapper.wireName(field.responseKey),
            ),
          );
          nested.add((nestedName, inner, selectionSet));
          continue;
        }
        throw ArgumentError(
          "Field '${field.name}' on ${type.name} is a leaf but carries a "
          'selection set.',
        );
      }
      classes.add(_valueClass(className, getters, memberTypes));
      for (final entry in nested) {
        walk(entry.$2, entry.$3, entry.$1);
      }
    }

    walk(root, operation.selection, '\$${classBase}Data');
    return classes;
  }

  /// Flattens fragment spreads and inline fragments into the field list that
  /// applies to [type], merged by response key.
  static List<GraphqlFieldNode> _flattenFields(
    GraphQLType type,
    GraphqlSelectionSet selection,
    Map<String, GraphqlFragmentNode> fragments,
  ) {
    final byKey = <String, GraphqlFieldNode>{};
    void collect(GraphqlSelectionSet set) {
      for (final node in set.selections) {
        switch (node) {
          case GraphqlFieldNode():
            final prior = byKey[node.responseKey];
            if (prior == null) {
              byKey[node.responseKey] = node;
            } else if (prior.selection != null && node.selection != null) {
              // GraphQL merges duplicate response keys: `{ p { id } p { name } }`
              // selects both fields of `p`, not only the first selection set.
              byKey[node.responseKey] = GraphqlFieldNode(
                name: prior.name,
                alias: prior.alias,
                arguments: prior.arguments,
                directives: prior.directives,
                selection: GraphqlSelectionSet([
                  ...prior.selection!.selections,
                  ...node.selection!.selections,
                ]),
              );
            }
          case GraphqlFragmentSpreadNode():
            final fragment = fragments[node.name];
            if (fragment == null) {
              throw GraphqlDocumentError(
                "Fragment '${node.name}' is spread but never declared.",
              );
            }
            if (_appliesTo(type, fragment.onType)) {
              collect(fragment.selection);
            }
          case GraphqlInlineFragmentNode():
            if (node.onType.isEmpty || _appliesTo(type, node.onType)) {
              collect(node.selection);
            }
        }
      }
    }

    collect(selection);
    return byKey.values.toList();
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

  GraphQLField _fieldOf(GraphQLType type, String name) {
    GraphQLField? declaredOn(GraphQLType on) {
      final fields = switch (on) {
        GraphQLObjectType() => on.fields,
        GraphQLInterfaceType() => on.fields,
        _ => null,
      };
      if (fields == null) return null;
      for (final field in fields) {
        if (field.name == name) return field;
      }
      return null;
    }

    if (type is! GraphQLObjectType && type is! GraphQLInterfaceType) {
      throw ArgumentError(
        "Cannot select '$name' on ${type.name}: it is not a composite type.",
      );
    }
    final declared = declaredOn(type);
    if (declared != null) return declared;
    if (type is GraphQLInterfaceType) {
      // An inline fragment on a possible type may select a field only the
      // concrete type declares (`... on Product { title }`).
      for (final possible in type.possibleTypes) {
        final member = schema.getType(possible);
        if (member == null) continue;
        final field = declaredOn(member);
        if (field != null) return field;
      }
    }
    throw ArgumentError("The schema has no field '$name' on ${type.name}.");
  }

  /// Parses a variable's GraphQL type reference text (`[ID!]!`) against the
  /// schema.
  GraphQLType _parseTypeReference(String text) {
    var index = 0;
    GraphQLType parse() {
      final GraphQLType inner;
      if (text.startsWith('[', index)) {
        index += 1;
        inner = GraphQLListType(ofType: parse());
        if (!text.startsWith(']', index)) {
          throw ArgumentError("Malformed type reference '$text'.");
        }
        index += 1;
      } else {
        final match = RegExp(r'[_A-Za-z][_0-9A-Za-z]*')
            .matchAsPrefix(text, index);
        if (match == null) {
          throw ArgumentError("Malformed type reference '$text'.");
        }
        index = match.end;
        final name = match.group(0)!;
        inner =
            schema.getType(name) ??
            switch (name) {
              'String' => const GraphQLScalarType(name: 'String'),
              'ID' => const GraphQLScalarType(name: 'ID'),
              'Int' => const GraphQLScalarType(name: 'Int'),
              'Float' => const GraphQLScalarType(name: 'Float'),
              'Boolean' => const GraphQLScalarType(name: 'Boolean'),
              _ => throw ArgumentError(
                "The type '$name' is referenced but not in the schema.",
              ),
            };
      }
      if (text.startsWith('!', index)) {
        index += 1;
        return GraphQLNonNullType(ofType: inner);
      }
      return inner;
    }

    final result = parse();
    if (index != text.length) {
      throw ArgumentError("Malformed type reference '$text'.");
    }
    return result;
  }

  String _dartType(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>?';
    return '${_named(type)}?';
  }

  String _nonNull(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>';
    return _named(type);
  }

  String _named(GraphQLType type) {
    return switch (type) {
      GraphQLInputObjectType() => '\$${TypeMapper.className(type.name)}',
      GraphQLEnumType() => TypeMapper.className(type.name),
      _ => typeMapper.mapType(GraphQLNonNullType(ofType: type)),
    };
  }

  /// Applies [type]'s wrapper chain around the [named] Dart type.
  static String _wrap(GraphQLType type, String named) {
    if (type is GraphQLNonNullType) return _wrapNonNull(type.ofType, named);
    if (type is GraphQLListType) return 'List<${_wrap(type.ofType, named)}>?';
    return '$named?';
  }

  static String _wrapNonNull(GraphQLType type, String named) {
    if (type is GraphQLNonNullType) return _wrapNonNull(type.ofType, named);
    if (type is GraphQLListType) return 'List<${_wrap(type.ofType, named)}>';
    return named;
  }

  static Class _valueClass(
    String name,
    List<_Getter> getters,
    Set<String> memberTypes,
  ) {
    memberTypes.addAll(getters.map((getter) => getter.dartType));
    return Class(
      (c) => c
        ..name = name
        ..abstract = true
        ..annotations.add(
          refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
        )
        ..methods.addAll([
          for (final getter in getters)
            Method(
              (m) => m
                ..name = getter.name
                ..type = MethodType.getter
                ..returns = refer(getter.dartType)
                ..annotations.addAll([
                  if (getter.wireName case final String wireName)
                    SpecLibrary.zorphyField().call([], {
                      'wireName': literalString(wireName),
                    }),
                ]),
            ),
        ]),
    );
  }
}

/// One emitted DTO getter: its Dart name, Dart type and, when the Dart name
/// was rewritten, the GraphQL wire name it must keep.
class _Getter {
  const _Getter(this.name, this.dartType, {this.wireName});

  final String name;
  final String dartType;
  final String? wireName;
}
