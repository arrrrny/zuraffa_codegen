import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_router.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The `ZfaRouterDelegate` emitted into zuraffa_flutter (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      // The router defers an in-build-phase page removal (issue #2541,
      // defect B); the emitted part sees the parent's scheduler import.
      Directive.import(
        'package:flutter/scheduler.dart',
        show: ['SchedulerBinding', 'SchedulerPhase'],
      ),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationRouterBody()),
  );

  group('flutterNavigationRouterBody', () {
    test('emits the delegate, its mode enum and the match types', () {
      final source = emit();
      expect(source, contains('final class ZfaRouterDelegate'));
      expect(source, contains('enum _NavigationMode'));
      expect(source, contains('final class _NamedMatch'));
      expect(source, contains('final class _ResolvedMatch'));
    });

    test('the delegate is a RouterDelegate over the navigation port', () {
      final source = emit();
      expect(source, contains('extends RouterDelegate<ZfaRouteState>'));
      expect(source, contains('implements ZfaNavigationPort'));
      for (final member in [
        'goNamed',
        'pushNamed',
        'replaceNamed',
        'setNewRoutePath',
      ]) {
        expect(source, contains(member), reason: member);
      }
    });

    test('the page key is unique per stack entry', () {
      final source = emit();
      expect(
        source,
        contains('for (var index = 0; index < _stack.length; index++)'),
      );
      expect(source, contains('ValueKey<String>(_pageKey(_stack[index]))'));
      expect(
        source,
        contains(
          "return '\${entry.id}:\${_shellOf(entry.state)?.path ?? entry.state.location}';",
        ),
      );
      expect(source, contains('final class _StackEntry'));
      expect(source, contains('final List<_StackEntry> _stack'));
      expect(
        source,
        contains('_stack.add(_StackEntry(_nextStackId++, initial.state));'),
      );
      expect(source, isNot(contains('_pageKey(index,')));
    });

    test('onDidRemovePage removes only the page it was handed', () {
      final source = emit();
      expect(source, contains('final key = page.key;'));
      expect(source, contains('if (key is! ValueKey<String>) {'));
      expect(
        source,
        contains('if (ValueKey<String>(_pageKey(_stack[index])) != key) {'),
      );
      expect(source, contains('_stack.removeAt(index);'));
      expect(
        source,
        contains('_navigationGeneration++;\n          _stack.removeAt(index);'),
        reason: 'the page removal must supersede an in-flight redirect',
      );
    });

    test(
      'onDidRemovePage defers _notify out of the build phase (issue #2541)',
      () {
        final source = emit();
        final start = source.indexOf('onDidRemovePage: (page) {');
        expect(start, isNonNegative, reason: 'the onDidRemovePage builder');
        final builder = source.substring(start, start + 1600);
        // A page removal during the build phase (persistentCallbacks) must
        // not notify listeners synchronously; the notify is deferred to a
        // post-frame callback. Outside the build phase it stays synchronous
        // (issue #2541, defect B).
        expect(
          builder,
          contains('SchedulerBinding.instance.schedulerPhase'),
          reason: 'the removal must detect the build phase',
        );
        expect(
          builder,
          contains('SchedulerPhase.persistentCallbacks'),
          reason: 'the build phase is persistentCallbacks',
        );
        expect(
          builder,
          contains('WidgetsBinding.instance.addPostFrameCallback'),
          reason: 'the notify is deferred via addPostFrameCallback in the build phase',
        );
        expect(
          builder,
          contains(RegExp(r'else\s*\{[^}]*?_notify\(\);')),
          reason: 'outside the build phase the notify stays synchronous',
        );
      },
    );

    test('the tab-shell members guard stale async completions', () {
      final source = emit();
      expect(
        source,
        contains(
          "final rawQuery = Uri.tryParse(currentState.location)?.query ?? '';",
        ),
      );
      expect(source, contains('final previous = _stack.last;'));
      expect(source, contains('final generation = ++_navigationGeneration;'));
      expect(source, contains('generation != _navigationGeneration ||'));
      expect(source, contains('serial != _selectionSerial ||'));
      expect(source, contains('!identical(_stack.last, previous)'));
      expect(source, contains('_states.addError(error, stackTrace);'));
      expect(
        source,
        contains('_currentTab = _tabIndexFor(redirectedState) ?? _currentTab;'),
        reason:
            'a tab guard that leaves the shell keeps the current tab (#1306)',
      );
      expect(
        source,
        contains(
          '_stack[_stack.length - 1] = '
          '_StackEntry(_stack.last.id, redirectedState);',
        ),
      );
      expect(
        source,
        contains(
          'ZfaRouteState _branchState(ZfaRouteState owner, ZfaTabDestination tab)',
        ),
      );
      expect(
        source,
        contains('_withMatch(owner.location, tab.path, values, from: owner)'),
      );
      expect(source, contains('final own = pattern.select('));
      expect(source, contains('final expanded = pattern.expand(own);'));
      expect(source, contains('Future<void> _selectTabGuarded('));
      expect(source, contains('final serial = ++_selectionSerial;'));
      expect(source, contains('int? _tabIndexFor(ZfaRouteState state)'));
    });

    test('an inactive branch carries only its own parameters', () {
      final source = emit();
      expect(source, contains('final pattern = _tabPatterns[tab]!;'));
      expect(
        source,
        contains('final own = pattern.select(owner.pathParameters);'),
      );
      expect(
        source,
        contains('_withMatch(owner.location, owner.path, own, from: owner)'),
      );
      // Another route's map is never handed to the branch builder.
      expect(
        source.contains(
          RegExp(r'^\s+owner\.pathParameters,$', multiLine: true),
        ),
        isFalse,
      );
    });

    test('the tab switch expands the tab path before resolving it', () {
      final source = emit();
      expect(
        source,
        contains(
          'final location = _tabPatterns[tab]!.expand('
          'currentState.pathParameters);',
        ),
      );
      expect(source, contains('final redirected = await _redirect('));
      expect(source, contains("_resolve('\$location\$query').state,"));
      expect(source, contains('context.withoutCancellation()'));
      expect(source, isNot(contains('        context,')));
      expect(
        source,
        contains(
          'A missing path parameter is never a literal `:name` segment in',
        ),
      );
      expect(
        source,
        contains('the location: keep the current valid location instead.'),
      );
    });

    test('the match carries no tab side effect', () {
      final source = emit();
      expect(source, isNot(contains('_currentTab = index;')));
      expect(source, contains('_currentTab = initial.tabIndex ?? 0;'));
      expect(
        source,
        contains('_currentTab = _tabIndexFor(state) ?? _currentTab;'),
      );
    });

    test('the route patterns are precomputed once', () {
      final source = emit();
      expect(
        source,
        contains('_destinationPatterns = <ZfaDestination, ZfaRoutePattern>{'),
      );
      expect(
        source,
        contains('_tabPatterns = <ZfaTabDestination, ZfaRoutePattern>{'),
      );
      expect(
        source,
        isNot(contains('ZfaRoutePattern(destination.path).match')),
      );
      expect(source, isNot(contains('ZfaRoutePattern(tab.path).match')));
      expect(
        source,
        isNot(contains('ZfaRoutePattern(destination.tabs[index].path)')),
      );
    });

    test('the delegate carries the redirect ceiling and generation', () {
      final source = emit();
      expect(source, contains('static const int _maxRedirectHops = 8;'));
      expect(source, contains('int _navigationGeneration = 0;'));
    });

    test('dispose releases the state stream and stays awaitable', () {
      final source = emit();
      expect(source, contains('Future<void> dispose() async {'));
      expect(source, contains('await _states.close();'));
      expect(source, contains('super.dispose();'));
    });

    test('dispose calls super.dispose() synchronously before awaiting', () {
      final source = emit();
      final body = source.substring(
        source.indexOf('Future<void> dispose() async {'),
      );
      final superAt = body.indexOf('super.dispose();');
      final closeAt = body.indexOf('await _states.close();');
      expect(
        superAt,
        isNonNegative,
        reason: 'dispose must call super.dispose()',
      );
      expect(
        closeAt,
        isNonNegative,
        reason: 'dispose must close the state stream',
      );
      expect(
        superAt,
        lessThan(closeAt),
        reason:
            'ChangeNotifier invariants must hold synchronously: call '
            'super.dispose() before awaiting _states.close()',
      );
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
