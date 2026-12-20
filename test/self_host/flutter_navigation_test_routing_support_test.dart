import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_routing_support.dart';

/// The stack-routing half of the emitted navigation test suite (issue #769).
void main() {
  group('navigationTestRoutingSupportBody', () {
    test('carries the stack-routing tests that follow the tab-shell half', () {
      for (final name in [
        'a redirected match does not switch the tab',
        'a removed middle page removes its own stack entry',
        'a redirect loop answers a typed cycle failure',
      ]) {
        expect(navigationTestRoutingSupportBody, contains(name), reason: name);
      }
    });

    test('opens with the routing tests, not the tab-shell ones', () {
      expect(
        navigationTestRoutingSupportBody.trimLeft(),
        startsWith("test('a redirected match does not switch the tab'"),
      );
      expect(
        navigationTestRoutingSupportBody,
        isNot(contains('the tab shell keeps each tab alive across switches')),
      );
    });
  });
}
