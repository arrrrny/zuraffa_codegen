import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_port.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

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

  group('navigationPortMethods', () {
    test('emits the kernel port surface', () {
      expect(navigationPortMethods().length, greaterThanOrEqualTo(5));
      final source = emit();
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

    test('go onto a mounted shell rebuilds the stack above it', () {
      final source = emit();
      expect(source, contains('if (mode == _NavigationMode.go) {'));
      expect(
        source,
        contains('_stack.removeRange(existing + 1, _stack.length);'),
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

    test('selecting a tab keeps the current path parameters', () {
      expect(emit(), contains('currentState.pathParameters,'));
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
