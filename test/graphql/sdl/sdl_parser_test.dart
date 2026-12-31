import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

const String _minimal = r'''
"""The schema header."""
schema {
  query: Query
  mutation: Mutation
}

scalar DateTime
scalar JSON
scalar Money

"A product."
type Product implements Node & Timestamped {
  id: ID!
  title: String!
  price: Money
  tags: [String!]!
  variants(options: VariantOptions = {take: 10}): [ProductVariant!]
}

interface Node {
  id: ID!
}

interface Timestamped {
  updatedAt: DateTime!
}

union SearchResult = Product | NotFoundError

enum SortOrder {
  ASC
  DESC
}

input VariantOptions {
  take: Int = 10
  active: Boolean
}

type Query {
  product(id: ID!): Product
}

type Mutation {
  addItem(variantId: ID!, quantity: Int!): AddItemResult!
}

union AddItemResult = Product | NotFoundError

type ProductVariant {
  id: ID!
}

type NotFoundError {
  message: String!
}
''';

void main() {
  group('SdlParser', () {
    test('reads the schema header and root types', () {
      final schema = SdlParser.parse(_minimal);

      expect(schema.queryTypeName, 'Query');
      expect(schema.mutationTypeName, 'Mutation');
      expect(schema.subscriptionTypeName, isNull);
      expect(schema.getQueryType()?.name, 'Query');
    });

    test('parses objects, interfaces, unions, enums, inputs and scalars', () {
      final schema = SdlParser.parse(_minimal);

      expect(schema.getType('Product'), isA<GraphQLObjectType>());
      expect(schema.getType('Node'), isA<GraphQLInterfaceType>());
      expect(schema.getType('SearchResult'), isA<GraphQLUnionType>());
      expect(schema.getType('SortOrder'), isA<GraphQLEnumType>());
      expect(schema.getType('VariantOptions'), isA<GraphQLInputObjectType>());
      expect(schema.getType('DateTime'), isA<GraphQLScalarType>());
      expect(schema.getType('JSON'), isA<GraphQLScalarType>());
      expect((schema.getType('SortOrder')! as GraphQLEnumType).values, [
        'ASC',
        'DESC',
      ]);
      expect(
        (schema.getType('SearchResult')! as GraphQLUnionType).possibleTypes,
        ['Product', 'NotFoundError'],
      );
    });

    test('resolves field types, wrappers and nullability', () {
      final schema = SdlParser.parse(_minimal);
      final product = schema.getType('Product')! as GraphQLObjectType;

      GraphQLType field(String name) =>
          product.fields.firstWhere((f) => f.name == name).type;

      expect(field('id'), isA<GraphQLNonNullType>());
      expect(field('id').isNonNull, isTrue);
      expect(field('price').isNonNull, isFalse);
      expect(field('tags').isList, isTrue);
      expect(field('tags').isNonNull, isTrue);
      expect(field('variants').isList, isTrue);
      expect(field('variants').innerType.name, 'ProductVariant');
    });

    test('parses field arguments and input defaults', () {
      final schema = SdlParser.parse(_minimal);
      final product = schema.getType('Product')! as GraphQLObjectType;
      final variants = product.fields.firstWhere((f) => f.name == 'variants');

      expect(variants.args.single.name, 'options');
      expect(variants.args.single.type.name, 'VariantOptions');

      final options =
          schema.getType('VariantOptions')! as GraphQLInputObjectType;
      final take = options.inputFields.firstWhere((f) => f.name == 'take');
      expect(take.defaultValue, 10);
      final active = options.inputFields.firstWhere((f) => f.name == 'active');
      expect(active.defaultValue, isNull);
    });

    test('parses the real Vendure Shop API SDL fixture', () {
      final sdl = File('test/graphql/fixtures/vendure/vendure-shop-api.graphql')
          .readAsStringSync();
      final schema = SdlParser.parse(sdl);

      expect(schema.queryTypeName, 'Query');
      expect(schema.mutationTypeName, 'Mutation');
      expect(schema.getType('Product'), isA<GraphQLObjectType>());
      expect(schema.getType('Order'), isA<GraphQLObjectType>());
      expect(schema.getType('Money'), isA<GraphQLScalarType>());
      expect(schema.getType('JSON'), isA<GraphQLScalarType>());
      expect(
        schema.getType('AddPaymentToOrderResult'),
        isA<GraphQLUnionType>(),
      );
      final addPayment =
          schema.getType('AddPaymentToOrderResult')! as GraphQLUnionType;
      expect(addPayment.possibleTypes, contains('Order'));
      expect(schema.getType('CurrencyCode'), isA<GraphQLEnumType>());

      final order = schema.getType('Order')! as GraphQLObjectType;
      final total = order.fields.firstWhere((f) => f.name == 'totalWithTax');
      expect(total.type.innerType.name, 'Money');
    });

    test('a reference declared before its target resolves complete', () {
      // Query is declared first, Product references ProductVariant declared
      // last: a single resolution pass would capture empty stubs transitively.
      final schema = SdlParser.parse('''
type Query { product: Product }
type Product { id: ID! variant: ProductVariant }
type ProductVariant { sku: String! }
''');
      final query = schema.getQueryType()!;
      final product = query.fields.single.type.innerType as GraphQLObjectType;
      expect(product.fields.map((f) => f.name), contains('id'));
      final variant =
          product.fields.firstWhere((f) => f.name == 'variant').type.innerType
              as GraphQLObjectType;
      expect(variant.fields.map((f) => f.name), contains('sku'));
    });

    test('rejects a reference to a type the document never declares', () {
      expect(
        () => SdlParser.parse('type Query { ghost: Missing }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            contains('Missing'),
          ),
        ),
      );
    });

    test('rejects a schema header root the document never declares', () {
      // The header's root names are resolved like any other reference: a
      // `query: Ghost` root with no `type Ghost` must fail instead of
      // silently producing a schema whose query type does not exist
      // (mutation survivor builtin.function.removeVoidCall2_0, issue #1370).
      expect(
        () => SdlParser.parse('schema { query: Ghost }\ntype Query { id: ID }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            contains("Type 'Ghost' referenced but not found in schema"),
          ),
        ),
      );
    });

    test('rejects an unknown top-level construct with its line', () {
      expect(
        () => SdlParser.parse('type Query { ok: String }\nfrobnicate Query'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            // The whole sentence is asserted on purpose: a contains() on the
            // token alone let a mutant that rewrote "top-level" to "top+level"
            // survive with the suite green (issue #1367).
            "Unexpected top-level construct 'frobnicate' (line 2)",
          ),
        ),
      );
    });

    test('rejects an unknown schema root with its line', () {
      expect(
        () => SdlParser.parse('schema { frobnicate: Query }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            // The whole sentence is asserted on purpose: a contains() on the
            // root name alone let the `_fail` call be deleted with the suite
            // green (issue #1368).
            "Unknown schema root 'frobnicate' (line 1)",
          ),
        ),
      );
    });

    test('accepts a leading ampersand in implements', () {
      final schema = SdlParser.parse('''
interface A { id: ID }
interface B { name: String }
type X implements & A & B { id: ID, name: String }
''');

      final x = schema.getType('X')! as GraphQLObjectType;
      expect(x.interfaces, ['A', 'B']);
    });

    test('accepts a leading pipe in a union', () {
      final schema = SdlParser.parse('''
type Product { id: ID }
type Order { id: ID }
union SearchResult = | Product | Order
''');

      expect(
        (schema.getType('SearchResult')! as GraphQLUnionType).possibleTypes,
        ['Product', 'Order'],
      );
    });

    test('accepts a leading pipe in directive locations', () {
      // A directive definition is consumed and ignored, but its location list
      // is still grammar: a leading '|' is legal SDL and must be consumed as
      // punctuation, not read as a location name (issue #1371).
      final schema = SdlParser.parse('''
directive @tag(name: String) on | FIELD_DEFINITION | OBJECT
type Query { id: ID }
''');

      expect(schema.getType('Query'), isA<GraphQLObjectType>());
    });

    test('rejects a malformed numeric literal with its line', () {
      expect(
        // Line 2 carries the malformed literal.
        () => SdlParser.parse('input Options {\n  take: Float = 1.2.3\n}'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            allOf(contains('1.2.3'), contains('line 2')),
          ),
        ),
      );
    });

    test('rejects truncated SDL naming the unclosed delimiter', () {
      const cases = {
        'type Query {\n  id: ID\n': "Unclosed '{' opened at line 1",
        'type Query {\n  f(a: String\n': "Unclosed '(' opened at line 2",
        'input Options {\n  tags: [String] = ["a"\n':
            "Unclosed '[' opened at line 2",
        'type Query {\n  "desc"\n': "Unclosed '{' opened at line 1",
        'type Query { f("desc"\n': "Unclosed '(' opened at line 1",
        'type Query @d(a: String\n': "Unclosed '(' opened at line 1",
        'directive @d(a: String\n': "Unclosed '(' opened at line 1",
      };
      cases.forEach((sdl, message) {
        expect(
          () => SdlParser.parse(sdl),
          throwsA(
            isA<SchemaParseError>().having(
              (e) => e.message,
              'message',
              message,
            ),
          ),
          reason: sdl,
        );
      });
    });

    test('ignores directives and descriptions on members', () {
      final schema = SdlParser.parse('''
"query root"
type Query {
  "a field"
  old: String @deprecated(reason: "gone")
}
''');
      final query = schema.getQueryType()!;
      expect(query.fields.single.name, 'old');
      expect(query.fields.single.isDeprecated, isTrue);
    });

    test('rejects an unknown schema root', () {
      expect(
        () => SdlParser.parse('schema { bogus: Query }\ntype Query { id: ID }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            contains('Unknown schema root'),
          ),
        ),
      );
    });

    test('rejects a type declared more than once', () {
      expect(
        () => SdlParser.parse('type Query { id: ID }\ntype Query { id: ID }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            contains('more than once'),
          ),
        ),
      );
    });

    test('rejects a schema root the document never declares', () {
      expect(
        () =>
            SdlParser.parse('schema { query: Missing }\ntype Query { id: ID }'),
        throwsA(
          isA<SchemaParseError>().having(
            (e) => e.message,
            'message',
            contains('Missing'),
          ),
        ),
      );
    });

    test('parses a directive definition with its locations', () {
      final schema = SdlParser.parse(
        'directive @tag(reason: String) repeatable on FIELD | QUERY\n'
        'type Query { id: ID }',
      );
      expect(schema.getQueryType()!.name, 'Query');
    });

    test('parses a federation schema header carrying directives', () {
      // Apollo Federation v2 headers put directives before the root block:
      // `schema @link(...) { query: Query }` used to fail with
      // "Expected '{', got '@'" (issue #2191).
      final schema = SdlParser.parse('''
schema @link(url: "https://apollo.dev/graphql/link/v1.0") {
  query: Query
}
type Query {
  id: ID!
}
''');

      expect(schema.queryTypeName, 'Query');
      expect(schema.getQueryType()?.name, 'Query');
    });

    test('parses a schema header with several directives', () {
      final schema = SdlParser.parse('''
schema @link(url: "https://apollo.dev/graphql/link/v1.0")
    @contact(name: "team") {
  query: Query
}
type Query {
  id: ID
}
''');

      expect(schema.queryTypeName, 'Query');
    });
  });
}
