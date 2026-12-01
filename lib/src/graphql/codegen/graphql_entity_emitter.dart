import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy contracts from GraphQL OBJECT and INPUT_OBJECT types.
///
/// A GraphQL `OBJECT` becomes an `@ZorphyEntity(principalKey: #id)` abstract
/// contract named `$<Type>`; a GraphQL `INPUT_OBJECT` becomes an `@ZorphyValue`
/// DTO named `$<Type>`. Deprecated fields are skipped. Output is 100%
/// `package:code_builder` — zorphy's own builder generates the concrete
/// classes, `fromJson`/`toJson` and identity from these annotations.
class GraphqlEntityEmitter {
  GraphqlEntityEmitter({required this.typeMapper});

  /// Maps GraphQL types to the Dart type strings the fields declare.
  final TypeMapper typeMapper;

  /// Emits the `@ZorphyEntity` contract for an object type.
  Library emitObject(GraphQLObjectType type) => _library(
    className: '\$${TypeMapper.className(type.name)}',
    annotation: refer(
      'ZorphyEntity',
      SpecUrls.zorphyAnnotation,
    ).call([], {'principalKey': refer('#id')}),
    members: [
      for (final field in type.fields)
        if (!field.isDeprecated)
          _Member(
            name: TypeMapper.fieldName(field.name),
            dartType: _zorphyType(
              typeMapper.mapType(field.type),
              field.type.innerType,
            ),
            required: field.type.isNonNull,
          ),
    ],
  );

  /// Emits the `@ZorphyValue` DTO for an input object type.
  Library emitInput(GraphQLInputObjectType type) => _library(
    className: '\$${TypeMapper.className(type.name)}',
    annotation: refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
    members: [
      for (final field in type.inputFields)
        _Member(
          name: TypeMapper.fieldName(field.name),
          dartType: _zorphyType(
            typeMapper.mapType(field.type),
            field.type.innerType,
          ),
          required: field.type.isNonNull,
        ),
    ],
  );

  Library _library({
    required String className,
    required Expression annotation,
    required List<_Member> members,
  }) => Library(
    (b) => b.body.add(
      Class(
        (c) => c
          ..name = className
          ..abstract = true
          ..annotations.add(annotation)
          ..constructors.add(
            Constructor(
              (ctor) => ctor
                ..constant = true
                ..optionalParameters.addAll([
                  for (final member in members)
                    Parameter(
                      (p) => p
                        ..name = member.name
                        ..named = true
                        ..required = member.required
                        ..toThis = true,
                    ),
                ]),
            ),
          )
          ..fields.addAll([
            for (final member in members)
              Field(
                (f) => f
                  ..name = member.name
                  ..modifier = FieldModifier.final$
                  ..type = refer(member.dartType),
              ),
          ]),
      ),
    ),
  );

  /// Upgrades object/input references to the generated `$<Type>` classes and
  /// union references to the generated `$$<Union>` roots, keeping scalars,
  /// enums, lists and nullability intact.
  static String _zorphyType(String mapped, GraphQLType inner) {
    if (inner is GraphQLObjectType ||
        inner is GraphQLInputObjectType ||
        inner is GraphQLInterfaceType) {
      return mapped.replaceAll(inner.name, '\$${inner.name}');
    }
    if (inner is GraphQLUnionType) {
      return mapped.replaceAll(inner.name, '\$\$${inner.name}');
    }
    return mapped;
  }
}

/// One emitted contract member: its Dart name, Dart type and requiredness.
class _Member {
  const _Member({
    required this.name,
    required this.dartType,
    required this.required,
  });

  final String name;
  final String dartType;
  final bool required;
}
