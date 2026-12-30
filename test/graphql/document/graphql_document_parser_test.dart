import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

const _document = r'''
# A Vendure-style pair of operations.
query GetProduct($id: ID!, $options: ProductListOptions = {take: 10}) {
  aliased: product(id: $id) {
    ...ProductFields
    variants(options: $options) @include(if: true) {
      id
    }
  }
}

mutation AddItem($variantId: ID!, $quantity: Int!) {
  addItemToOrder(productVariantId: $variantId, quantity: $quantity) {
    ... on Order {
      id
      code
    }
    ... on ErrorResult {
      errorCode
    }
  }
}

fragment ProductFields on Product {
  id
  name
  featuredAsset {
    preview
  }
}
''';

void main() {
  group('GraphqlDocumentParser', () {
    test('parses every operation and fragment', () {
      final document = GraphqlDocumentParser.parse(_document);

      expect(document.operations, hasLength(2));
      expect(document.operations[0].name, 'GetProduct');
      expect(document.operations[0].kind, GraphqlDocumentKind.query);
      expect(document.operations[1].name, 'AddItem');
      expect(document.operations[1].kind, GraphqlDocumentKind.mutation);
      expect(document.fragments.keys, ['ProductFields']);
      expect(document.fragments['ProductFields']!.onType, 'Product');
    });

    test('parses variable declarations, types and defaults', () {
      final document = GraphqlDocumentParser.parse(_document);
      final variables = document.operations[0].variables;

      expect(variables, hasLength(2));
      expect(variables[0].name, 'id');
      expect(variables[0].type, 'ID!');
      expect(variables[0].defaultValue, isNull);
      expect(variables[1].name, 'options');
      expect(variables[1].type, 'ProductListOptions');
      expect(variables[1].defaultValue, '{take: 10}');
    });

    test('parses aliases, arguments, directives and nested selections', () {
      final document = GraphqlDocumentParser.parse(_document);
      final root = document.operations[0].selection.selections.single;
      expect(root, isA<GraphqlFieldNode>());
      final product = root as GraphqlFieldNode;

      expect(product.name, 'product');
      expect(product.alias, 'aliased');
      expect(product.responseKey, 'aliased');
      expect(product.arguments, {'id': r'$id'});
      expect(product.selection, isNotNull);

      final members = product.selection!.selections;
      expect(members[0], isA<GraphqlFragmentSpreadNode>());
      expect((members[0] as GraphqlFragmentSpreadNode).name, 'ProductFields');

      final variants = members[1] as GraphqlFieldNode;
      expect(variants.name, 'variants');
      expect(variants.arguments, {'options': r'$options'});
      expect(variants.directives, ['@include(if: true)']);
      expect(variants.selection!.selections.single, isA<GraphqlFieldNode>());
    });

    test('parses inline fragments with their type condition', () {
      final document = GraphqlDocumentParser.parse(_document);
      final result =
          document.operations[1].selection.selections.single
              as GraphqlFieldNode;
      final inline = result.selection!.selections
          .whereType<GraphqlInlineFragmentNode>()
          .toList();

      expect(inline.map((f) => f.onType), ['Order', 'ErrorResult']);
      expect(inline[0].selection.selections, hasLength(2));
    });

    test('operation() resolves by name and refuses ambiguity', () {
      final document = GraphqlDocumentParser.parse(_document);
      expect(document.operation('AddItem').kind, GraphqlDocumentKind.mutation);
      expect(() => document.operation(), throwsA(isA<GraphqlDocumentError>()));
      expect(
        () => document.operation('Missing'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (e) => e.message,
            'message',
            contains('Missing'),
          ),
        ),
      );
    });

    test('rejects a type-system definition', () {
      expect(
        () => GraphqlDocumentParser.parse('type Query { id: ID }'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (e) => e.message,
            'message',
            allOf(contains('type-system'), contains('type')),
          ),
        ),
      );
    });

    test('rejects an anonymous operation', () {
      expect(
        () => GraphqlDocumentParser.parse('{ id }'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (e) => e.message,
            'message',
            contains('Anonymous'),
          ),
        ),
      );
    });

    test('rejects a duplicate fragment name', () {
      expect(
        () => GraphqlDocumentParser.parse('''
query Q { product { ...F } }
fragment F on Product { id }
fragment F on Product { name }
'''),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (e) => e.message,
            'message',
            contains('more than once'),
          ),
        ),
      );
    });

    test('rejects a malformed selection with its line', () {
      expect(
        () => GraphqlDocumentParser.parse('query Q {\n  product { id\n}'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (e) => e.message,
            'message',
            contains('line'),
          ),
        ),
      );
    });
  });

  group('block strings', () {
    test('escapes newlines and tabs when a block string becomes a value',
        () {
      final document = GraphqlDocumentParser.parse(
        'query Q { f(note: """line1\nline2\tend""") }',
      );
      final field = document.operation().selection.selections.single
          as GraphqlFieldNode;
      // The value is a quoted string with the control characters escaped,
      // not a raw newline/tab inside the quotes.
      expect(field.arguments['note'], contains(r'line1\nline2\tend'));
      expect(field.arguments['note'], isNot(contains('line1\nline2')));
    });

    test('scans a block string containing \\""" without terminating early',
        () {
      // On the unfixed tree this throws "Unterminated block string".
      final document = GraphqlDocumentParser.parse(
        r'query Q { f(a: """x\"""y""") }',
      );
      final field = document.operation().selection.selections.single
          as GraphqlFieldNode;
      // The quotes survived the scan and are escaped in the value.
      expect(field.arguments['a'], contains(r'\"'));
    });

    test('normalizes a plain block string unchanged (negative control)', () {
      final document = GraphqlDocumentParser.parse(
        'query Q { f(note: """plain""") }',
      );
      final field = document.operation().selection.selections.single
          as GraphqlFieldNode;
      expect(field.arguments['note'], '"plain"');
    });
  });
}
