import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/transaction/conflict_detector.dart';
import 'package:zuraffa_codegen/src/core/transaction/content_hash.dart';

void main() {
  group('content_hash.hashContent', () {
    test('pins the 31-bit rolling-hash values', () {
      expect(hashContent('a'), 97);
      expect(hashContent('ab'), 3105);
      expect(hashContent('abc'), 96354);
      expect(hashContent(''), 0);
    });

    test('matches the pinned ConflictDetector.hashContent API', () {
      for (final s in [
        'a',
        'ab',
        'abc',
        'x' * 5000,
        'hello world',
        'Ünïcode ✓',
      ]) {
        expect(hashContent(s), ConflictDetector.hashContent(s));
      }
    });

    test('pins long and unicode inputs (exercises the 31-bit mask)', () {
      expect(hashContent('x' * 5000), 1328282624);
      expect(hashContent('hello world'), 1794106052);
      expect(hashContent('Ünïcode ✓'), 532484093);
      expect(
        hashContent('the quick brown fox jumps over the lazy dog'),
        64664947,
      );
    });
  });

  group('content_hash.contentDigest', () {
    test('pins SHA-256 hex digests', () {
      expect(
        contentDigest(''),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        contentDigest('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });
  });
}
