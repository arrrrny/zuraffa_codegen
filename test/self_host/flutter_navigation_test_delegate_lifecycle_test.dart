/// Pairs with
/// `lib/src/self_host/flutter_navigation_test_delegate_lifecycle.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_delegate_lifecycle.dart';

/// The redirect-race, readiness and disposal contracts of the emitted
/// navigation test suite (issue #769).
void main() {
  group('navigationTestDelegateLifecycleBody', () {
    test('carries the redirect-race, readiness and disposal contracts', () {
      for (final marker in [
        'a cancelled navigation context aborts the redirect chain',
        'a superseded redirect neither mutates the stack nor notifies',
        'parks a cold-start deep link until the app is ready',
        'disposal closes the state stream and is idempotent',
      ]) {
        expect(
          navigationTestDelegateLifecycleBody,
          contains(marker),
          reason: marker,
        );
      }
    });

    test('pins the tab-pop page route block verbatim', () {
      // Mutation survivor: builtin.function.arg4_1 swapped the two
      // whitespace-only closing-paren lines of this block at
      // lib/src/self_host/flutter_navigation_test_delegate_lifecycle.dart:173.
      // The formatter normalizes that indentation, so the emitted golden
      // passes straight through it; the raw template text is what pins the
      // block (issue #1764).
      expect(
        navigationTestDelegateLifecycleBody,
        contains('''
    unawaited(
      tab.push(
        PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Text('inner'),
        ),
      ),
    );'''),
      );
    });
  });
}
