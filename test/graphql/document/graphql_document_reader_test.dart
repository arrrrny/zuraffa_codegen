import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document_printer.dart';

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
  });

  group('issue 2292 — block-string escapes and control-char quoting', () {
    test(
      'round-trips a block string containing \\""" through print and re-parse',
      () {
        // GraphQL spec §2.9.4: inside a block string, `\"""` is content, not
        // the terminator. On the unfixed tree this throws "Unterminated block
        // string".
        const source = r'query Q { f(a: """x\"""y""") }';
        final document = GraphqlDocumentParser.parse(source);
        final field =
            document.operation().selection.selections.single
                as GraphqlFieldNode;
        // The escaped quote survived the scan and is escaped in the printed
        // value.
        expect(field.arguments['a'], contains(r'\"'));

        final printed = GraphqlDocumentPrinter.print(
          document.operation(),
          document.fragments,
        );
        // The printed document is valid and stable, and the triple-quote
        // content survived (escaped), not truncated.
        expect(() => GraphqlDocumentParser.parse(printed), returnsNormally);
        expect(
          GraphqlDocumentPrinter.print(
            document.operation(),
            document.fragments,
          ),
          printed,
        );
      },
    );

    test('escapes control characters in a block string value when printed', () {
      final document = GraphqlDocumentParser.parse(
        'query Q { f(note: """line1\nline2\tend""") }',
      );
      final field =
          document.operation().selection.selections.single as GraphqlFieldNode;
      final value = field.arguments['note']!;
      // The value is a quoted string with the control characters escaped,
      // not a raw newline/tab inside the quotes.
      expect(value, contains(r'\n'));
      expect(value, contains(r'\t'));
      expect(value, isNot(contains('\n')));
      expect(value, isNot(contains('\t')));
    });
  });

  group('issue 2292 — number lexing', () {
    test('rejects malformed number literals with FormatException', () {
      for (final bad in ['-', '1..2', '1.', '1e', '1e+', '01', '--1']) {
        expect(
          () => GraphqlDocumentParser.parse('query Q { f(a: $bad) }'),
          throwsA(isA<FormatException>()),
          reason: 'expected "$bad" to be rejected as a malformed number',
        );
      }
    });

    test('accepts valid number literals (negative control)', () {
      for (final good in [
        '0',
        '1',
        '-1',
        '1.5',
        '-0.5',
        '1e3',
        '1E+3',
        '1e-3',
        '1.5e-3',
      ]) {
        final document = GraphqlDocumentParser.parse('query Q { f(a: $good) }');
        final field =
            document.operation().selection.selections.single
                as GraphqlFieldNode;
        expect(field.arguments['a'], good, reason: 'value "$good"');
      }
    });
  });

  group('issue 2292 — recursion depth limit', () {
    String nestedListValue(int depth) =>
        'query Q { f(a: ${'[' * depth}1${']' * depth}) }';

    test('throws FormatException for a list value nested deeper than 64', () {
      expect(
        () => GraphqlDocumentParser.parse(nestedListValue(70)),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException for nested selections deeper than 64', () {
      final source = 'query Q { ${'a{' * 70} id ${'}' * 70} }';
      expect(
        () => GraphqlDocumentParser.parse(source),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException for nested list types deeper than 64', () {
      final dollar = r'$';
      final source = "query Q(${dollar}x: ${'[' * 70}String${']' * 70}) { id }";
      expect(
        () => GraphqlDocumentParser.parse(source),
        throwsA(isA<FormatException>()),
      );
    });

    test('parses a document within the depth limit (negative control)', () {
      expect(
        () => GraphqlDocumentParser.parse(nestedListValue(30)),
        returnsNormally,
      );
    });
  });
}
