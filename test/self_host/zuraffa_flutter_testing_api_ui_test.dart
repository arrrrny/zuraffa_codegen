import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The extension-backed UI plane: every operation is one `ext.zuraffa.*`
/// request, and a wait that does not settle reports the live state.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eExtensionUi', () {
    test('reads the tree and diffs against the last one', () {
      expect(
        api,
        contains('final class ZfaE2eExtensionUi implements ZfaE2eUi'),
      );
      expect(
        api,
        contains("final answer = _answer('tree', await _driver.call('tree'));"),
      );
      expect(api, contains('return _lastTree = node;'));
      expect(api, contains('final previous = before ?? _lastTree;'));
    });

    test('waits app-side, then re-reads the node', () {
      expect(api, contains("'action': 'waitFor',"));
      expect(api, contains("'target': contractId,"));
      expect(api, contains('throw await _timeout('));
    });

    test('sends every action through ui.act', () {
      for (final action in <String>[
        "'tap'",
        "'enterText'",
        "'toggle'",
        "'select'",
        "'scrollIntoView'",
      ]) {
        expect(
          api,
          contains(action),
          reason: 'the UI plane never sends $action',
        );
      }
      expect(api, contains("'action': action,"));
      expect(api, contains("'target': contractId,"));
      expect(api, contains('...payload,'));
    });

    test('waits idle through the app hook', () {
      expect(api, contains("'action': 'waitIdle',"));
    });

    test('explains a timeout with route, contract ids and pending tasks', () {
      expect(
        api,
        contains("pending = _stringList(described['pendingTasks']);"),
      );
      expect(api, contains('visibleContractIds: visible,'));
      expect(api, contains('pendingTasks: pending,'));
    });

    test('declares _act action, contractId and payload as required positional parameters', () {
      // The emitted signature is the contract this method's body depends
      // on: emptying the `required:` list drops the parameters the body
      // reads, and a body-only assertion would not notice. Pin the
      // signature itself so the change cannot pass silently. (Mutation
      // survivor: builtin.list.clear_0 on the `required:` list of the
      // `_act` method.)
      final signature = RegExp(r'Future<void> _act\(([\s\S]*?)\)\s*async')
          .firstMatch(api);
      expect(signature, isNotNull, reason: 'the emitted _act method');
      final params = signature!.group(1)!;
      expect(params, contains('String action'));
      expect(params, contains('String contractId'));
      expect(params, contains('Map<String, Object?> payload'));
      expect(params, isNot(contains('String? action')));
      expect(params, isNot(contains('String? contractId')));
      expect(params, isNot(contains('Map<String, Object?>? payload')));
    });
  });
}
