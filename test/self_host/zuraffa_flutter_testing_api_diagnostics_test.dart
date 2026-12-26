import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The structured failures: a timeout is never an opaque TimeoutException.
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)

  group('ZfaE2eTimeout', () {
    test('carries route, visible contract ids and pending tasks', () {
      expect(api, contains('final class ZfaE2eTimeout implements Exception'));
      expect(api, contains('final String? route;'));
      expect(api, contains('final List<String> visibleContractIds;'));
      expect(api, contains('final List<String> pendingTasks;'));
    });

    test('renders every diagnostic in its message', () {
      expect(api, contains("'  route: "));
      expect(api, contains("'  visible contractIds: "));
      expect(api, contains("'  pending tasks: "));
      expect(api, contains("if (detail != null) '  detail: \$detail'"));
    });
  });

  group('the other structured failures', () {
    test('a protocol error names the operation and the answer', () {
      expect(
        api,
        contains('final class ZfaE2eProtocolError implements Exception'),
      );
      expect(
        api,
        contains("'ZfaE2eProtocolError: \$operation answered \$answer'"),
      );
      expect(api, contains(r"'${detail == null ? '' : ' ($detail)'}';"));
    });

    test('an unavailable probe carries its fix hint', () {
      expect(
        api,
        contains('final class ZfaE2eUnavailable implements Exception'),
      );
      expect(api, contains('is not wired (\$fixHint)'));
    });

    test('an app failure exposes its code and message', () {
      expect(api, contains('final class ZfaE2eFailure implements Exception'));
      expect(api, contains("final value = failure['code'];"));
      expect(api, contains("final value = failure['message'];"));
    });
  });
}
