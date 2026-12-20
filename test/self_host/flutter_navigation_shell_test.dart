import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_shell.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The tab shell, provider and app router emitted into zuraffa_flutter
/// (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationShellBody()),
  );

  group('flutterNavigationShellBody', () {
    test('emits the tab shell, the provider and the app router', () {
      final source = emit();
      expect(source, contains('final class ZfaTabShellNavigator'));
      expect(source, contains('final class ZfaRouteInformationProvider'));
      expect(source, contains('final class ZfaAppRouter'));
    });

    test(
      'the shell keeps one navigator key per tab behind an IndexedStack',
      () {
        final source = emit();
        expect(source, contains('IndexedStack('));
        expect(
          source,
          contains('Map<String, GlobalKey<NavigatorState>> navigatorKeys'),
        );
      },
    );

    test('each tab branch builds from its own resolved state', () {
      final source = emit();
      expect(source, contains('this.branchStates = const <ZfaRouteState>[],'));
      expect(source, contains('branchStates[branch]'));
    });

    test(
      'the app router exposes the RouterConfig the delegate mounts through',
      () {
        final source = emit();
        expect(source, contains('RouterConfig<ZfaRouteState>'));
        expect(source, contains('final ZfaRouterDelegate routerDelegate;'));
        expect(
          source,
          contains('final ZfaRouteInformationParser routeInformationParser;'),
        );
        expect(source, contains('final ZfaNavigationPort navigationPort;'));
      },
    );

    test('the provider never throws on a malformed initial location', () {
      expect(emit(), contains('Uri.tryParse(initialLocation) ?? Uri()'));
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
