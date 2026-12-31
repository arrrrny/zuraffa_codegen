import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_port.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation.dart';

import '../support/untyped_catch.dart';

/// The `ZfaNavigationPort` half of the emitted router delegate (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary(
      [
        Directive.import('dart:async'),
        Directive.import('package:flutter/widgets.dart'),
        Directive.import('package:zuraffa/zuraffa.dart'),
      ],
      [
        Class(
          (b) => b
            ..name = 'ZfaRouterDelegate'
            ..implements.add(refer('ZfaNavigationPort'))
            ..methods.addAll(navigationPortMethods()),
        ),
      ],
    ),
  );

  /// The full facade (single library) — the shipped artifact. After issue
  /// #2108 the private `_replayDeepLinks` lives on the
  /// `_ZfaRouterDelegateActions` extension, so the port-surface and replay
  /// assertions read the facade that actually ships it (the split placement
  /// itself is pinned by flutter_navigation_test.dart).
  String emitFacade() =>
      CodeBuilderFactory.emit(flutterNavigationSingleLibrary());

  group('navigationPortMethods', () {
    test('emits the kernel port surface', () {
      expect(navigationPortMethods().length, greaterThanOrEqualTo(5));
      // Facade emitter: after #2108 `_replayDeepLinks` lives on the actions
      // extension, so the port surface is read from the shipped facade.
      final source = emitFacade();
      for (final member in [
        'setNewRoutePath',
        '_replayDeepLinks',
        'goNamed',
        'pushNamed',
        'replaceNamed',
        'pop',
      ]) {
        expect(source, contains(member), reason: member);
      }
      expect(
        source,
        contains(
          'Future<void> setNewRoutePath(ZfaRouteState configuration) async',
        ),
      );
    });

    test('navigation into a mounted shell brings it to the front', () {
      final source = emit();
      expect(source, isNot(contains('if (mode == _NavigationMode.go) {')));
      expect(
        source,
        contains('_stack.removeRange(existing + 1, _stack.length);'),
      );
      expect(
        source,
        contains(
          '_stack[existing] = _StackEntry('
          '_stack[existing].id, redirectedState);',
        ),
      );
    });

    test('a missing path parameter answers a typed failure', () {
      final source = emit();
      expect(source, contains('if (location == null) {'));
      expect(
        source,
        contains(
          "NotFoundFailure(message: 'missing path parameter for route: \$name')",
        ),
      );
    });

    test('a nullable named parameter carries no redundant null default', () {
      final source = emit();
      expect(source, isNot(contains('String? tabId = null')));
      expect(source, isNot(contains('String? profileId = null')));
      expect(source, contains('String? tabId'));
      expect(source, contains('String? profileId'));
    });

    test('goNamedScoped guards non-default windowId/tabId/profileId', () {
      final source = emit();
      final guard = source.indexOf(
        "if (windowId != 'main' || tabId != null || profileId != null) {",
      );
      expect(
        guard,
        isNonNegative,
        reason: 'the single-window guard must be emitted before any navigation',
      );
      final denied = source.indexOf('AppFailure.policyDenied', guard);
      expect(denied, greaterThan(guard));
      expect(
        source,
        contains('windowId=\$windowId, tabId=\$tabId, profileId=\$profileId'),
        reason: 'the denial must name the scope the caller passed',
      );
      final delegate = source.indexOf('return goNamed(', guard);
      expect(delegate, greaterThan(denied));
      expect(
        source.substring(guard, delegate),
        isNot(contains('_navigate')),
        reason: 'the denied path must not navigate',
      );
      expect(source.substring(guard, delegate), isNot(contains('_stack')));
    });

    test(
      'goNamedScoped keeps its single-window signature and default delegation',
      () {
        final source = emit();
        expect(source, contains("String windowId = 'main'"));
        expect(source, contains('String? tabId'));
        expect(source, contains('String? profileId'));
        expect(source, contains('required ZfaContext context'));
        final delegate = source.indexOf('return goNamed(');
        expect(delegate, isNonNegative);
        final body = source.substring(delegate);
        expect(body, contains('pathParameters: pathParameters,'));
        expect(body, contains('queryParameters: queryParameters,'));
        expect(body, contains('context: context,'));
      },
    );

    test('selecting a tab defers to the guarded switch', () {
      final source = emit();
      expect(
        source,
        contains('unawaited(_selectTabGuarded(destination, clamped, serial));'),
      );
    });

    test('the tab index is re-derived from the redirected state', () {
      final source = emit();
      expect(
        source,
        contains(
          '_currentTab = _tabIndexFor(redirectedState) ?? match.tabIndex ?? 0;',
        ),
      );
    });

    test('setNewRoutePath redirects with a cancellation-free context', () {
      final source = emit();
      expect(source, contains('withoutCancellation'));
      expect(
        source,
        isNot(contains('_redirect(configuration, context);')),
        reason: 'the boot-time context must not be reused after it can abort (#2108)',
      );
    });

    test('re-checks disposal and generation after every awaited redirect', () {
      final source = emit();
      expect(
        source,
        contains(
          'final redirected = await _redirect(configuration, callContext);',
        ),
      );
      expect(
        source,
        contains('if (_disposed || generation != _navigationGeneration) {'),
      );
      expect(source, contains('redirected.fold('));
      expect(source, contains('state.copyWith('));
      expect(source, contains('ingress: configuration.ingress,'));
      expect(source, contains('final state = _stateFor('));
      expect(
        source,
        contains('final redirected = await _redirect(state, context);'),
      );
      expect(
        source,
        contains(
          'final redirected = await '
          '_redirect(_resolve(location).state, context);',
        ),
      );
      final guarded = RegExp(r'if \(_disposed\) \{\n\s+return')
          .allMatches(source)
          .length;
      expect(guarded, greaterThanOrEqualTo(3));
    });

    test('redirects are followed hop by hop with a bounded loop', () {
      final source = emit();
      expect(
        source,
        contains('Future<Result<ZfaRouteState, AppFailure>> _redirect('),
      );
      expect(source, contains('ZfaContext callContext,'));
      expect(source, contains('callContext.throwIfCancelled();'));
      expect(
        source,
        contains('final next = await redirect(match.state, callContext);'),
      );
      expect(source, contains('if (!visited.add(next)) {'));
      expect(source, contains('redirect cycle detected at'));
      expect(
        source,
        contains('if (hops >= ZfaRouterDelegate._maxRedirectHops) {'),
      );
      expect(source, contains('redirect hop limit of'));
      expect(
        source,
        contains(
          r"'redirect hop limit of ${ZfaRouterDelegate._maxRedirectHops} exceeded'",
        ),
        reason: 'the ceiling must interpolate, not print the literal name',
      );
      expect(source, contains('current = _resolve(next).state;'));
    });

    test('a notFound fallback continues the loop so its guard runs', () {
      final source = emit();
      expect(
        source,
        matches(RegExp(r'current = _resolve\(fallback\)\.state;\s+continue;')),
        reason: 'the fallback must be resolved through the loop (#1306)',
      );
      expect(
        source,
        isNot(contains('ok(_resolve(fallback).state)')),
        reason: 'the fallback is never committed outside the loop (#1306)',
      );
    });

    test('the hop ceiling is checked only for another redirect target', () {
      final source = emit();
      final start = source.indexOf(
        'Future<Result<ZfaRouteState, AppFailure>> _redirect(',
      );
      expect(start, isNonNegative);
      final terminal = source.indexOf('if (next == null) {', start);
      final ceiling = source.indexOf(
        'if (hops >= ZfaRouterDelegate._maxRedirectHops) {',
        start,
      );
      expect(terminal, isNonNegative);
      expect(ceiling, isNonNegative);
      expect(
        ceiling,
        greaterThan(terminal),
        reason: 'a terminal guard at the boundary still runs (#1306)',
      );
    });

    test('a parked configuration supersedes a pending navigation', () {
      final source = emit();
      final start = source.indexOf(
        'Future<void> setNewRoutePath(ZfaRouteState configuration) async',
      );
      expect(start, isNonNegative);
      final generation = source.indexOf(
        'final generation = ++_navigationGeneration;',
        start,
      );
      final ready = source.indexOf('final ready = isReady;', start);
      final parked = source.indexOf(
        '_commit(_resolve(_deepLinks.park(configuration)).state);',
        start,
      );
      expect(generation, isNonNegative);
      expect(ready, isNonNegative);
      expect(parked, isNonNegative);
      expect(
        generation,
        lessThan(ready),
        reason: 'parking must invalidate an earlier pending guard (#1306)',
      );
      expect(ready, lessThan(parked));
    });

    test('an unchanged commit is a no-op', () {
      final source = emit();
      expect(source, contains('if (state == _stack.last.state) {'));
      expect(source, contains('_stack[_stack.length - 1] = _StackEntry('));
    });

    test('replays every parked link and parks a deep link until ready', () {
      // Facade emitter: `_replayDeepLinks` moved to the actions extension (#2108).
      final source = emitFacade();
      expect(source, contains('while (!_disposed) {'));
      expect(source, contains('await setNewRoutePath(next);'));
      expect(
        source,
        contains('_commit(_resolve(_deepLinks.park(parked)).state);'),
      );
    });

    test('a deep link keeps its ingress and source URI', () {
      final source = emit();
      expect(source, contains('ingress: ZfaRouteIngress.deepLink,'));
      expect(source, contains('sourceUri: location,'));
      expect(
        source,
        contains('no destination matches the deep link: \$location'),
      );
    });

    test('pop bumps the generation before each stack mutation', () {
      final source = emit();
      expect(
        source,
        matches(
          RegExp(
            r'if \(tab != null && tab\.canPop\(\)\) \{\s+'
            r'_navigationGeneration\+\+;\s+tab\.pop\(\);',
          ),
        ),
      );
      expect(
        source,
        matches(
          RegExp(
            r'if \(_stack\.length > 1\) \{\s+'
            r'_navigationGeneration\+\+;\s+_stack\.removeLast\(\);',
          ),
        ),
      );
    });

    test('parses clean in a delegate-shaped class', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });

    test('emits no untyped catch clause', () {
      expectNoUntypedCatch(emit());
    });
  });
}
