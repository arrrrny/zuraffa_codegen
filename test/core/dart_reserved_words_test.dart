/// Pairs with `lib/src/core/dart_reserved_words.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/dart_reserved_words.dart';

void main() {
  group('dartReservedWords', () {
    test('carries the words both former tables disagreed on', () {
      // `scaffold.dart` had the lowercase built-in identifiers, the browser
      // RPC plugin had the capitalized `Function`: the shared table is their
      // union, so neither caller regresses.
      expect(dartReservedWords, containsAll(['function', 'type', 'Function']));
    });

    test('carries the core language keywords', () {
      expect(
        dartReservedWords,
        containsAll([
          'abstract',
          'await',
          'class',
          'const',
          'extends',
          'final',
          'implements',
          'import',
          'part',
          'return',
          'sealed',
          'switch',
          'yield',
        ]),
      );
    });

    test('does not carry ordinary identifiers', () {
      expect(dartReservedWords, isNot(contains('product')));
      expect(dartReservedWords, isNot(contains('ctx')));
      expect(dartReservedWords, isNot(contains('storage')));
    });
  });
}
