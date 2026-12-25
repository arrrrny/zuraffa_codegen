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

    test('enterText declares contractId and text as required positionals', () {
      // Mutation survivor (issue #1524): builtin.list.clear_0 empties the
      // `required:` list of the enterText descriptor at
      // lib/src/self_host/zuraffa_flutter_testing_api_ui.dart:109. The emitted
      // method then drops both positionals its body still reads, while the
      // action-name assertions above stay green. Pin the emitted signature so
      // the change cannot pass silently.
      expect(
        api,
        contains('''
  @override
  Future<void> enterText(String contractId, String text) {
    return _act('enterText', contractId, <String, Object?>{'text': text});
  }'''),
      );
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
  });
}
