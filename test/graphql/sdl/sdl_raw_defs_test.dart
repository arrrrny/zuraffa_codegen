import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

void main() {
  group('SdlRawDefs', () {
    test('resolves rendered type refs for every named kind', () {
      final schema = SdlParser.parse(r'''
scalar DateTime

"A product."
type Product implements Node {
  id: ID!
  tags: [String!]!
}

union SearchResult = Product

enum Status {
  ACTIVE
  "Gone."
  RETIRED
}

input ProductFilter {
  ids: [ID!] = []
}
''');

      final product = schema.types['Product']! as GraphQLObjectType;
      final tags = product.fields.singleWhere((field) => field.name == 'tags');
      expect(tags.type.isNonNull, isTrue);
      expect(tags.type.isList, isTrue);
      expect(tags.type.innerType.name, 'String');
      expect(schema.types.containsKey('SearchResult'), isTrue);
      expect(
        (schema.types['Status']! as GraphQLEnumType).values,
        contains('ACTIVE'),
      );
      final filter = schema.types['ProductFilter']! as GraphQLInputObjectType;
      final ids = filter.inputFields.singleWhere(
        (field) => field.name == 'ids',
      );
      expect(ids.type.isList, isTrue);
      expect(ids.type.innerType.name, 'ID');
    });
  });
}
