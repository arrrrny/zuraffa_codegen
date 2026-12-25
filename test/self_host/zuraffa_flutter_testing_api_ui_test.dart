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

    test(
      'scrollTo keeps contractId a required positional in the implementation',
      () {
        // The emitted implementation must declare scrollTo with a required
        // positional String contractId, matching the ZfaE2eUi interface. A
        // mutation that drops it from the required list (the
        // builtin.list.clear_0 survivor) emits scrollTo() while the body still
        // references contractId — the mutant must not pass silently.
        expect(
          api,
          contains(r'''  Future<void> scrollTo(String contractId) {
    return _act('scrollIntoView', contractId, const <String, Object?>{});
  }'''),
          reason:
              'the UI plane drops scrollTo\'s required contractId parameter',
        );
        expect(
          api,
          isNot(
            contains(r'''  Future<void> scrollTo() {
    return _act('scrollIntoView', contractId, const <String, Object?>{});
  }'''),
          ),
          reason: 'scrollTo must not lose its required contractId parameter',
        );
      },
    );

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
