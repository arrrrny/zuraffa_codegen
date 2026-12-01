import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Deep-link route-args schema + NotFoundRoute + nested tab shells
/// (ZCG-006 / issue #68).
///
/// The contract under test:
///
///  * every `RouteSpec` binds a `@ZorphyValue` route-args schema whose
///    `fromWire` decodes the deep-link arguments;
///  * a route whose args fail to decode (`BoundaryViolationFailure`) redirects
///    to `NotFoundRoute` — a bad deep-link never reaches the view;
///  * a route that declares nested tabs emits a stateful tab shell that keeps
///    each tab's state alive across switches.
void main() {
  const detail = RouteSpec(
    className: 'ProductDetailView',
    path: '/products/:id',
    pathParameters: {'id': 'String'},
    queryParameters: {'tab': 'int'},
    argsSchema: 'ProductDetailViewArgs',
  );

  group('RoutePlugin — @ZorphyValue route-args schema', () {
    test('emits a @ZorphyValue args schema carrying the typed parameters', () {
      final source = RoutePlugin().emitRouteArgs(detail);

      expect(source, contains('@ZorphyValue'));
      expect(source, contains('class ProductDetailViewArgs'));
      expect(source, contains('final String id;'));
      expect(source, contains('final int tab;'));
    });

    test('the args schema decodes a deep-link map via fromWire', () {
      final source = RoutePlugin().emitRouteArgs(detail);

      expect(source, contains('factory ProductDetailViewArgs.fromState('));
      expect(source, contains('ProductDetailViewArgs.fromWire('));
      expect(source, contains("state.pathParameters['id']"));
      expect(source, contains("state.queryParameters['tab']"));
    });

    test('the args schema parses as valid Dart', () {
      expect(
        parseString(content: RoutePlugin().emitRouteArgs(detail)).errors,
        isEmpty,
      );
    });

    test('the default args schema is named from the view', () {
      const noSchema = RouteSpec(className: 'HomeView', path: '/');
      expect(noSchema.argsSchemaClass, 'HomeViewArgs');
    });
  });

  group('RoutePlugin — NotFoundRoute on bad args', () {
    test(
      'the router redirects to NotFoundRoute when args violate the boundary',
      () {
        final source = RoutePlugin().emitRouter(
          const RouterSpec(
            functionName: 'createAppRouter',
            routes: [detail],
            notFoundRoute: 'NotFoundRoute',
          ),
        );

        expect(source, contains('NotFoundRoute'));
        expect(source, contains('BoundaryViolationFailure'));
        expect(source, contains('catch'));
      },
    );

    test('the router parses as valid Dart', () {
      final source = RoutePlugin().emitRouter(
        const RouterSpec(
          functionName: 'createAppRouter',
          routes: [detail],
          notFoundRoute: 'NotFoundRoute',
        ),
      );
      expect(parseString(content: source).errors, isEmpty);
    });

    test('the not-found redirect is deterministic', () {
      const spec = RouterSpec(
        functionName: 'createAppRouter',
        routes: [detail],
        notFoundRoute: 'NotFoundRoute',
      );
      expect(
        RoutePlugin().emitRouter(spec),
        equals(RoutePlugin().emitRouter(spec)),
      );
    });
  });

  group('RoutePlugin — nested tab shells', () {
    const shell = RouteSpec(
      className: 'SettingsView',
      path: '/settings',
      tabs: [
        RouteSpec(className: 'ProfileTab', path: 'profile'),
        RouteSpec(className: 'SecurityTab', path: 'security'),
      ],
    );

    test('a route with tabs reports itself as a shell', () {
      expect(shell.isTabShell, isTrue);
      expect(detail.isTabShell, isFalse);
    });

    test('emits a stateful tab shell that keeps every tab alive', () {
      final source = RoutePlugin().emitTabShell(shell);

      expect(source, contains('class SettingsViewTabShell'));
      expect(source, contains('ProfileTab'));
      expect(source, contains('SecurityTab'));
      // Each tab is held in an indexed stack so its state survives a switch.
      expect(source, contains('IndexedStack'));
    });

    test('the tab shell parses as valid Dart', () {
      expect(
        parseString(content: RoutePlugin().emitTabShell(shell)).errors,
        isEmpty,
      );
    });

    test('the router registers a shell route with its nested tab routes', () {
      final source = RouteFactory()
          .routerLibrary(
            functionName: 'createAppRouter',
            routeSpecs: const [shell],
          )
          .toString();

      expect(source, contains('SettingsViewTabShell'));
      expect(source, contains('ProfileTab'));
      expect(source, contains('SecurityTab'));
    });
  });
}
