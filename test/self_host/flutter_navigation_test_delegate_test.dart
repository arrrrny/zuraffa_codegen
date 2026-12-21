/// Pairs with `lib/src/self_host/flutter_navigation_test_delegate.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_delegate.dart';

/// The core delegate contracts of the emitted navigation test suite
/// (issue #769).
void main() {
  group('navigationTestDelegateBody', () {
    test('carries the delegate navigation and redirect contracts', () {
      for (final marker in [
        "group('ZfaRouterDelegate'",
        'navigates by name and pops back',
        'a deep link keeps its ingress and source URI',
        'a redirect chain evaluates every destination guard',
        'a redirect guard receives the navigation call context',
      ]) {
        expect(navigationTestDelegateBody, contains(marker), reason: marker);
      }
    });

    test('simple index interpolations do not carry unnecessary braces', () {
      expect(navigationTestDelegateBody, contains("name: 'r\$index'"));
      expect(navigationTestDelegateBody, contains("path: '/r\$index'"));
      expect(
        navigationTestDelegateBody,
        contains("builder: (state) => Text('/r\$index')"),
      );
      expect(navigationTestDelegateBody, isNot(contains(r'r${index}')));
      expect(
        navigationTestDelegateBody,
        contains(r"'/r${index + 1}'"),
        reason: 'arithmetic still requires interpolation braces',
      );
    });
  });
}
