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
      expect(
        source,
        contains('ValueKey<String>(_pageKey(index, _stack[index]))'),
      );
      expect(
        source,
        contains(
          "return '\$index:\${_shellOf(state)?.path ?? state.location}';",
        ),
      );
    });

    test('onDidRemovePage removes only the page it was handed', () {
      final source = emit();
      expect(
        source,
        contains(
          'final top = ValueKey<String>(_pageKey(_stack.length - 1, _stack.last));',
        ),
      );
      expect(source, contains('if (page.key != top) {'));
      expect(
        source,
        isNot(
          contains(
            'onDidRemovePage: (page) {\n        if (_stack.length > 1) {',
          ),
        ),
      );
    });

    test('the tab-shell members run the guard against the raw query', () {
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
      expect(source, contains('!identical(_stack.last, previous)) {'));
      expect(source, contains('_states.addError(error, stackTrace);'));
      expect(
        source,
        contains('_currentTab = _tabIndexFor(redirectedState) ?? index;'),
      );
      expect(
        source,
        contains('ZfaRouteState _branchState(ZfaTabDestination tab)'),
      );
      expect(source, contains('Future<void> _selectTabGuarded('));
      expect(source, contains('int? _tabIndexFor(ZfaRouteState state)'));
      expect(
        source,
        isNot(
          contains('.copyWith(queryParameters: currentState.queryParameters)'),
        ),
      );
    });

    test('the delegate carries the redirect ceiling and generation', () {
      final source = emit();
      expect(source, contains('static const int _maxRedirectHops = 8;'));
      expect(source, contains('int _navigationGeneration = 0;'));
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
