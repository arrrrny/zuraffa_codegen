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

    test('toggle declares its required contractId positional', () {
      // The generated toggle must still take the contract it acts on. A
      // survivor here (builtin.list.clear_0 on the descriptor's required
      // list) would emit `Future<void> toggle()` and drop the target.
      expect(api, contains('Future<void> toggle(String contractId) {'));
    });

    test('explains a timeout with route, contract ids and pending tasks', () {
      expect(
        api,
        contains("pending = _stringList(described['pendingTasks']);"),
      );
      expect(api, contains('visibleContractIds: visible,'));
      expect(api, contains('pendingTasks: pending,'));
    });
  });
}
