import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

void main() {
  group('mapType (built-in scalars, wrappers, composites)', () {
    test('non-null scalars drop the nullable marker', () {
      final mapper = TypeMapper();
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
        ),
        'String',
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Int')),
        ),
        'int',
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Float')),
        ),
        'double',
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Boolean')),
        ),
        'bool',
      );
    });

    test('nullable scalars keep the nullable marker', () {
      final mapper = TypeMapper();
      expect(
        mapper.mapType(const GraphQLScalarType(name: 'String')),
        'String?',
      );
      expect(
        mapper.mapType(const GraphQLScalarType(name: 'DateTime')),
        'DateTime?',
      );
      expect(mapper.mapType(const GraphQLScalarType(name: 'ID')), 'String?');
      expect(
        mapper.mapType(const GraphQLScalarType(name: 'Money')),
        'ZfaMoney?',
      );
      expect(mapper.mapType(const GraphQLScalarType(name: 'JSON')), 'Object?');
      expect(
        mapper.mapType(const GraphQLScalarType(name: 'Upload')),
        'Object?',
      );
    });

    test('lists preserve element and list nullability', () {
      final mapper = TypeMapper();
      expect(
        mapper.mapType(
          const GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
        ),
        'List<String?>?',
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(
            ofType: GraphQLListType(
              ofType: GraphQLNonNullType(
                ofType: GraphQLScalarType(name: 'String'),
              ),
            ),
          ),
        ),
        'List<String>',
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(
            ofType: GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
          ),
        ),
        'List<String?>',
      );
    });

    test('composites map to their declared names', () {
      final mapper = TypeMapper();
      expect(
        mapper.mapType(const GraphQLObjectType(name: 'Product', fields: [])),
        'Product?',
      );
      expect(
        mapper.mapType(
          const GraphQLInputObjectType(name: 'ProductInput', inputFields: []),
        ),
        'ProductInput?',
      );
      expect(
        mapper.mapType(
          const GraphQLUnionType(name: 'SearchResult', possibleTypes: []),
        ),
        'SearchResult?',
      );
      expect(
        mapper.mapType(
          const GraphQLEnumType(name: 'Currency', values: ['USD']),
        ),
        'Currency?',
      );
    });
  });

  group('custom scalars and overrides', () {
    test('customScalars map unknown scalars to configured Dart types', () {
      final mapper = TypeMapper(customScalars: {'Money': 'int'});
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'int',
      );
      expect(mapper.mapType(const GraphQLScalarType(name: 'Money')), 'int?');
    });

    test('typeOverrides win over customScalars and built-ins', () {
      final mapper = TypeMapper(
        customScalars: {'Money': 'int'},
        typeOverrides: {'Money': 'double'},
      );
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'double',
      );
      final overridden = TypeMapper(typeOverrides: {'String': 'Key'});
      expect(
        overridden.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
        ),
        'Key',
      );
    });

    test('fromZfaConfig reads graphql.scalarMap', () {
      final mapper = TypeMapper.fromZfaConfig({
        'graphql': {
          'scalarMap': {'Money': 'int'},
        },
      });
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'int',
      );
    });

    test('fromZfaConfig tolerates a missing graphql section', () {
      final mapper = TypeMapper.fromZfaConfig({'other': {}});
      expect(
        mapper.mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'ZfaMoney',
      );
    });

    test('Money maps to the kernel money type unless overridden', () {
      expect(
        TypeMapper().mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'ZfaMoney',
      );
      expect(
        TypeMapper(customScalars: {'Money': 'int'}).mapType(
          const GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Money')),
        ),
        'int',
      );
    });

    test('fromZfaConfig fails loudly on malformed shapes', () {
      expect(
        () => TypeMapper.fromZfaConfig({'graphql': 'nope'}),
        throwsFormatException,
      );
      expect(
        () => TypeMapper.fromZfaConfig({
          'graphql': {'scalarMap': 'nope'},
        }),
        throwsFormatException,
      );
      expect(
        () => TypeMapper.fromZfaConfig({
          'graphql': {
            'scalarMap': {'Money': 3},
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('Money'),
          ),
        ),
      );
    });
  });

  group('packageImportsFor', () {
    test('scans named types through wrappers', () {
      expect(TypeMapper().packageImportsFor(['List<ZfaMoney>?']), [
        'package:zuraffa_core/zuraffa_core.dart',
      ]);
    });

    test('dedupes repeated names into one URI per owner', () {
      expect(
        TypeMapper().packageImportsFor([
          'ZfaMoney',
          'ZfaMoney?',
          'List<ZfaMoney>',
        ]),
        ['package:zuraffa_core/zuraffa_core.dart'],
      );
    });

    test('ignores types no package owns', () {
      expect(
        TypeMapper().packageImportsFor(['String', 'List<int>?', r'$Foo']),
        isEmpty,
      );
    });

    test('empty input yields no imports', () {
      expect(TypeMapper().packageImportsFor(const []), isEmpty);
    });

    test('every kernel scalar mapping carries its import owner', () {
      final mapper = TypeMapper();
      for (final scalar in ['Money']) {
        final dartType = mapper.mapType(
          GraphQLNonNullType(ofType: GraphQLScalarType(name: scalar)),
        );
        expect(
          mapper.packageImportsFor([dartType]),
          isNotEmpty,
          reason:
              '$scalar maps to $dartType, so that Dart type must declare an '
              'import owner',
        );
      }
    });
  });

  group('static name mappings', () {
    test('fieldName delegates to DartTypeNamer', () {
      expect(TypeMapper.fieldName('order_items'), 'orderItems');
      expect(TypeMapper.fieldName('class'), r'class$');
    });

    test('className delegates to DartTypeNamer', () {
      expect(TypeMapper.className('product'), 'Product');
      expect(TypeMapper.className('string'), r'String$');
    });

    test('wireName names the GraphQL key a rewritten Dart name escaped', () {
      expect(TypeMapper.wireName('in'), 'in');
      expect(TypeMapper.wireName('order_items'), 'order_items');
      expect(TypeMapper.wireName('productId'), isNull);
      expect(TypeMapper.wireName('name'), isNull);
    });

    test('enumValue lowercases SCREAMING_SNAKE_CASE to camelCase', () {
      expect(TypeMapper.enumValue('USD'), 'usd');
      expect(TypeMapper.enumValue('SHIPPING_DELAY'), 'shippingDelay');
      expect(TypeMapper.enumValue('PENDING'), 'pending');
    });

    test(
      'enumValue escapes a Dart-reserved name with the documented suffix',
      () {
        expect(TypeMapper.enumValue('class'), r'class$');
        expect(TypeMapper.enumValue('default'), r'default$');
      },
    );

    test('enumValue escapes a leading underscore instead of stripping it', () {
      expect(TypeMapper.enumValue('_private'), r'private$');
    });

    test('enumValue escapes the enum-member collision set', () {
      // The generated enum declares these members/fields (implicit `Enum`
      // members plus the emitter's own `wire`/`toWire`/`fromWire`), so a bare
      // colliding word would not resolve — it must be escaped with `$`, like
      // the reserved and leading-underscore cases.
      expect(TypeMapper.enumValue('VALUES'), isNot('values'));
      expect(TypeMapper.enumValue('VALUES'), endsWith(r'$'));
      expect(TypeMapper.enumValue('wire'), r'wire$');
      expect(TypeMapper.enumValue('INDEX'), isNot('index'));
      expect(TypeMapper.enumValue('INDEX'), endsWith(r'$'));
      expect(TypeMapper.enumValue('name'), r'name$');
      expect(TypeMapper.enumValue('FROM_WIRE'), r'fromWire$');
      expect(TypeMapper.enumValue('TO_WIRE'), r'toWire$');
      // Non-colliding values still camelCase unchanged (no over-escaping).
      expect(TypeMapper.enumValue('USD'), 'usd');
      expect(TypeMapper.enumValue('SHIPPING_DELAY'), 'shippingDelay');
    });
  });

  group(
    'mapType composites use the escaped class name and never double the ?',
    () {
      test('a composite needing an escaped class name maps through it', () {
        final mapper = TypeMapper();
        expect(
          mapper.mapType(const GraphQLObjectType(name: 'string', fields: [])),
          'String\$?',
        );
        expect(
          mapper.mapType(
            const GraphQLListType(
              ofType: GraphQLObjectType(name: 'string', fields: []),
            ),
          ),
          'List<String\$?>?',
        );
      });

      test('mapType never emits a doubled nullable marker', () {
        final mapper = TypeMapper();
        const cases = <GraphQLType>[
          GraphQLScalarType(name: 'String'),
          GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
          GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
          GraphQLNonNullType(
            ofType: GraphQLListType(ofType: GraphQLScalarType(name: 'String')),
          ),
          GraphQLObjectType(name: 'string', fields: []),
          GraphQLListType(
            ofType: GraphQLObjectType(name: 'string', fields: []),
          ),
          GraphQLNonNullType(
            ofType: GraphQLObjectType(name: 'string', fields: []),
          ),
        ];
        for (final type in cases) {
          expect(mapper.mapType(type), isNot(contains('??')), reason: '$type');
        }
      });
    },
  );
}
