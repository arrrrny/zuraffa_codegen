/// Pairs with `lib/src/self_host/flutter_navigation_test_parser.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_parser.dart';

/// The parser and buffer groups of the emitted navigation test suite
/// (issue #769).
void main() {
  group('navigationTestParserBody', () {
    test('carries the parser and deep-link buffer groups', () {
      for (final marker in [
        "group('ZfaRouteInformationParser'",
        "group('ZfaDeepLinkBuffer'",
      ]) {
        expect(navigationTestParserBody, contains(marker), reason: marker);
      }
    });
  });
}
