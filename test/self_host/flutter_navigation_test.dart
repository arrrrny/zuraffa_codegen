// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation.dart';

/// The zero-`go_router` Navigator 2.0 engine (issue #769).
///
/// The engine is emitted into `zuraffa_flutter`, so these assertions name the
/// emitted contract: a `RouterDelegate` over the kernel's `ZfaNavigationPort`,
/// a `RouteInformationParser`, a tab shell with one navigator key per tab, and
/// a `ZfaAppRouter` bundle. No `go_router`, no `zuraffa_ui`, no `get_it` /
/// `provider` may appear in the emission.
void main() {
  String emitEngine() =>
      CodeBuilderFactory.emit(flutterNavigationFiles().single.library);

  String emitTest() =>
      CodeBuilderFactory.emit(flutterNavigationFiles().single.test);

  group('flutterNavigationFiles', () {
    test('emits the engine and its root test suite', () {
      final files = flutterNavigationFiles();
      expect(files, hasLength(1));
      expect(files.single.path, 'lib/src/navigation/zfa_navigation.dart');
      expect(files.single.testPath, 'test/navigation/zfa_navigation_test.dart');
    });

    test('every emitted library parses', () {
      for (final source in [emitEngine(), emitTest()]) {
        final result = parseString(content: source, throwIfDiagnostics: false);
        expect(result.errors, isEmpty, reason: source);
      }
    });

    test('the root test suite declares void main', () {
      expect(emitTest(), contains('void main() {'));
    });

    test('emission is byte-deterministic', () {
      expect(emitEngine(), emitEngine());
      expect(emitTest(), emitTest());
    });

    test('golden: the engine is pinned byte-for-byte', () {
      expect(
        emitEngine(),
        File('test/self_host/fixtures/navigation/zfa_navigation.golden')
            .readAsStringSync(),
        reason:
            'the engine drifted from its golden — regenerate only for an '
            'intended contract change',
      );
    });

    test('golden: the root test suite is pinned byte-for-byte', () {
      expect(
        emitTest(),
        File('test/self_host/fixtures/navigation/zfa_navigation_test.golden')
            .readAsStringSync(),
      );
    });
  });

  group('navigation engine contract', () {
    test('the delegate is a Navigator 2.0 RouterDelegate and the port', () {
      final source = emitEngine();
      expect(
        source,
        contains(
          'final class ZfaRouterDelegate extends RouterDelegate<ZfaRouteState>',
        ),
      );
      expect(source, contains('ChangeNotifier'));
      expect(
        source,
        contains('PopNavigatorRouterDelegateMixin<ZfaRouteState>'),
      );
      expect(source, contains('implements ZfaNavigationPort'));
      expect(source, contains('Future<Result<void, AppFailure>> goNamed('));
      expect(source, contains('Future<Result<void, AppFailure>> pushNamed('));
      expect(
        source,
        contains('Future<Result<void, AppFailure>> replaceNamed('),
      );
      expect(source, contains('Future<Result<void, AppFailure>> pop('));
      expect(source, contains('StreamController<ZfaRouteState>.broadcast()'));
    });

    test('the parser round-trips the kernel route state', () {
      final source = emitEngine();
      expect(source, contains('final class ZfaRouteInformationParser'));
      expect(source, contains('RouteInformationParser<ZfaRouteState>'));
      expect(source, contains('restoreRouteInformation'));
    });

    test('the tab shell keeps one navigator key per tab', () {
      final source = emitEngine();
      expect(source, contains('final class ZfaTabShellNavigator'));
      expect(source, contains('IndexedStack('));
      expect(
        source,
        contains('Map<String, GlobalKey<NavigatorState>> navigatorKeys'),
      );
      expect(source, contains('tabNavigatorKey'));
    });

    test('the app router bundles the delegate, parser and port', () {
      final source = emitEngine();
      expect(source, contains('final class ZfaAppRouter'));
      expect(source, contains('final ZfaRouterDelegate routerDelegate;'));
      expect(
        source,
        contains('final ZfaRouteInformationParser routeInformationParser;'),
      );
      expect(source, contains('final ZfaNavigationPort navigationPort;'));
      expect(
        source,
        contains('final RouterConfig<ZfaRouteState> routerConfig;'),
      );
    });

    test('nothing pulls go_router, zuraffa_ui, get_it or provider in', () {
      for (final source in [emitEngine(), emitTest()]) {
        expect(source, isNot(contains('go_router')));
        expect(source, isNot(contains('GoRouter')));
        expect(source, isNot(contains('StatefulNavigationShell')));
        expect(source, isNot(contains('StatefulShellRoute')));
        expect(source, isNot(contains('zuraffa_ui')));
        expect(source, isNot(contains('package:get_it')));
        expect(source, isNot(contains('package:provider')));
      }
    });
  });
}
