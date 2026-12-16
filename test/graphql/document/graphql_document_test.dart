/// Pairs with `lib/src/graphql/document/graphql_document.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

/// A minimal operation, constructible without the parser.
GraphqlOperationNode operation(
  String name, {
  GraphqlDocumentKind kind = GraphqlDocumentKind.query,
  List<GraphqlVariableNode> variables = const <GraphqlVariableNode>[],
}) => GraphqlOperationNode(
  name: name,
  kind: kind,
  variables: variables,
  selection: const GraphqlSelectionSet(<GraphqlSelectionNode>[]),
);

void main() {
  group('GraphqlDocument.operation', () {
    test('a document with one operation selects it without a name', () {
      final document = GraphqlDocument(
        operations: [operation('OnlyOne')],
        fragments: const {},
      );
      expect(document.operation().name, 'OnlyOne');
    });

    test('several operations require the name', () {
      final document = GraphqlDocument(
        operations: [operation('A'), operation('B')],
        fragments: const {},
      );
      expect(
        () => document.operation(),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('name one'),
          ),
        ),
      );
    });

    test('a name picks exactly its operation', () {
      final document = GraphqlDocument(
        operations: [operation('A'), operation('B')],
        fragments: const {},
      );
      expect(document.operation('B').name, 'B');
    });

    test('an absent name is an error naming it', () {
      final document = GraphqlDocument(
        operations: [operation('A')],
        fragments: const {},
      );
      expect(
        () => document.operation('Missing'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('Missing'),
          ),
        ),
      );
    });

    test('two operations sharing a name is an error, not the first one', () {
      final document = GraphqlDocument(
        operations: [operation('Twice'), operation('Twice')],
        fragments: const {},
      );
      expect(
        () => document.operation('Twice'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('more than once'),
          ),
        ),
      );
    });
  });

  group('GraphqlDocumentParser', () {
    test('parses a named query with a variable into the model', () {
      final document = GraphqlDocumentParser.parse(
        r'query GetCountry($code: String!) { '
        r'country(code: $code) { id name } }',
      );
      final parsed = document.operation('GetCountry');
      expect(parsed.kind, GraphqlDocumentKind.query);
      expect(parsed.variables.single.name, 'code');
      expect(parsed.selection.selections, hasLength(1));
    });

    test('a document the grammar cannot read is a GraphqlDocumentError', () {
      expect(
        () => GraphqlDocumentParser.parse('query { '),
        throwsA(isA<GraphqlDocumentError>()),
      );
    });
  });
}
