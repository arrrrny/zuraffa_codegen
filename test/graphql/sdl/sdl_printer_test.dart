import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_printer.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

GraphQLSchema fixtureSchema() {
  final types = <String, GraphQLType>{
    'String': const GraphQLScalarType(name: 'String'),
    'Money': const GraphQLScalarType(name: 'Money'),
    '__Schema': const GraphQLObjectType(name: '__Schema', fields: []),
    'Query': const GraphQLObjectType(
      name: 'Query',
      fields: [
        GraphQLField(
          name: 'product',
          type: GraphQLScalarType(name: 'Product'),
        ),
        GraphQLField(
          name: 'price',
          type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        GraphQLField(
          name: 'orders',
          type: GraphQLListType(ofType: GraphQLScalarType(name: 'Order')),
          args: [
            GraphQLInputField(
              name: 'first',
              type: GraphQLScalarType(name: 'Int'),
            ),
          ],
        ),
      ],
    ),
    'Product': const GraphQLObjectType(
      name: 'Product',
      fields: [
        GraphQLField(
          name: 'id',
          type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
        ),
      ],
      interfaces: ['Node', 'Priced'],
    ),
    'Node': const GraphQLInterfaceType(
      name: 'Node',
      fields: [
        GraphQLField(
          name: 'nodeId',
          type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
        ),
      ],
    ),
    'SearchResult': const GraphQLUnionType(
      name: 'SearchResult',
      possibleTypes: ['Product', 'Order'],
    ),
    'Currency': const GraphQLEnumType(name: 'Currency', values: ['USD', 'EUR']),
    'ProductInput': const GraphQLInputObjectType(
      name: 'ProductInput',
      inputFields: [
        GraphQLInputField(
          name: 'limit',
          type: GraphQLScalarType(name: 'Int'),
        ),
      ],
    ),
  };
  return GraphQLSchema(
    types: types,
    queryTypeName: 'Query',
    mutationTypeName: null,
    subscriptionTypeName: null,
  );
}

void main() {
  test('prints the schema header with the declared roots', () {
    final sdl = SdlPrinter(fixtureSchema()).printSchema();
    expect(
      sdl,
      contains('schema {\n  query: Query\n}\n\n'),
      reason: 'only declared roots appear in the header',
    );
    expect(sdl, isNot(contains('mutation:')));
  });

  test('prints objects with implements clauses, args and type refs', () {
    final sdl = SdlPrinter(fixtureSchema()).printSchema();
    expect(sdl, contains('type Query {\n'));
    expect(sdl, contains('  product: Product\n'));
    expect(sdl, contains('  price: Money!\n'));
    expect(sdl, contains('  orders(first: Int): [Order]\n'));
    expect(sdl, contains('type Product implements Node & Priced {\n'));
    expect(sdl, contains('  id: ID!\n'));
  });

  test('prints interfaces, unions, enums and input objects', () {
    final sdl = SdlPrinter(fixtureSchema()).printSchema();
    expect(sdl, contains('interface Node {\n'));
    expect(
      sdl,
      contains('interface Node {\n  nodeId: ID!\n}\n'),
      reason: 'an interface carries its own field block',
    );
    expect(sdl, contains('union SearchResult = Product | Order\n'));
    expect(sdl, contains('enum Currency {\n  USD\n  EUR\n}\n'));
    expect(sdl, contains('input ProductInput {\n  limit: Int\n}\n'));
  });

  test('skips built-in scalars and double-underscore introspection types', () {
    final sdl = SdlPrinter(fixtureSchema()).printSchema();
    expect(sdl, isNot(contains('scalar String')));
    expect(sdl, isNot(contains('scalar Int')));
    expect(sdl, isNot(contains('__Schema')));
    expect(sdl, contains('scalar Money'));
  });

  test('a schema without roots prints no schema header', () {
    final schema = GraphQLSchema(
      types: {'Money': const GraphQLScalarType(name: 'Money')},
    );
    final sdl = SdlPrinter(schema).printSchema();
    expect(sdl, contains('scalar Money'));
    expect(sdl, isNot(contains('schema {')));
  });

  test('output is deterministic byte-for-byte', () {
    final printer = SdlPrinter(fixtureSchema());
    expect(printer.printSchema(), printer.printSchema());
  });

  test('renderType renders nested wrapper chains', () {
    expect(
      SdlPrinter.renderType(const GraphQLScalarType(name: 'Money')),
      'Money',
    );
    expect(
      SdlPrinter.renderType(
        const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
      ),
      'Money!',
    );
    expect(
      SdlPrinter.renderType(
        const GraphQLListType(ofType: GraphQLScalarType(name: 'Int')),
      ),
      '[Int]',
    );
    expect(
      SdlPrinter.renderType(
        const GraphQLNonNullType(
          ofType: GraphQLListType(
            ofType: GraphQLNonNullType(
              ofType: GraphQLScalarType(name: 'String'),
            ),
          ),
        ),
      ),
      '[String!]!',
    );
  });
}
