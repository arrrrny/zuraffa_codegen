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

    // Issue #1765 mutation survivor: builtin.function.arg4_1 matched the
    // `delegate.build(context)` call across its trailing closers and swapped
    // the two closing-paren lines' indentation. The emitted suite still parses
    // and runs identically, so only pinning the emitted text rejects it.
    test('pins the ListenableBuilder closers of the page-removal test', () {
      expect(
        navigationTestDelegateLifecycleBody,
        contains(
          '            builder: (context, _) => delegate.build(context),\n'
          '          ),\n'
          '        ),\n'
          '      );',
        ),
        reason:
            'the page-removal test closes ListenableBuilder, Directionality '
            'and pumpWidget at their own indentation levels',
      );
      expect(
        navigationTestDelegateLifecycleBody,
        isNot(
          contains(
            '            builder: (context, _) => delegate.build(context),\n'
            '        ),\n'
            '          ),\n'
            '      );',
          ),
        ),
        reason: 'swapping the two closer lines must not pass silently',
      );
    });
  });
}
