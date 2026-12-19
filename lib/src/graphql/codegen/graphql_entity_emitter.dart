import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy contracts from GraphQL OBJECT and INPUT_OBJECT types.
///
/// A GraphQL `OBJECT` with an `id` field becomes an
/// `@ZorphyEntity(principalKey: #id)` abstract contract named `$<Type>`; an
/// object without one, and every
/// `INPUT_OBJECT`, becomes an `@ZorphyValue` DTO. Deprecated fields are
/// skipped. Output is 100% `package:code_builder`: the spec declares fields as
/// abstract getters and names the `<library>.zorphy.dart` part, so zorphy's
/// own builder generates the concrete classes, the boundary wire codec
/// (`fromWire` / `toWire`) and identity from these annotations.
///
/// A field whose type is a relation (an object, interface or union, however
/// wrapped) is always emitted nullable: a document decides which relations it
/// selects, so a required relation makes the generated decoder reject a
/// response the server answered correctly (zuraffa_codegen#1153). Scalar,
/// enum and list-of-leaf fields keep the schema's own nullability.
class GraphqlEntityEmitter {
  GraphqlEntityEmitter({required this.typeMapper});

  /// Maps GraphQL types to the Dart type strings the fields declare.
  final TypeMapper typeMapper;

  /// Emits the `@ZorphyEntity` / `@ZorphyValue` contract for an object type.
  ///
  /// [partName] is the generated part's file name (`<type>.zorphy.dart`);
  /// [imports] are the sibling generated libraries this contract references,
  /// keyed by URI. A referenced type that is not imported is a compile error
  /// in the generated package, so the orchestrator passes the whole closure.
  Library emitObject(
    GraphQLType type, {
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final fields = switch (type) {
      GraphQLObjectType() => type.fields,
      GraphQLInterfaceType() => type.fields,
      _ => throw ArgumentError.value(
        type,
        'type',
        'only an object or interface type has fields',
      ),
    };
    final hasId = fields.any((field) => field.name == 'id');
    return _library(
      typeName: type.name,
      partName: partName,
      imports: imports,
      annotation: hasId
          ? refer(
              'ZorphyEntity',
              SpecUrls.zorphyAnnotation,
            ).call([], {'principalKey': refer('#id')})
          : refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
      members: [
        for (final field in fields)
          if (!field.isDeprecated)
            _Member(
              name: TypeMapper.fieldName(field.name),
              wireName: TypeMapper.wireName(field.name),
              dartType: _entityFieldType(field.type),
            ),
      ],
    );
  }

  /// Emits the `@ZorphyValue` DTO for an input object type.
  Library emitInput(
    GraphQLInputObjectType type, {
    required String partName,
    Map<String, String> imports = const {},
  }) => _library(
    typeName: type.name,
    partName: partName,
    imports: imports,
    annotation: refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
    members: [
      for (final field in type.inputFields)
        _Member(
          name: TypeMapper.fieldName(field.name),
          wireName: TypeMapper.wireName(field.name),
          dartType: _dartType(field.type),
        ),
    ],
  );

  Library _library({
    required String typeName,
    required String partName,
    required Map<String, String> imports,
    required Expression annotation,
    required List<_Member> members,
  }) {
    final className = '\$${TypeMapper.className(typeName)}';
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.addAll([
          for (final uri in typeMapper.packageImportsFor(
            members.map((member) => member.dartType),
          ))
            Directive.import(uri),
        ])
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.add(
          Class(
            (c) => c
              ..name = className
              ..abstract = true
              ..annotations.add(annotation)
              ..methods.addAll([
                for (final member in members)
                  Method(
                    (m) => m
                      ..name = member.name
                      ..type = MethodType.getter
                      ..returns = refer(member.dartType)
                      ..annotations.addAll([
                        if (member.wireName case final String wireName)
                          SpecLibrary.zorphyField().call([], {
                            'wireName': literalString(wireName),
                          }),
                      ]),
                  ),
              ]),
          ),
        ),
    );
  }

  /// The Dart type of a GraphQL type position: scalars through [typeMapper],
  /// named composites upgraded to their generated Zorphy sigils.
  String _dartType(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>?';
    return '${_named(type)}?';
  }

  /// The Dart type of an entity field: a relation is nullable by contract.
  ///
  /// A document's selection set decides which relations it fetches, and a
  /// non-null GraphQL relation may be omitted from a valid document (it can
  /// even be cyclic, so no document selects every relation), which is why the
  /// presence of a relation is a property of the document and not of the
  /// entity (zuraffa_codegen#1153).
  String _entityFieldType(GraphQLType type) {
    final dartType = _dartType(type);
    if (!_isRelation(type.innerType)) return dartType;
    return dartType.endsWith('?') ? dartType : '$dartType?';
  }

  static bool _isRelation(GraphQLType type) =>
      type is GraphQLObjectType ||
      type is GraphQLInterfaceType ||
      type is GraphQLUnionType;

  String _nonNull(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>';
    return _named(type);
  }

  String _named(GraphQLType type) {
    return switch (type) {
      GraphQLObjectType() ||
      GraphQLInputObjectType() ||
      GraphQLInterfaceType() => '\$${TypeMapper.className(type.name)}',
      GraphQLUnionType() => '\$${TypeMapper.className(type.name)}',
      GraphQLEnumType() => TypeMapper.className(type.name),
      _ => typeMapper.mapType(GraphQLNonNullType(ofType: type)),
    };
  }
}

/// One emitted contract member: its Dart name, Dart type and, when the Dart
/// name was rewritten, the GraphQL wire name it must keep.
class _Member {
  const _Member({required this.name, required this.dartType, this.wireName});

  final String name;
  final String dartType;
  final String? wireName;
}
