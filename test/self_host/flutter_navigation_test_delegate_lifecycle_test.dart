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

    // Issue 1766 mutation survivor: builtin.function.arg3_0 rewrites the
    // page-removal probe into a token-equivalent whitespace rearrangement
    // (`SizedBox.shrink()` spread across lines) that no marker assertion
    // pinned. Pin the exact emitted block so the rewrite cannot pass silently.
    test('pins the navigator page-removal probe', () {
      expect(
        navigationTestDelegateLifecycleBody,
        contains(
          '      navigator.onDidRemovePage!(\n'
          '        ZfaPage<Object?>(\n'
          '          key: navigator.pages.last.key,\n'
          '          child: const SizedBox.shrink(),\n'
          '        ),\n'
          '      );',
        ),
      );
      expect(
        navigationTestDelegateLifecycleBody,
        isNot(contains('child: const SizedBox.shrink(\n')),
        reason: 'the arg3 mutant rearranges the shrink call tokens',
      );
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
