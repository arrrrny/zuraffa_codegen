import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_entity_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

GraphQLField field(String name, GraphQLType type, {bool deprecated = false}) =>
    GraphQLField(name: name, type: type, isDeprecated: deprecated);

GraphQLObjectType productType() => const GraphQLObjectType(
  name: 'Product',
  fields: [
    GraphQLField(
      name: 'id',
      type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
    ),
    GraphQLField(
      name: 'title',
      type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
    ),
    GraphQLField(
      name: 'rating',
      type: GraphQLScalarType(name: 'Float'),
    ),
    GraphQLField(
      name: 'tags',
      type: GraphQLListType(
        ofType: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
      ),
    ),
    GraphQLField(
      name: 'category',
      type: GraphQLObjectType(name: 'Category', fields: []),
    ),
  ],
);

String emit(Library library) => library.accept(DartEmitter()).toString();

void main() {
  test('OBJECT types emit an @ZorphyEntity contract named \$<Type>', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(emitter.emitObject(productType()));

    expect(code, contains('@ZorphyEntity(principalKey: #id)'));
    expect(code, contains(r'abstract class $Product'));
    expect(
      code,
      contains(r'const $Product({'),
      reason: 'contract parameters are named, not positional',
    );
    expect(code, contains(r'final String id;'));
    expect(code, contains(r'final String title;'));
    expect(code, contains(r'final double? rating;'));
    expect(code, contains(r'final List<String>? tags;'));
    expect(code, contains(r'final $Category? category;'));
    expect(code, contains('required this.id'));
    expect(code, contains('required this.title'));
    expect(code, isNot(contains('required this.rating')));
    expect(code, isNot(contains(r'@Zorphy(')));
  });

  test('deprecated GraphQL fields are not emitted', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final type = const GraphQLObjectType(
      name: 'Product',
      fields: [
        GraphQLField(
          name: 'id',
          type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
        ),
        GraphQLField(
          name: 'legacy',
          type: GraphQLScalarType(name: 'String'),
          isDeprecated: true,
        ),
      ],
    );
    final code = emit(emitter.emitObject(type));
    expect(code, contains(r'final String id;'));
    expect(code, isNot(contains('legacy')));
  });

  test('INPUT types emit an @ZorphyValue DTO named \$<Type>', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitInput(
        const GraphQLInputObjectType(
          name: 'ProductOptions',
          inputFields: [
            GraphQLInputField(
              name: 'limit',
              type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Int')),
            ),
            GraphQLInputField(
              name: 'sort',
              type: GraphQLScalarType(name: 'String'),
              defaultValue: 'price',
            ),
          ],
        ),
      ),
    );

    expect(code, contains('@ZorphyValue'));
    expect(code, isNot(contains('@ZorphyEntity')));
    expect(code, contains(r'abstract class $ProductOptions'));
    expect(code, contains(r'final int limit;'));
    expect(code, contains(r'final String? sort;'));
    expect(code, contains('required this.limit'));
  });

  test('interface-typed fields reference the generated \$<Type> contract', () {
    // Object, input and interface references are three separate arms of the
    // upgrade; each one has to carry its own `$`.
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Order',
          fields: [
            GraphQLField(
              name: 'node',
              type: GraphQLInterfaceType(name: 'Node', fields: []),
            ),
          ],
        ),
      ),
    );
    expect(code, contains(r'final $Node? node;'));
  });

  test('input-object-typed fields reference the generated \$<Type> DTO', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitInput(
        const GraphQLInputObjectType(
          name: 'ProductOptions',
          inputFields: [
            GraphQLInputField(
              name: 'filter',
              type: GraphQLInputObjectType(
                name: 'ProductFilter',
                inputFields: [],
              ),
            ),
          ],
        ),
      ),
    );
    expect(code, contains(r'final $ProductFilter? filter;'));
  });

  test('union-typed fields reference the generated \$\$Union base', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Order',
          fields: [
            GraphQLField(
              name: 'result',
              type: GraphQLUnionType(name: 'OrderResult', possibleTypes: []),
            ),
          ],
        ),
      ),
    );
    expect(code, contains(r'final $$OrderResult? result;'));
  });
}
