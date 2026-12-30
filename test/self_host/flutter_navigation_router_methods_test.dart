import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_router_methods.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

void main() {
  final navigatorKey = navType('GlobalKey', [navType('NavigatorState')]);
  final observers = navType('List', [navType('NavigatorObserver')]);

  /// Emits a delegate-shaped class carrying the router methods, so the
  /// emitted bodies can be asserted on.
  String emitDelegate() => CodeBuilderFactory.emit(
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
            ..methods.addAll([selectTabGuardedMethod(), branchStateMethod()]),
        ),
      ],
    ),
  );

  /// The names of a method's required parameters, in order.
  List<String> requiredNames(Method method) => [
    for (final p in method.requiredParameters) p.name,
  ];

  group('flutter_navigation_router_methods', () {
    test('routerDelegateConstructor builds the delegate constructor', () {
      final c = routerDelegateConstructor(navigatorKey, observers);
      expect(c, isA<Constructor>());
      final names = [for (final p in c.optionalParameters) p.name];
      expect(
        names,
        containsAll([
          'context',
          'destinations',
          'homePath',
          'initialLocation',
          'isReady',
          'refreshListenable',
          'notFoundPath',
          'navigatorKey',
          'observers',
        ]),
      );
      expect(c.initializers, isNotEmpty);
    });

    test('selectTabGuardedMethod builds the guarded tab switch', () {
      final m = selectTabGuardedMethod();
      expect(m, isA<Method>());
      expect(m.name, '_selectTabGuarded');
      expect(requiredNames(m), ['destination', 'index', 'serial']);
      expect(m.body, isNotNull);
    });

    test('selectTabGuarded redirects with a cancellation-free context', () {
      final source = emitDelegate();
      expect(
        RegExp(
          r"_redirect\(\s*_resolve\('\$location\$query'\)\.state,\s*"
          r'context\.withoutCancellation\(\),?\s*\)',
        ).hasMatch(source),
        isTrue,
        reason: 'the redirect must pass a cancellation-free context (#2108)',
      );
      expect(
        RegExp(
          r"_redirect\(\s*_resolve\('\$location\$query'\)\.state,\s*"
          r'context\s*\)',
        ).hasMatch(source),
        isFalse,
        reason: 'the boot-time context must not be reused after it can abort (#2108)',
      );
    });

    test(
      'selectTabGuarded collapses a tab guard redirect to a mounted shell',
      () {
        final source = emitDelegate();
        expect(
          RegExp(
            r'final shell = _shellOf\(redirectedState\);\s*'
            r'if \(shell != null\) \{\s*'
            r'final existing = _stack\.indexWhere\(\s*'
            r'\(entry\) => _shellOf\(entry\.state\) == shell,\s*\)\s*;\s*'
            r'if \(existing >= 0\) \{\s*'
            r'_stack\.removeRange\(existing \+ 1, _stack\.length\);\s*'
            r'_stack\[existing\] = _StackEntry\(_stack\[existing\]\.id, '
            r'redirectedState\);\s*'
            r'_notify\(\);\s*'
            r'return;',
          ).hasMatch(source),
          isTrue,
          reason: 'a tab guard must collapse to the mounted shell, not stack a duplicate (#2108)',
        );
        // the plain replace remains as the fallback when no shell is mounted
        expect(
          RegExp(
            r'_stack\[_stack\.length - 1\] = '
            r'_StackEntry\(_stack\.last\.id, redirectedState\);\s*',
          ).hasMatch(source),
          isTrue,
          reason: 'the plain replace must remain as the no-shell fallback',
        );
      },
    );

    test('branchStateMethod builds the per-branch state resolution', () {
      final m = branchStateMethod();
      expect(m, isA<Method>());
      expect(m.name, '_branchState');
      expect(requiredNames(m), ['owner', 'tab']);
      expect(m.body, isNotNull);
    });
  });
}
