import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_routing.dart';

/// The routing half of the emitted navigation test suite (issue #769).
void main() {
  group('navigationTestRoutingBody', () {
    test('carries the tab-shell and stack-routing regressions', () {
      for (final name in <String>[
        'the tab shell keeps each tab alive across switches',
        'a tab switch keeps the query string',
        'a tab switch runs the tab guard',
        'each tab branch receives its own resolved state',
        'push onto a mounted shell lands on the shell',
        'a shell root branch expands its tab template',
        'a branch with a missing parameter builds from the shell state',
        'a redirect target runs its own guard',
        'a redirect loop answers a typed cycle failure',
        'a deep link branch keeps its ingress and source URI',
        'a tab shell without branch states builds from its state',
        'a tab push onto a mounted shell brings the shell forward',
        'the last tab tap wins over a pending guard',
      ]) {
        expect(navigationTestRoutingBody, contains(name), reason: name);
      }
    });
  });
}
