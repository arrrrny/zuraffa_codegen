import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_router_support.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The match types the emitted router delegate returns (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], navigationRouterSupportSpecs()),
  );

  group('navigationRouterSupportSpecs', () {
    test('emits the navigation mode enum and the match types', () {
      final source = emit();
      expect(source, contains('enum _NavigationMode'));
      expect(source, contains('final class _NamedMatch'));
      expect(source, contains('final class _ResolvedMatch'));
      expect(source, contains('final class _StackEntry'));
    });

    test('the resolved match carries the tab index the match selected', () {
      final source = emit();
      expect(
        source,
        contains('The tab the match resolved to, or `null` for a shell/plain'),
      );
      expect(source, contains('final int? tabIndex;'));
    });

    test('the stack entry keeps an identity its position cannot change', () {
      final source = emit();
      expect(
        source,
        contains('so removing a middle route does not renumber the entries'),
      );
      expect(source, contains('final int id;'));
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
