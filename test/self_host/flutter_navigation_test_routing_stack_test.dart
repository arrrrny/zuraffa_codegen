import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_routing.dart';

/// The stack-routing half of the emitted navigation test suite, asserted
/// through the library `flutter_navigation_test_routing_stack.dart` is a part
/// of.
void main() {
  group('navigationTestRoutingBody stack half', () {
    test('carries the tab-branch, stack and deep-link regressions', () {
      for (final name in <String>[
        'an inactive branch reads only its own parameters',
        'pushing the same route twice keeps both pages',
        'a tab switch expands the tab path with path parameters',
        'a tab switch with a missing parameter keeps the location',
      ]) {
        expect(navigationTestRoutingBody, contains(name), reason: name);
      }
    });
  });
}
