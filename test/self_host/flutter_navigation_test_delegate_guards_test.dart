/// Pairs with `lib/src/self_host/flutter_navigation_test_delegate_guards.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_delegate_guards.dart';

/// The redirect-guard contracts of the emitted navigation test suite
/// (issue #769).
void main() {
  group('navigationTestDelegateGuardBody', () {
    test('carries the redirect chain and guard context contracts', () {
      for (final marker in [
        'a redirect chain evaluates every destination guard',
        'a redirect cycle answers a typed failure instead of hanging',
        'a redirect that never settles answers a typed hop-limit failure',
        'a redirect guard receives the navigation call context',
      ]) {
        expect(
          navigationTestDelegateGuardBody,
          contains(marker),
          reason: marker,
        );
      }
    });
  });
}
