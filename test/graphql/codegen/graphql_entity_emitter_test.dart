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
    final code = emit(
      emitter.emitObject(productType(), partName: 'product.zorphy.dart'),
    );

    expect(code, contains("part 'product.zorphy.dart';"));
    expect(
      code,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart'"),
    );
    expect(code, contains('@ZorphyEntity(principalKey: #id)'));
    expect(code, contains(r'abstract class $Product'));
    expect(code, contains('String get id;'));
    expect(code, contains('String get title;'));
    expect(code, contains('double? get rating;'));
    expect(code, contains('List<String>? get tags;'));
    expect(code, contains(r'$Category? get category;'));
    expect(
      code,
      isNot(contains('package:zuraffa_core')),
      reason: 'a library that names no kernel type imports no kernel package',
    );
    expect(code, isNot(contains('const \$Product(')));
    expect(code, isNot(contains(r'@Zorphy(')));
  });

  test('an object without an id is a @ZorphyValue, not an entity', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Money',
          fields: [
            GraphQLField(
              name: 'amount',
              type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Int')),
            ),
          ],
        ),
        partName: 'money.zorphy.dart',
      ),
    );

    expect(code, contains('@ZorphyValue()'));
    expect(code, isNot(contains('@ZorphyEntity')));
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
    final code = emit(
      emitter.emitObject(type, partName: 'product.zorphy.dart'),
    );
    expect(code, contains('String get id;'));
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
        partName: 'product_options.zorphy.dart',
      ),
    );

    expect(code, contains('@ZorphyValue'));
    expect(code, isNot(contains('@ZorphyEntity')));
    expect(code, contains(r'abstract class $ProductOptions'));
    expect(code, contains('int get limit;'));
    expect(code, contains('String? get sort;'));
  });

  test('a rewritten field name keeps its GraphQL name on the wire', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitInput(
        const GraphQLInputObjectType(
          name: 'StringOperators',
          inputFields: [
            GraphQLInputField(
              name: 'in',
              type: GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
            ),
            GraphQLInputField(
              name: 'contains',
              type: GraphQLScalarType(name: 'String'),
            ),
          ],
        ),
        partName: 'string_operators.zorphy.dart',
      ),
    );

    expect(code, contains(r"@ZorphyField(wireName: 'in')"));
    expect(code, contains(r'List<String?>? get in$;'));
    expect(code, isNot(contains(r"@ZorphyField(wireName: 'contains')")));
  });

  test('interface-typed fields reference the generated \$<Type> spec', () {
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
        partName: 'order.zorphy.dart',
      ),
    );
    expect(code, contains(r'$Node? get node;'));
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
        partName: 'product_options.zorphy.dart',
      ),
    );
    expect(code, contains(r'$ProductFilter? get filter;'));
  });

  test('union-typed fields reference the generated \$Union spec', () {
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
        partName: 'order.zorphy.dart',
      ),
    );
    expect(code, contains(r'$OrderResult? get result;'));
  });

  test('enum-typed fields reference the generated enum class', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Order',
          fields: [
            GraphQLField(
              name: 'currencyCode',
              type: GraphQLEnumType(name: 'CurrencyCode', values: ['USD']),
            ),
          ],
        ),
        partName: 'order.zorphy.dart',
      ),
    );
    expect(code, contains('CurrencyCode? get currencyCode;'));
  });

  test('Money fields map to the kernel ZfaMoney type', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Order',
          fields: [
            GraphQLField(
              name: 'totalWithTax',
              type: GraphQLNonNullType(
                ofType: GraphQLScalarType(name: 'Money'),
              ),
            ),
          ],
        ),
        partName: 'order.zorphy.dart',
      ),
    );
    expect(code, contains('ZfaMoney get totalWithTax;'));
    expect(
      code,
      contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      reason: 'ZfaMoney is owned by zuraffa_core: the emitter owns the import',
    );
  });

  test('sibling generated imports are emitted once each', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Order',
          fields: [
            GraphQLField(
              name: 'line',
              type: GraphQLObjectType(name: 'OrderLine', fields: []),
            ),
          ],
        ),
        partName: 'order.zorphy.dart',
        imports: const {
          'OrderLine': 'package:app/order_line.dart',
          'Money': 'package:app/money.dart',
        },
      ),
    );
    expect(code, contains("import 'package:app/order_line.dart';"));
    expect(code, contains("import 'package:app/money.dart';"));
    expect(
      'package:app/order_line.dart'.allMatches(code).length,
      1,
      reason: 'each sibling library is imported once',
    );
  });

  test('a non-null relation is emitted nullable: the document selects it', () {
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emit(
      emitter.emitObject(
        const GraphQLObjectType(
          name: 'Collection',
          fields: [
            GraphQLField(
              name: 'productVariants',
              type: GraphQLNonNullType(
                ofType: GraphQLListType(
                  ofType: GraphQLNonNullType(
                    ofType: GraphQLObjectType(
                      name: 'ProductVariant',
                      fields: [],
                    ),
                  ),
                ),
              ),
            ),
            GraphQLField(
              name: 'parent',
              type: GraphQLNonNullType(
                ofType: GraphQLObjectType(name: 'Collection', fields: []),
              ),
            ),
            GraphQLField(
              name: 'tags',
              type: GraphQLNonNullType(
                ofType: GraphQLListType(
                  ofType: GraphQLNonNullType(
                    ofType: GraphQLScalarType(name: 'String'),
                  ),
                ),
              ),
            ),
            GraphQLField(
              name: 'node',
              type: GraphQLNonNullType(
                ofType: GraphQLInterfaceType(name: 'Node', fields: []),
              ),
            ),
            GraphQLField(
              name: 'result',
              type: GraphQLNonNullType(
                ofType: GraphQLUnionType(
                  name: 'OrderResult',
                  possibleTypes: [],
                ),
              ),
            ),
          ],
        ),
        partName: 'collection.zorphy.dart',
      ),
    );
    expect(
      code,
      contains(r'List<$ProductVariant>? get productVariants;'),
      reason:
          'a document may omit a relation, so the decoder must not require it',
    );
    expect(code, contains(r'$Collection? get parent;'));
    expect(code, contains(r'$Node? get node;'));
    expect(code, contains(r'$OrderResult? get result;'));
    expect(
      code,
      contains('List<String> get tags;'),
      reason:
          'a list of leaves is fully present when selected: it stays required',
    );
  });
}
