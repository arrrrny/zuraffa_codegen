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
        contains(
          'ProductDetailViewRoute.paramsFrom(_zuraffaRouteState(state))',
        ),
      );
      expect(source, isNot(contains("path: '/products/:id'")));
    });

    test('a parameterless route builds a const view', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('const HomeView()'));
    });

    test('the router keeps its always-allow redirect line', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      // The top-level `redirect` is emitted surface: it is the one place a
      // project adds a global redirect without rewriting every route.
      expect(source, contains('redirect: (context, state) => null,'));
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
        expect(source, contains('redirect: (context, state) async {'));
        expect(source, contains('final _g0 = AuthGuard();'));
        expect(
          source,
          contains('if (!await _g0.canActivate(_zuraffaRouteState(state))) {'),
        );
        expect(
          source,
          contains('return _g0.onRejected(_zuraffaRouteState(state));'),
        );
        expect(source, contains('ZuraffaRouteState'));
      },
    );

    test('an unguarded parameterised route redirects with the typed args check', () {
      final source = _emit(const [
        RouteSpec(
          className: 'ProductDetailView',
          path: '/products/:id',
          pathParameters: {'id': 'String'},
        ),
      ]);
      expect(source, contains('redirect: (context, state) async {'));
      expect(
        source,
        contains(
          'ProductDetailViewArgs.fromState(state: _zuraffaRouteState(state));',
        ),
      );
      expect(source, contains('ZuraffaRouteState'));
      expect(source, isNot(contains('canActivate')));
    });

    test('a route with neither guards nor parameters redirects nowhere', () {
      final source = _emit(const [RouteSpec(className: 'HomeView', path: '/')]);
      // No async redirect and no adapter: a bare path cannot reject a link, and
      // an unused adapter class is dead weight in every generated router.
      expect(source, isNot(contains('redirect: (context, state) async')));
      expect(source, isNot(contains('ZuraffaRouteState')));
    });

    test('a tab shell nests its tabs as GoRoutes', () {
      final source = _emit(const [
        RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          tabs: [
            RouteSpec(className: 'ProfileView', path: '/settings/profile'),
          ],
        ),
      ]);
      expect(source, contains('SettingsViewTabShell'));
      expect(source, contains('ProfileViewRoute.path'));
      expect(source, contains('routes: ['));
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
