import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

void main() {
  group('GraphqlDocumentReader', () {
    test('tokenizes and parses an operation with variables and a fragment',
        () {
      final document = GraphqlDocumentParser.parse(r'''
query GetProduct($id: ID!, $take: Int = 10) {
  aliased: product(id: $id) {
    ...ProductFields
  }
}

fragment ProductFields on Product {
  id
}
''');

      final operation = document.operation();
      expect(operation.name, 'GetProduct');
      expect(operation.variables.map((v) => v.name), <String>['id', 'take']);
      expect(document.fragments['ProductFields']!.name, 'ProductFields');
    });

    test('rejects a malformed document naming the line', () {
      expect(
        () => GraphqlDocumentParser.parse('query Broken {'),
        throwsA(
          isA<GraphqlDocumentError>().having(
            (error) => error.message,
            'message',
            contains('line'),
          ),
        ),
      );
    });
  });
}
