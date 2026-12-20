import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_core.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_routing.dart';

/// The delegate-core half of the emitted navigation test suite (issue #769).
void main() {
  group('navigationTestCoreBody', () {
    test('carries the pattern, parser, buffer and delegate groups', () {
      for (final marker in [
        "group('ZfaRoutePattern'",
        "group('ZfaRouteInformationParser'",
        "group('ZfaDeepLinkBuffer'",
        "group('ZfaRouterDelegate'",
      ]) {
        expect(navigationTestCoreBody, contains(marker), reason: marker);
      }
    });

    test('completes into a main when the routing half closes it', () {
      expect(
        parseString(
          content:
              'void main() {\n$navigationTestCoreBody$navigationTestRoutingBody\n}',
          throwIfDiagnostics: false,
        ).errors,
        isEmpty,
      );
    });
  });
}
