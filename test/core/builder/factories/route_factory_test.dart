import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

void main() {
  group('RouteFactory', () {
    test('emits one ZfaAppRouter whose destination table is non-empty', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('ZfaAppRouter createAppRouter('));
      expect(source, contains('ZfaDestination('));
      expect(source, contains('HomeViewRoute.path'));
      expect(source, isNot(contains('GoRouter')));
      expect(source, isNot(contains('go_router')));
    });

    test('a parameterised route reads its path off the typed definition', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [
          RouteSpec(
            className: 'ProductDetailView',
            path: '/products/:id',
            pathParameters: {'id': 'String'},
          ),
        ],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('ProductDetailViewRoute.paramsFrom(state)'));
      expect(source, isNot(contains("path: '/products/:id'")));
    });

    test('a parameterless route builds the composed view', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('composition.homeView'));
    });

    test('the delegate receives the cold-start parking seams', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      // Parking itself lives in the emitted ZfaRouterDelegate: the factory
      // hands it the readiness probe, the replay trigger and the home path.
      expect(source, contains('isReady: isReady,'));
      expect(source, contains('refreshListenable: refreshListenable,'));
      expect(source, contains('homePath: homePath,'));
      expect(source, contains('navigationPort: delegate,'));
      expect(source, isNot(contains('ZfaDeepLinkBuffer')));
    });

    test('the not-found path is passed only when a redirect can use it', () {
      final plain = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      expect(plain, isNot(contains('notFoundPath:')));

      final guarded = _emit(const [
        RouteSpec(
          className: 'AdminView',
          path: '/admin',
          guards: ['AuthGuard'],
        ),
      ]);
      expect(guarded, contains('notFoundPath: NotFoundRoute.path,'));
    });

    test(
      'a guarded route with no parameters redirects and injects the guard',
      () {
        final source = _emit(const [
          RouteSpec(
            className: 'AdminView',
            path: '/admin',
            guards: ['AuthGuard'],
          ),
        ]);
        expect(source, contains('redirect: (state, context) async {'));
        expect(
          source,
          contains('final _guard = AdminViewGuard(composition.authGuard);'),
        );
        expect(
          source,
          contains('if (!await _guard.canActivate(state, context)) {'),
        );
        expect(source, contains('return _guard.onRejected(state, context);'));
        // Constructor injection: the guard is never built with no arguments.
        expect(source, isNot(contains('AuthGuard()')));
      },
    );

    test(
      'an unguarded parameterised route redirects with the typed args check',
      () {
        final source = _emit(const [
          RouteSpec(
            className: 'ProductDetailView',
            path: '/products/:id',
            pathParameters: {'id': 'String'},
          ),
        ]);
        expect(source, contains('redirect: (state, context) async {'));
        expect(
          source,
          contains('ProductDetailViewArgs.fromState(state: state);'),
        );
        expect(source, contains('BoundaryViolationFailure'));
        expect(source, isNot(contains('canActivate')));
      },
    );

    test('a route with neither guards nor parameters redirects nowhere', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      expect(source, isNot(contains('redirect: (state, context) async')));
      expect(source, isNot(contains('ZfaRouteState _zfaRouteState(')));
    });

    test('a tab shell mounts its tabs as ZfaTabDestination entries', () {
      final source = _emit(const [
        RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          tabs: [
            RouteSpec(className: 'ProfileView', path: '/settings/profile'),
          ],
        ),
      ]);
      expect(source, contains('ZfaTabDestination('));
      expect(source, contains('SettingsViewTabShell'));
      expect(source, contains('ProfileViewRoute.name'));
      expect(source, contains("path: '/settings/profile'"));
      expect(source, isNot(contains('StatefulShellRoute')));
      expect(source, isNot(contains('StatefulShellBranch')));
    });

    test('a relative tab path is mounted absolute', () {
      final source = _emit(const [
        RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          tabs: [RouteSpec(className: 'ProfileView', path: 'profile')],
        ),
      ]);
      expect(source, contains("path: '/settings/profile'"));
    });
  });

  group('RouteFactory — composition, observers and navigation port', () {
    const spec = RouteSpec(
      className: 'ProductDetailView',
      path: '/products/:id',
      pathParameters: {'id': 'String'},
      guards: ['AuthGuard'],
    );

    test('createAppRouter takes composition, observers and optional pins', () {
      final source = _emit(const [spec]);
      expect(source, contains('ZfaAppRouter createAppRouter('));
      expect(source, contains('required AppComposition composition'));
      expect(source, contains('required ZfaContext context'));
      expect(
        source,
        contains(
          'List<NavigatorObserver> observers = const <NavigatorObserver>[]',
        ),
      );
      expect(source, contains('String? initialLocation'));
      expect(source, contains('GlobalKey<NavigatorState>? navigatorKey'));
      expect(source, contains('observers: observers'));
      expect(source, contains('initialLocation: initialLocation'));
      expect(source, contains('navigatorKey: navigatorKey'));
    });

    test('the composition injects guards and view providers', () {
      final source = _emit(const [spec]);
      expect(source, contains('interface class AppComposition'));
      expect(source, contains('AuthGuard get authGuard;'));
      expect(
        source,
        contains(
          'ProductDetailView productDetailView('
          'ProductDetailViewRouteParams params);',
        ),
      );
    });

    test('the app router owns the delegate, parser and port', () {
      final source = _emit(const [spec]);
      expect(source, contains('final delegate = ZfaRouterDelegate('));
      expect(
        source,
        contains('routeInformationParser: const ZfaRouteInformationParser()'),
      );
      expect(source, contains('navigationPort: delegate'));
      expect(source, isNot(contains('GoRouterNavigationAdapter')));
      expect(source, isNot(contains('Object? extra')));
    });
  });
}

String _emit(List<RouteSpec> specs) => DartEmitter(useNullSafetySyntax: true)
    .visitLibrary(
      RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: specs,
      ),
    )
    .toString();
