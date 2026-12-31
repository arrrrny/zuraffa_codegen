import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

void main() {
  group('GraphqlDocumentReader', () {
    test('tokenizes and parses an operation with variables and a fragment', () {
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

    group('number/identifier tokenization boundaries (#2307)', () {
      test('zero RegExp instantiations inside _tokenize (acceptance: no per-character RegExp in the hot loop)', () {
        const sourcePath =
            'lib/src/graphql/document/graphql_document_reader.dart';
        final file = File(sourcePath);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'source $sourcePath must exist relative to the package root',
        );
        const signature = 'List<_Token> _tokenize(';
        final source = file.readAsStringSync();
        final start = source.indexOf(signature);
        expect(
          start,
          greaterThan(-1),
          reason: '_tokenize signature not found in $sourcePath',
        );
        // _tokenize is the file's last top-level declaration, so the region
        // from its signature to EOF is exactly its body.
        final body = source.substring(start);
        expect(
          body.contains('RegExp('),
          isFalse,
          reason:
              '_tokenize still constructs a RegExp inside its loops; '
              'hoist it to a range helper or static final (issue #2307)',
        );
      });

      test(
        'keeps negative, decimal and exponent numbers as one number token',
        () {
          final document = GraphqlDocumentParser.parse(r'''
query Q($neg: Float = -1.5e3, $dec: Float = 0.5, $exp: Float = 2.5e-2) {
  a(x: -1, y: 2.5e-2) { id }
}
''');
          final operation = document.operation();
          expect(operation.variables.map((v) => v.defaultValue), [
            '-1.5e3',
            '0.5',
            '2.5e-2',
          ]);
          final field =
              operation.selection.selections.single as GraphqlFieldNode;
          expect(field.name, 'a');
          expect(field.arguments, {'x': '-1', 'y': '2.5e-2'});
        },
      );

      test('keeps identifiers starting with _ or a letter and continuing with digits', () {
        final document = GraphqlDocumentParser.parse(r'''
query Q {
  _private2(x1: UPPER_case9) { id }
}
''');
        final field =
            document.operation().selection.selections.single
                as GraphqlFieldNode;
        expect(field.name, '_private2');
        expect(field.arguments, {'x1': 'UPPER_case9'});
      });

      test('still rejects a digit-leading name, a leading-dot number and a dotted name', () {
        expect(
          () => GraphqlDocumentParser.parse(r'query Q($1x: Int) { a }'),
          throwsA(isA<GraphqlDocumentError>()),
        );
        expect(
          () => GraphqlDocumentParser.parse('query Q { a(.5) }'),
          throwsA(isA<GraphqlDocumentError>()),
        );
        expect(
          () => GraphqlDocumentParser.parse('query Q { a.b }'),
          throwsA(isA<GraphqlDocumentError>()),
        );
      });
    });
  });
}
