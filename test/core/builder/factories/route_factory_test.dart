import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

void main() {
  group('RouteFactory', () {
    test('emits one GoRouter whose routes list is non-empty', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('GoRouter'));
      expect(source, contains('createAppRouter'));
      expect(source, contains('HomeViewRoute.path'));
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
      expect(
        source,
        contains('ProductDetailViewRoute.paramsFrom(_zfaRouteState(state))'),
      );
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

    test('the router parks cold-start deep links until the app is ready', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      // The top-level redirect is emitted surface: it buffers the OS's
      // initial location until `isReady()` flips, then replays it FIFO.
      expect(source, contains('refreshListenable: refreshListenable,'));
      expect(source, contains('if (ready == null || ready()) {'));
      expect(source, contains('return deepLinks.take();'));
      expect(source, contains('return deepLinks.park(state.uri.toString());'));
      expect(source, contains('final class ZfaDeepLinkBuffer'));
      expect(source, isNot(contains('redirect: (context, state) => null,')));
    });

    test(
      'a guarded route with no parameters redirects and needs the adapter',
      () {
        final source = _emit(const [
          RouteSpec(
            className: 'AdminView',
            path: '/admin',
            guards: ['AuthGuard'],
          ),
        ]);
        // Guards alone are reason enough to emit both the redirect and the
        // `GoRouterState` adapter — neither is parameter-driven.
        expect(source, contains('redirect: (_, state) async {'));
        expect(
          source,
          contains('final _guard = AdminViewGuard(composition.authGuard);'),
        );
        expect(
          source,
          contains('if (!await _guard.canActivate(_state, context)) {'),
        );
        expect(source, contains('return _guard.onRejected(_state, context);'));
        expect(source, contains('ZfaRouteState'));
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
        expect(source, contains('redirect: (_, state) async {'));
        expect(
          source,
          contains('ProductDetailViewArgs.fromState(state: _state);'),
        );
        expect(source, contains('ZfaRouteState'));
        expect(source, isNot(contains('canActivate')));
      },
    );

    test('a route with neither guards nor parameters redirects nowhere', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      // No async redirect and no adapter: a bare path cannot reject a link, and
      // an unused adapter class is dead weight in every generated router.
      expect(source, isNot(contains('redirect: (_, state) async')));
      expect(source, isNot(contains('ZfaRouteState _zfaRouteState(')));
    });

    test('a tab shell mounts its tabs as stateful shell branches', () {
      final source = _emit(const [
        RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          tabs: [
            RouteSpec(className: 'ProfileView', path: '/settings/profile'),
          ],
        ),
      ]);
      expect(source, contains('StatefulShellRoute.indexedStack'));
      expect(source, contains('StatefulShellBranch'));
      expect(source, contains('SettingsViewTabShell'));
      expect(source, contains('ProfileViewRoute.name'));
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
      expect(source, contains('GoRouter createAppRouter('));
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
          'ProductDetailView productDetailView(ProductDetailViewRouteParams params);',
        ),
      );
    });

    test('the state adapter carries no extra field', () {
      final source = _emit(const [spec]);
      expect(source, contains('ZfaRouteState _zfaRouteState('));
      expect(source, isNot(contains('extra:')));
    });

    test('the adapter implements ZfaNavigationPort and translates GoError', () {
      final source = _emit(const [spec]);
      expect(
        source,
        contains(
          'class GoRouterNavigationAdapter implements ZfaNavigationPort',
        ),
      );
      expect(source, contains('on GoError catch (error)'));
      expect(source, contains('NotFoundFailure(message: error.message)'));
      expect(source, contains('on ZfaContextAbortedException catch (aborted)'));
      expect(source, contains('AppFailure.from(error, stackTrace)'));
      expect(source, contains('StreamController<ZfaRouteState>.broadcast()'));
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
