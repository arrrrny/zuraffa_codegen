/// Pairs with `lib/src/self_host/flutter_navigation_test_pattern.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_pattern.dart';

/// The pattern group of the emitted navigation test suite (issue #769).
void main() {
  group('navigationTestPatternBody', () {
    test('carries the ZfaRoutePattern group', () {
      expect(navigationTestPatternBody, contains("group('ZfaRoutePattern'"));
    });
  });
}
