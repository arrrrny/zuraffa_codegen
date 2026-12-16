// Paired test for
// zuraffa_codegen/lib/src/graphql/document/graphql_document.dart:
// the executable-document MODEL (lookup, response keys, error surface).
//
// Parsing is asserted by graphql_document_parser_test.dart; printing by
// graphql_document_printer_test.dart; building by document_builder_test.dart.
// This file owns the contracts the model itself guarantees once it exists,
// whichever parser produced it.

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

GraphqlOperationNode _operation(String name) => GraphqlOperationNode(
  name: name,
  kind: GraphqlDocumentKind.query,
  variables: const [],
  selection: const GraphqlSelectionSet([]),
);

void main() {
  group('GraphqlDocument.operation', () {
    test('returns the only operation when no name is asked for', () {
      final document = GraphqlDocument(
        operations: [_operation('GetProduct')],
        fragments: const {},
      );

      expect(document.operation().name, 'GetProduct');
    });

    test('returns the named operation out of several', () {
      final document = GraphqlDocument(
        operations: [_operation('GetProduct'), _operation('AddItem')],
        fragments: const {},
      );

      expect(document.operation('AddItem').name, 'AddItem');
    });

    test('names the missing operation when the name is unknown', () {
      final document = GraphqlDocument(
        operations: [_operation('GetProduct')],
        fragments: const {},
      );

      expect(
        () => document.operation('AddItem'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains("No operation named 'AddItem'"),
          ),
        ),
      );
    });

    test('refuses a name declared twice instead of picking one', () {
      final document = GraphqlDocument(
        operations: [_operation('GetProduct'), _operation('GetProduct')],
        fragments: const {},
      );

      expect(
        () => document.operation('GetProduct'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('declared more than once'),
          ),
        ),
      );
    });

    test('demands a name when the document declares several operations', () {
      final document = GraphqlDocument(
        operations: [_operation('GetProduct'), _operation('AddItem')],
        fragments: const {},
      );

      expect(
        () => document.operation(),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('declares 2 operations; name one'),
          ),
        ),
      );
    });
  });

  group('GraphqlFieldNode.responseKey', () {
    test('is the alias when the selection renames the field', () {
      const field = GraphqlFieldNode(name: 'product', alias: 'aliased');

      expect(field.responseKey, 'aliased');
    });

    test('is the field name when it is not aliased', () {
      const field = GraphqlFieldNode(name: 'product');

      expect(field.responseKey, 'product');
    });
  });

  group('GraphqlDocumentError', () {
    test('carries the message and names itself in toString', () {
      final error = GraphqlDocumentError('Expected a name, got (line 4)');

      expect(error.message, 'Expected a name, got (line 4)');
      expect(
        error.toString(),
        'GraphqlDocumentError: Expected a name, got (line 4)',
      );
    });
  });

  group('GraphqlSelectionSet', () {
    test('keeps selections in source order and inside the sealed family', () {
      const set = GraphqlSelectionSet([
        GraphqlFieldNode(name: 'id'),
        GraphqlFragmentSpreadNode('ProductFields'),
        GraphqlInlineFragmentNode(
          onType: 'Order',
          selection: GraphqlSelectionSet([]),
        ),
      ]);

      expect(set.selections, hasLength(3));
      expect(set.selections[0], isA<GraphqlFieldNode>());
      expect((set.selections[0] as GraphqlFieldNode).name, 'id');
      expect(
        (set.selections[1] as GraphqlFragmentSpreadNode).name,
        'ProductFields',
      );
      expect((set.selections[2] as GraphqlInlineFragmentNode).onType, 'Order');
    });
  });
}
