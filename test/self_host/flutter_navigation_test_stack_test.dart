/// Pairs with `lib/src/self_host/flutter_navigation_test_stack.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_stack.dart';

/// The stack and port tests of the emitted navigation suite (issue #769).
void main() {
  group('navigationTestStackBody', () {
    test('carries the stack, port and parameter regressions', () {
      for (final name in <String>[
        'push onto a mounted shell lands on the shell',
        'a missing path parameter answers a typed failure',
        'the port stream is broadcast and disposal is idempotent',
        'a tab switch with a missing parameter keeps the location',
      ]) {
        expect(navigationTestStackBody, contains(name), reason: name);
      }
    });
  });
}
