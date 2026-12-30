import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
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

  test('prints an empty union without a member list', () {
    final schema = GraphQLSchema(
      types: {
        'String': const GraphQLScalarType(name: 'String'),
        'Query': const GraphQLObjectType(
          name: 'Query',
          fields: [
            GraphQLField(
              name: 'search',
              type: GraphQLListType(
                ofType: GraphQLScalarType(name: 'MaybeEmpty'),
              ),
            ),
          ],
        ),
        'MaybeEmpty': const GraphQLUnionType(
          name: 'MaybeEmpty',
          possibleTypes: [],
        ),
      },
      queryTypeName: 'Query',
    );

    final sdl = SdlPrinter(schema).printSchema();
    expect(sdl, contains('union MaybeEmpty\n'));
    expect(sdl, isNot(contains('union MaybeEmpty = ')));
    // The printed document is valid SDL: an empty union round-trips.
    final reparsed = SdlParser.parse(sdl);
    final union = reparsed.getType('MaybeEmpty')! as GraphQLUnionType;
    expect(union.possibleTypes, isEmpty);
  });

  test('prints input defaults and field deprecation, round-tripping them', () {
    final schema = GraphQLSchema(
      types: {
        'String': const GraphQLScalarType(name: 'String'),
        'Int': const GraphQLScalarType(name: 'Int'),
        'Boolean': const GraphQLScalarType(name: 'Boolean'),
        'JSON': const GraphQLScalarType(name: 'JSON'),
        'Query': const GraphQLObjectType(
          name: 'Query',
          fields: [
            GraphQLField(
              name: 'old',
              type: GraphQLScalarType(name: 'String'),
              isDeprecated: true,
              deprecationReason: 'gone',
            ),
            GraphQLField(
              name: 'newer',
              type: GraphQLScalarType(name: 'String'),
              isDeprecated: true,
            ),
          ],
        ),
        'ProductInput': const GraphQLInputObjectType(
          name: 'ProductInput',
          inputFields: [
            GraphQLInputField(
              name: 'limit',
              type: GraphQLScalarType(name: 'Int'),
              defaultValue: 10,
            ),
            GraphQLInputField(
              name: 'name',
              type: GraphQLScalarType(name: 'String'),
              defaultValue: 'hi',
            ),
            GraphQLInputField(
              name: 'flag',
              type: GraphQLScalarType(name: 'Boolean'),
              defaultValue: true,
            ),
            GraphQLInputField(
              name: 'tags',
              type: GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
              defaultValue: ['a', 'b'],
            ),
            GraphQLInputField(
              name: 'meta',
              type: GraphQLScalarType(name: 'JSON'),
              defaultValue: {'k': 1},
            ),
          ],
        ),
      },
      queryTypeName: 'Query',
    );

    final sdl = SdlPrinter(schema).printSchema();

    expect(sdl, contains('  limit: Int = 10\n'));
    expect(sdl, contains('  name: String = "hi"\n'));
    expect(sdl, contains('  flag: Boolean = true\n'));
    expect(sdl, contains('  tags: [String] = ["a", "b"]\n'));
    expect(sdl, contains('  meta: JSON = {k: 1}\n'));
    expect(sdl, contains('  old: String @deprecated(reason: "gone")\n'));
    expect(sdl, contains('  newer: String @deprecated\n'));

    // The printed document parses back with every value and flag intact.
    final reparsed = SdlParser.parse(sdl);
    final input = reparsed.getType('ProductInput')! as GraphQLInputObjectType;
    expect(
      input.inputFields.firstWhere((f) => f.name == 'limit').defaultValue,
      10,
    );
    expect(
      input.inputFields.firstWhere((f) => f.name == 'name').defaultValue,
      'hi',
    );
    expect(
      input.inputFields.firstWhere((f) => f.name == 'flag').defaultValue,
      isTrue,
    );
    expect(input.inputFields.firstWhere((f) => f.name == 'tags').defaultValue, [
      'a',
      'b',
    ]);
    expect(input.inputFields.firstWhere((f) => f.name == 'meta').defaultValue, {
      'k': 1,
    });
    final query = reparsed.getQueryType()!;
    final old = query.fields.firstWhere((f) => f.name == 'old');
    expect(old.isDeprecated, isTrue);
    expect(old.deprecationReason, 'gone');
    final newer = query.fields.firstWhere((f) => f.name == 'newer');
    expect(newer.isDeprecated, isTrue);
    expect(newer.deprecationReason, isNull);
  });

  test(
    'prints a string default with quotes and newlines as an escaped literal',
    () {
      final schema = GraphQLSchema(
        types: {
          'String': const GraphQLScalarType(name: 'String'),
          'Query': const GraphQLObjectType(
            name: 'Query',
            fields: [
              GraphQLField(
                name: 'ok',
                type: GraphQLScalarType(name: 'String'),
              ),
            ],
          ),
          'ProductInput': const GraphQLInputObjectType(
            name: 'ProductInput',
            inputFields: [
              GraphQLInputField(
                name: 'note',
                type: GraphQLScalarType(name: 'String'),
                defaultValue: 'he said "hi"\nbye',
              ),
            ],
          ),
        },
        queryTypeName: 'Query',
      );

      final sdl = SdlPrinter(schema).printSchema();
      // The literal must escape the quote and the newline so it stays one
      // SDL line: "he said \"hi\"\nbye"
      expect(
        sdl,
        contains(r'  note: String = "he said \"hi\"' + r'\nbye"' + '\n'),
      );
    },
  );
}
