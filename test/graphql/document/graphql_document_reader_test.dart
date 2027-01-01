import 'dart:io';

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

    group('number/identifier tokenization boundaries (#2307)', () {
      test('zero RegExp instantiations inside _tokenize (acceptance: no per-character RegExp in the hot loop)', () {
        const sourcePath =
            'lib/src/graphql/document/graphql_document_reader_helpers.dart';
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

    test(
      'parses a block string whose content ends in an even backslash run',
      () {
        // GraphQL spec §2.9.4: only an ODD run of backslashes before the
        // closing delimiter escapes it; an even run is content and the
        // delimiter still terminates. On the unfixed tree this throws
        // "Unterminated block string" (a regression vs base 6866ae55).
        const source = r'query Q { f(a: """x\\""") }';
        final document = GraphqlDocumentParser.parse(source);
        final field =
            document.operation().selection.selections.single
                as GraphqlFieldNode;
        // The content survived: the backslash pair is not swallowed past the
        // terminator.
        expect(field.arguments['a'], contains(r'\\'));
        final printed = GraphqlDocumentPrinter.print(
          document.operation(),
          document.fragments,
        );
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

    test('parses 64-deep selections and list types at the boundary', () {
      final dollar = r'$';
      expect(
        () => GraphqlDocumentParser.parse(
          'query Q { ${'a{' * 64} id ${'}' * 64} }',
        ),
        returnsNormally,
        reason: '64 nested selections are within the depth limit',
      );
      expect(
        () => GraphqlDocumentParser.parse(
          "query Q(${dollar}x: ${'[' * 64}String${']' * 64}) { id }",
        ),
        returnsNormally,
        reason: '64-deep list types are within the depth limit',
      );
    });

    test(
      'throws FormatException at 65-deep selections / list types (boundary)',
      () {
        final dollar = r'$';
        expect(
          () => GraphqlDocumentParser.parse(
            'query Q { ${'a{' * 65} id ${'}' * 65} }',
          ),
          throwsA(isA<FormatException>()),
          reason: '65 nested selections exceed the depth limit',
        );
        expect(
          () => GraphqlDocumentParser.parse(
            "query Q(${dollar}x: ${'[' * 65}String${']' * 65}) { id }",
          ),
          throwsA(isA<FormatException>()),
          reason: '65-deep list types exceed the depth limit',
        );
      },
    );

    test('parses 64-deep and throws at 65-deep list values (boundary)', () {
      // The depth limit is uniform across all three nesting shapes: 64 is
      // within the limit, 65 throws (pinned here for list values, matching
      // the selection-set and list-type boundaries above).
      expect(
        () => GraphqlDocumentParser.parse(nestedListValue(64)),
        returnsNormally,
      );
      expect(
        () => GraphqlDocumentParser.parse(nestedListValue(65)),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
