/// Pairs with `lib/src/graphql/sdl/sdl_tokenizer.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_tokenizer.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

/// The `(kind, value, line)` triples [source] tokenizes to, without the eof.
List<(SdlTokenKind, String, int)> triples(String source) => [
  for (final token in tokenizeSdl(source))
    if (token.kind != SdlTokenKind.eof) (token.kind, token.value, token.line),
];

void main() {
  group('tokenizeSdl', () {
    test('always ends with one eof token carrying the last line', () {
      final tokens = tokenizeSdl('type Query {\n  field: String\n}');
      expect(tokens.last.kind, SdlTokenKind.eof);
      expect(tokens.last.value, isEmpty);
      expect(tokens.last.line, 3);
      expect(
        tokens.where((token) => token.kind == SdlTokenKind.eof),
        hasLength(1),
      );
    });

    test('drops whitespace, commas and comments, keeping line numbers', () {
      expect(triples('type, A # a comment\n {\n  x: Int\n}'), [
        (SdlTokenKind.name, 'type', 1),
        (SdlTokenKind.name, 'A', 1),
        (SdlTokenKind.punctuation, '{', 2),
        (SdlTokenKind.name, 'x', 3),
        (SdlTokenKind.punctuation, ':', 3),
        (SdlTokenKind.name, 'Int', 3),
        (SdlTokenKind.punctuation, '}', 4),
      ]);
    });

    test('a block string keeps its body, trimmed, and advances the line', () {
      final tokens = tokenizeSdl('"""\n  the description\n"""\ntype A');
      final string = tokens.first;
      expect(string.kind, SdlTokenKind.string);
      expect(string.value, 'the description');
      // The token carries the line the block string ENDS on: its newlines are
      // counted before the token is added, so a failure after it names the line
      // the reader is actually on.
      expect(string.line, 3);
      expect(tokens[1].value, 'type');
      expect(tokens[1].line, 4);
    });

    test('a string keeps its escapes verbatim', () {
      final tokens = tokenizeSdl(r'"a \"quoted\" word"');
      expect(tokens.first.kind, SdlTokenKind.string);
      expect(tokens.first.value, r'a \"quoted\" word');
    });

    test('a number is one token, sign and exponent included', () {
      expect(triples('-1.5e3'), [(SdlTokenKind.number, '-1.5e3', 1)]);
    });

    test('spread is one punctuation token, not three dots', () {
      expect(triples('...'), [(SdlTokenKind.punctuation, '...', 1)]);
    });

    test('every grammar punctuation character is its own token', () {
      const punctuation = '!\$&():=@[]{|}';
      final tokens = tokenizeSdl(punctuation);
      expect(
        tokens
            .where((token) => token.kind == SdlTokenKind.punctuation)
            .map((token) => token.value)
            .join(),
        punctuation,
      );
    });

    test('an unterminated string fails with its line, never silently', () {
      expect(
        () => tokenizeSdl('type A\n"""\n unterminated'),
        throwsA(
          isA<SchemaParseError>().having(
            (error) => error.message,
            'message',
            contains('line 2'),
          ),
        ),
      );
      expect(
        () => tokenizeSdl('type A\n"unterminated'),
        throwsA(
          isA<SchemaParseError>().having(
            (error) => error.message,
            'message',
            contains('line 2'),
          ),
        ),
      );
    });

    test('an unexpected character fails with the character and line', () {
      expect(
        () => tokenizeSdl('type A\n  %'),
        throwsA(
          isA<SchemaParseError>().having(
            (error) => error.message,
            'message',
            allOf(contains('%'), contains('line 2')),
          ),
        ),
      );
    });

    test('an empty document is just eof', () {
      expect(tokenizeSdl(''), hasLength(1));
    });
  });
}
