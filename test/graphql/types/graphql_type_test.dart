import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

void main() {
  group('scalars', () {
    test('map to their nullable Dart types', () {
      expect(const GraphQLScalarType(name: 'String').dartType, 'String?');
      expect(const GraphQLScalarType(name: 'ID').dartType, 'String?');
      expect(const GraphQLScalarType(name: 'Int').dartType, 'int?');
      expect(const GraphQLScalarType(name: 'Float').dartType, 'double?');
      expect(const GraphQLScalarType(name: 'Boolean').dartType, 'bool?');
      expect(
        const GraphQLScalarType(name: 'Money').dartType,
        'Object?',
        reason: 'custom scalars map to Object?, never dynamic?',
      );
      expect(
        GraphQLListType(ofType: const GraphQLScalarType(name: 'Money'))
            .dartType,
        'List<Object?>?',
        reason: 'a list of custom scalars maps to List<Object?>?',
      );
      expect(
        GraphQLNonNullType(ofType: const GraphQLScalarType(name: 'Money'))
            .dartType,
        'Object',
        reason: 'a non-null custom scalar maps to Object',
      );
    });

    test('are nullable, non-list, self inner', () {
      const scalar = GraphQLScalarType(name: 'String');
      expect(scalar.isNonNull, isFalse);
      expect(scalar.isList, isFalse);
      expect(scalar.innerType.name, 'String');
      expect(scalar.kind, GraphQLTypeKind.scalar);
    });
  });

  group('list wrapper', () {
    test('derives its name and unwraps to the element', () {
      const list = GraphQLListType(ofType: GraphQLScalarType(name: 'Int'));
      expect(list.isList, isTrue);
      expect(list.isNonNull, isFalse);
      expect(list.name, '[Int]');
      expect(list.innerType.name, 'Int');
      expect(list.dartType, 'List<int?>?');
    });
  });

  group('non-null wrapper', () {
    test('marks non-null and strips the nullable Dart marker', () {
      const nonNull = GraphQLNonNullType(
        ofType: GraphQLScalarType(name: 'String'),
      );
      expect(nonNull.isNonNull, isTrue);
      expect(nonNull.isList, isFalse);
      expect(nonNull.name, 'String!');
      expect(nonNull.innerType.name, 'String');
      expect(nonNull.dartType, 'String');
    });

    test('non-null list of non-null scalars maps to List<String>', () {
      const type = GraphQLNonNullType(
        ofType: GraphQLListType(
          ofType: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
        ),
      );
      expect(type.dartType, 'List<String>');
      expect(type.isList, isTrue);
      expect(type.name, '[String!]!');
      expect(type.innerType.name, 'String');
    });

    test('nullable list of nullable elements maps to List<int?>?', () {
      const type = GraphQLNonNullType(
        ofType: GraphQLListType(ofType: GraphQLScalarType(name: 'Int')),
      );
      expect(type.dartType, 'List<int?>');
    });
  });

  group('named composite types', () {
    test('object carries fields and interfaces', () {
      const product = GraphQLObjectType(
        name: 'Product',
        fields: [
          GraphQLField(
            name: 'id',
            type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
          ),
        ],
        interfaces: ['Node'],
      );
      expect(product.kind, GraphQLTypeKind.object);
      expect(product.interfaces, ['Node']);
      expect(product.fields.first.name, 'id');
      expect(product.fields.first.type.isNonNull, isTrue);
      expect(
        product.dartType,
        'Product?',
        reason:
            'a nullable named composite carries its nullable marker '
            '(zuraffa_codegen#2190); the old bare name collapsed it with '
            'non-null Product!',
      );
    });

    test('input object carries input fields with defaults', () {
      const input = GraphQLInputObjectType(
        name: 'ProductOptions',
        inputFields: [
          GraphQLInputField(
            name: 'limit',
            type: GraphQLScalarType(name: 'Int'),
            defaultValue: '10',
          ),
        ],
      );
      expect(input.kind, GraphQLTypeKind.inputObject);
      expect(input.inputFields.single.defaultValue, '10');
    });

    test('union carries member names, enum carries values', () {
      const union = GraphQLUnionType(
        name: 'SearchResult',
        possibleTypes: ['Product', 'Order'],
      );
      expect(union.kind, GraphQLTypeKind.union);
      expect(union.possibleTypes, ['Product', 'Order']);

      const enumeration = GraphQLEnumType(
        name: 'Currency',
        values: ['USD', 'EUR'],
      );
      expect(enumeration.kind, GraphQLTypeKind.enum_);
      expect(enumeration.values, ['USD', 'EUR']);
    });

    test('interface carries fields and possible types', () {
      const interface = GraphQLInterfaceType(
        name: 'Node',
        fields: [
          GraphQLField(
            name: 'id',
            type: GraphQLScalarType(name: 'ID'),
          ),
        ],
        possibleTypes: ['Product'],
      );
      expect(interface.kind, GraphQLTypeKind.interface_);
      expect(interface.possibleTypes, ['Product']);
      expect(interface.fields.single.name, 'id');
    });

    test('field carries args and deprecation metadata', () {
      const field = GraphQLField(
        name: 'orders',
        type: GraphQLListType(ofType: GraphQLScalarType(name: 'Order')),
        args: [
          GraphQLInputField(
            name: 'first',
            type: GraphQLScalarType(name: 'Int'),
          ),
        ],
        isDeprecated: true,
        deprecationReason: 'use ordersV2',
      );
      expect(field.args.single.name, 'first');
      expect(field.isDeprecated, isTrue);
      expect(field.deprecationReason, 'use ordersV2');

      const plain = GraphQLField(
        name: 'id',
        type: GraphQLScalarType(name: 'ID'),
      );
      expect(plain.isDeprecated, isFalse);
      expect(plain.deprecationReason, isNull);
      expect(plain.args, isEmpty);
    });

    test(
      'nullable composites carry ?, non-null strips it uniformly (#2190)',
      () {
        expect(
          const GraphQLObjectType(name: 'Product', fields: []).dartType,
          'Product?',
        );
        expect(
          const GraphQLNonNullType(
            ofType: GraphQLObjectType(name: 'Product', fields: []),
          ).dartType,
          'Product',
        );
        expect(
          const GraphQLInputObjectType(
            name: 'ProductOptions',
            inputFields: [],
          ).dartType,
          'ProductOptions?',
        );
        expect(
          const GraphQLNonNullType(
            ofType: GraphQLInputObjectType(
              name: 'ProductOptions',
              inputFields: [],
            ),
          ).dartType,
          'ProductOptions',
        );
        expect(
          const GraphQLUnionType(
            name: 'SearchResult',
            possibleTypes: [],
          ).dartType,
          'SearchResult?',
        );
        expect(
          const GraphQLNonNullType(
            ofType: GraphQLUnionType(name: 'SearchResult', possibleTypes: []),
          ).dartType,
          'SearchResult',
        );
        expect(
          const GraphQLEnumType(name: 'Currency', values: []).dartType,
          'Currency?',
        );
        expect(
          const GraphQLNonNullType(
            ofType: GraphQLEnumType(name: 'Currency', values: []),
          ).dartType,
          'Currency',
        );
        expect(
          const GraphQLInterfaceType(name: 'Node', fields: []).dartType,
          'Node?',
        );
        expect(
          const GraphQLNonNullType(
            ofType: GraphQLInterfaceType(name: 'Node', fields: []),
          ).dartType,
          'Node',
        );
      },
    );

    test('lists compose with the named nullable marker (#2190)', () {
      const product = GraphQLObjectType(name: 'Product', fields: []);
      // [Product] — nullable list of nullable Product.
      expect(
        const GraphQLListType(ofType: product).dartType,
        'List<Product?>?',
      );
      // [Product]! — non-null list of nullable Product.
      expect(
        const GraphQLNonNullType(ofType: GraphQLListType(ofType: product))
            .dartType,
        'List<Product?>',
      );
      // [Product!]! — non-null list of non-null Product.
      expect(
        const GraphQLNonNullType(
          ofType: GraphQLListType(ofType: GraphQLNonNullType(ofType: product)),
        ).dartType,
        'List<Product>',
      );
      // Product! stays Product.
      expect(const GraphQLNonNullType(ofType: product).dartType, 'Product');
    });

    test('scalar mapping is untouched (negative control)', () {
      expect(const GraphQLScalarType(name: 'String').dartType, 'String?');
      expect(const GraphQLScalarType(name: 'Money').dartType, 'Object?');
      expect(
        const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money'))
            .dartType,
        'Object',
      );
      expect(
        const GraphQLListType(ofType: GraphQLScalarType(name: 'Int')).dartType,
        'List<int?>?',
      );
    });
  });
}
