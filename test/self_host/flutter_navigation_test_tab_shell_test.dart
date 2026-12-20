/// Pairs with `lib/src/self_host/flutter_navigation_test_tab_shell.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_tab_shell.dart';

/// The tab-shell tests of the emitted navigation suite (issue #769).
void main() {
  group('navigationTestTabShellBody', () {
    test('carries the tab-shell regressions', () {
      for (final name in <String>[
        'the tab shell keeps each tab alive across switches',
        'a tab switch keeps the query string',
        'a tab switch runs the tab guard',
        'each tab branch receives its own resolved state',
        'an inactive branch reads only its own parameters',
      ]) {
        expect(navigationTestTabShellBody, contains(name), reason: name);
      }
    });
  });
}
