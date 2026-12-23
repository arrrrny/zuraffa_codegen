import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The value types of the E2E API: a node parses the app's tree answer
/// defensively, flattens depth first and round-trips its wire form.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eNode', () {
    test('parses a contractId-keyed tree', () {
      expect(api, contains('factory ZfaE2eNode.fromJson('));
      expect(api, contains('if (rawChildren is Map<String, Object?>)'));
      expect(
        api,
        contains('ZfaE2eNode.fromJson(entry.value, fallbackId: entry.key)'),
      );
    });

    test('flattens depth first and finds by contract id', () {
      expect(api, contains('Iterable<ZfaE2eNode> get flattened sync*'));
      expect(api, contains('yield* child.flattened;'));
      expect(api, contains('ZfaE2eNode? find(String contractId)'));
    });
  });

  group('ZfaE2eTreeDiff', () {
    test('classifies added, removed and changed contract ids', () {
      expect(api, contains('factory ZfaE2eTreeDiff.between('));
      expect(api, contains('final added = <String>['));
      expect(api, contains('final removed = <String>['));
      expect(
        api,
        contains('if (_signature(previous) != _signature(entry.value))'),
      );
    });
  });

  group('ZfaE2eRect', () {
    test('reads both wire shapes and defaults to zero', () {
      expect(api, contains('factory ZfaE2eRect.fromJson(Object? json)'));
      expect(
        api,
        contains('const ZfaE2eRect(left: 0, top: 0, width: 0, height: 0)'),
      );
    });
  });
}
