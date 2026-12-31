import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/schema/schema_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

Map<String, dynamic> introspectionFixture() => {
  'data': {
    '__schema': {
      'queryType': {'name': 'Query'},
      'mutationType': {'name': 'Mutation'},
      'subscriptionType': null,
      'types': [
        {'kind': 'SCALAR', 'name': 'String', 'description': null},
        {'kind': 'SCALAR', 'name': 'Money'},
        {
          'kind': 'OBJECT',
          'name': 'Query',
          'fields': [
            {
              'name': 'product',
              'type': {'kind': 'OBJECT', 'name': 'Product', 'ofType': null},
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
            {
              'name': 'price',
              'type': {
                'kind': 'NON_NULL',
                'name': null,
                'ofType': {'kind': 'SCALAR', 'name': 'Money', 'ofType': null},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'Product',
          'fields': [
            {
              'name': 'id',
              'type': {
                'kind': 'NON_NULL',
                'name': null,
                'ofType': {'kind': 'SCALAR', 'name': 'ID', 'ofType': null},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
            {
              'name': 'tags',
              'type': {
                'kind': 'LIST',
                'name': null,
                'ofType': {
                  'kind': 'NON_NULL',
                  'name': null,
                  'ofType': {
                    'kind': 'SCALAR',
                    'name': 'String',
                    'ofType': null,
                  },
                },
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': [
            {'name': 'Node'},
          ],
        },
        {
          'kind': 'OBJECT',
          'name': 'Mutation',
          'fields': <dynamic>[],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'Order',
          'fields': [
            {
              'name': 'total',
              'type': {
                'kind': 'NON_NULL',
                'name': null,
                'ofType': {'kind': 'SCALAR', 'name': 'Float', 'ofType': null},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'INTERFACE',
          'name': 'Node',
          'fields': <dynamic>[],
          'possibleTypes': [
            {'name': 'Product'},
          ],
        },
        {
          'kind': 'UNION',
          'name': 'SearchResult',
          'possibleTypes': [
            {'name': 'Product'},
            {'name': 'Order'},
          ],
        },
        {
          'kind': 'ENUM',
          'name': 'Currency',
          'enumValues': [
            {'name': 'USD'},
            {'name': 'EUR'},
          ],
        },
        {
          'kind': 'INPUT_OBJECT',
          'name': 'ProductInput',
          'inputFields': [
            {
              'name': 'limit',
              'type': {'kind': 'SCALAR', 'name': 'Int', 'ofType': null},
              'defaultValue': '10',
            },
          ],
        },
      ],
    },
  },
};

/// The fixture with one type entry removed, addressed by name.
Map<String, dynamic> fixtureWithout(String typeName) {
  final json = introspectionFixture();
  final types =
      (json['data']!['__schema']! as Map<String, dynamic>)['types']
          as List<dynamic>;
  types.removeWhere((t) => t is Map<String, dynamic> && t['name'] == typeName);
  return json;
}

/// The fixture with one entry appended to `__schema.types`.
Map<String, dynamic> fixtureWith(Map<String, dynamic> type) {
  final json = introspectionFixture();
  final types =
      (json['data']!['__schema']! as Map<String, dynamic>)['types']
          as List<dynamic>;
  types.add(type);
  return json;
}

void main() {
  test('parses named types, wrappers and root operation types', () {
    final schema = SchemaParser.parse(introspectionFixture());

    expect(schema.queryTypeName, 'Query');
    expect(schema.mutationTypeName, 'Mutation');
    expect(schema.subscriptionTypeName, isNull);

    final product = schema.getType('Product')! as GraphQLObjectType;
    final id = product.fields.first;
    expect(id.name, 'id');
    expect(id.type, isA<GraphQLNonNullType>());
    expect(id.type.innerType.name, 'ID');

    final tags = product.fields[1];
    expect(tags.type, isA<GraphQLListType>());
    expect(tags.type.isList, isTrue);
    expect(tags.type.innerType.name, 'String');

    final union = schema.getType('SearchResult')! as GraphQLUnionType;
    expect(union.possibleTypes, ['Product', 'Order']);

    expect(schema.getType('Currency'), isA<GraphQLEnumType>());
    final input = schema.getType('ProductInput')! as GraphQLInputObjectType;
    expect(input.inputFields.single.defaultValue, '10');

    final node = schema.getType('Node')! as GraphQLInterfaceType;
    expect(node.possibleTypes, ['Product']);
  });

  test('parses deprecation metadata both ways', () {
    final json = introspectionFixture();
    final types =
        (json['data']!['__schema']! as Map<String, dynamic>)['types']
            as List<dynamic>;
    final query = types.firstWhere(
      (t) => t is Map<String, dynamic> && t['name'] == 'Query',
    ) as Map<String, dynamic>;
    (query['fields'] as List<dynamic>).first['isDeprecated'] = true;
    (query['fields'] as List<dynamic>).first['deprecationReason'] = 'gone';

    final schema = SchemaParser.parse(json);
    final fields = (schema.getType('Query')! as GraphQLObjectType).fields;
    expect(fields.first.isDeprecated, isTrue);
    expect(fields.first.deprecationReason, 'gone');
    expect(fields[1].isDeprecated, isFalse);
    expect(fields[1].deprecationReason, isNull);

    // A field entry that omits the isDeprecated key entirely parses as not
    // deprecated.
    final order = types.firstWhere(
      (t) => t is Map<String, dynamic> && t['name'] == 'Order',
    ) as Map<String, dynamic>;
    final total =
        (order['fields'] as List<dynamic>).first as Map<String, dynamic>;
    total.remove('isDeprecated');
    total.remove('deprecationReason');
    final parsed = SchemaParser.parse(json);
    final orderFields = (parsed.getType('Order')! as GraphQLObjectType).fields;
    expect(orderFields.single.isDeprecated, isFalse);
    expect(orderFields.single.deprecationReason, isNull);
  });

  test('falls back to a fresh scalar for unknown custom scalar refs', () {
    final schema = SchemaParser.parse(introspectionFixture());
    final query = schema.getType('Query')! as GraphQLObjectType;
    final money = query.fields[1];
    expect(money.type.innerType, isA<GraphQLScalarType>());
    expect(money.type.innerType.name, 'Money');
  });

  test('exposes the typed collection accessors', () {
    final schema = SchemaParser.parse(introspectionFixture());
    expect(
      schema.getObjectTypes().map((t) => t.name),
      containsAll(['Query', 'Product']),
    );
    expect(schema.getInputTypes().map((t) => t.name), ['ProductInput']);
    expect(schema.getUnionTypes().single.name, 'SearchResult');
    expect(schema.getEnumTypes().single.name, 'Currency');
    expect(schema.getQueryType()!.name, 'Query');
    expect(schema.getMutationType()!.name, 'Mutation');
    expect(schema.getSubscriptionType(), isNull);
  });

  test('throws SchemaParseError when __schema is missing', () {
    expect(
      () => SchemaParser.parse({'data': <String, dynamic>{}}),
      throwsA(
        isA<SchemaParseError>().having(
          (e) => e.toString(),
          'toString',
          contains('missing __schema'),
        ),
      ),
    );
  });

  test('throws on an unknown type kind', () {
    expect(
      () => SchemaParser.parse(
        fixtureWith({'kind': 'UNKNOWN_KIND', 'name': 'Ghost'}),
      ),
      throwsA(
        isA<SchemaParseError>().having(
          (e) => e.message,
          'message',
          contains('UNKNOWN_KIND'),
        ),
      ),
    );
  });

  test('throws when a named type is referenced but absent', () {
    final json = fixtureWith({
      'kind': 'UNION',
      'name': 'OrderOrProduct',
      'possibleTypes': [
        {'name': 'Nonexistent'},
      ],
    });
    expect(
      () => SchemaParser.parse(json),
      throwsA(
        isA<SchemaParseError>().having(
          (e) => e.message,
          'message',
          contains('referenced but not found'),
        ),
      ),
    );
  });

  test('throws when a named type carries an empty name', () {
    final json = introspectionFixture();
    final types =
        (json['data']!['__schema']! as Map<String, dynamic>)['types']
            as List<dynamic>;
    types[0] = {'kind': 'OBJECT', 'name': ''};
    expect(
      () => SchemaParser.parse(json),
      throwsA(
        isA<SchemaParseError>().having(
          (e) => e.message,
          'message',
          contains('null or empty name'),
        ),
      ),
    );
  });

  test('a union referencing a removed member type fails resolution', () {
    final json = fixtureWithout('Order');
    final types =
        (json['data']!['__schema']! as Map<String, dynamic>)['types']
            as List<dynamic>;
    types.add({
      'kind': 'UNION',
      'name': 'OrderOrProduct',
      'possibleTypes': [
        {'name': 'Order'},
      ],
    });
    expect(() => SchemaParser.parse(json), throwsA(isA<SchemaParseError>()));
  });

  test('forward references resolve to the same populated type object', () {
    final schema = SchemaParser.parse(introspectionFixture());
    final query = schema.getType('Query')! as GraphQLObjectType;
    final productField = query.fields.firstWhere((f) => f.name == 'product');
    final product = schema.getType('Product')! as GraphQLObjectType;

    // The forward reference must point at the populated type itself, not the
    // Pass 1 stub that Pass 2 later threw away from the map.
    final forwardRef = productField.type;
    expect(forwardRef, isA<GraphQLObjectType>());
    expect(
      (forwardRef as GraphQLObjectType).fields,
      isNotEmpty,
      reason:
          'the forward-referenced type must be populated, not an empty '
          'Pass 1 stub',
    );
    expect(forwardRef, same(product));
    expect(product.fields.map((f) => f.name), ['id', 'tags']);
    expect(productField.type.innerType, same(product));
  });

  test('self-recursive types populate their stubs in place', () {
    final json = fixtureWith({
      'kind': 'OBJECT',
      'name': 'Category',
      'fields': [
        {
          'name': 'name',
          'type': {'kind': 'SCALAR', 'name': 'String', 'ofType': null},
          'args': <dynamic>[],
          'isDeprecated': false,
          'deprecationReason': null,
        },
        {
          'name': 'parent',
          'type': {'kind': 'OBJECT', 'name': 'Category', 'ofType': null},
          'args': <dynamic>[],
          'isDeprecated': false,
          'deprecationReason': null,
        },
        {
          'name': 'children',
          'type': {
            'kind': 'LIST',
            'name': null,
            'ofType': {'kind': 'OBJECT', 'name': 'Category', 'ofType': null},
          },
          'args': <dynamic>[],
          'isDeprecated': false,
          'deprecationReason': null,
        },
      ],
      'interfaces': <dynamic>[],
    });
    final schema = SchemaParser.parse(json);
    final category = schema.getType('Category')! as GraphQLObjectType;

    final parent = category.fields.firstWhere((f) => f.name == 'parent');
    final children = category.fields.firstWhere((f) => f.name == 'children');

    // The self-reference points at the populated type, not an empty stub.
    expect(parent.type, isA<GraphQLObjectType>());
    expect(
      (parent.type as GraphQLObjectType).fields,
      isNotEmpty,
      reason:
          'the self-recursive type must be populated, not an empty '
          'Pass 1 stub',
    );
    expect(parent.type, same(category));
    expect(children.type, isA<GraphQLListType>());
    final childrenInner = (children.type as GraphQLListType).innerType;
    expect(childrenInner, isA<GraphQLObjectType>());
    expect(
      (childrenInner as GraphQLObjectType).fields,
      isNotEmpty,
      reason:
          'the list element must resolve to the populated type, not an '
          'empty Pass 1 stub',
    );
    expect(childrenInner, same(category));
  });

  test('a schema with no cross-references parses with intact types (negative control)', () {
    final json = fixtureWith({
      'kind': 'OBJECT',
      'name': 'Isolated',
      'fields': [
        {
          'name': 'value',
          'type': {'kind': 'SCALAR', 'name': 'Int', 'ofType': null},
          'args': <dynamic>[],
          'isDeprecated': false,
          'deprecationReason': null,
        },
      ],
      'interfaces': <dynamic>[],
    });
    final schema = SchemaParser.parse(json);
    final isolated = schema.getType('Isolated')! as GraphQLObjectType;
    expect(isolated.fields.single.name, 'value');
    expect(isolated.fields.single.type.innerType.name, 'Int');
    // The fixture's own types are unaffected by the added entry.
    expect(
      (schema.getType('Order')! as GraphQLObjectType).fields.single.name,
      'total',
    );
    expect((schema.getType('Currency')! as GraphQLEnumType).values, [
      'USD',
      'EUR',
    ]);
  });
}
