/// The routing half of the emitted navigation test suite (issue #769): the
/// tab shell and the stack transitions above it.
library;

import 'flutter_navigation_test_routing_support.dart';

part 'flutter_navigation_test_routing_stack.dart';

/// The tab-shell tests that open the routing suite.
const String _navigationTestRoutingTabShellBody =
    '''

  testWidgets('the tab shell keeps each tab alive across switches', (
    tester,
  ) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'settings',
          path: '/settings',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (state) => const _Counter(label: 'profile'),
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              builder: (state) => const _Counter(label: 'billing'),
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Router.withConfig(config: router.routerConfig),
      ),
    );
    expect(find.text('profile:0'), findsOneWidget);

    await tester.tap(find.text('increment'));
    await tester.pump();
    expect(find.text('profile:1'), findsOneWidget);

    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    expect(delegate.currentTab, 1);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 1);

    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(0);
    await tester.pump();
    expect(find.text('profile:1'), findsOneWidget);
  });

  testWidgets('a tab switch keeps the query string', (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile?tab=9',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'settings',
          path: '/settings',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (state) => const Text('profile'),
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              builder: (state) => const Text('billing'),
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Router.withConfig(config: router.routerConfig),
      ),
    );
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    expect(delegate.currentTab, 1);
    expect(delegate.currentState.location, '/settings/billing?tab=9');
    expect(delegate.currentState.queryParameters['tab'], '9');
  });

  testWidgets('a tab switch runs the tab guard', (tester) async {
    final guarded = <String>[];
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile?tab=9',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'settings',
          path: '/settings',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (state) => const Text('profile'),
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              redirect: (state, context) async {
                guarded.add(state.location);
                return '/settings/profile';
              },
              builder: (state) => const Text('billing'),
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Router.withConfig(config: router.routerConfig),
      ),
    );
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    expect(guarded, <String>['/settings/billing?tab=9']);
    expect(delegate.currentState.location, '/settings/profile');
    expect(delegate.currentTab, 0);
  });

  testWidgets('each tab branch receives its own resolved state', (
    tester,
  ) async {
    final seen = <String, ZfaRouteState>{};
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile?tab=9',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'settings',
          path: '/settings',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (state) {
                seen['profile'] = state;
                return const Text('profile');
              },
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              builder: (state) {
                seen['billing'] = state;
                return const Text('billing');
              },
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Router.withConfig(config: router.routerConfig),
      ),
    );
    expect(seen['profile']?.path, '/settings/profile');
    expect(seen['profile']?.queryParameters['tab'], '9');
    expect(seen['billing']?.path, '/settings/billing');
    expect(seen['billing']?.queryParameters['tab'], '9');
  });

'''
    '$_navigationTestRoutingStackBody';

/// The tab-shell and stack-routing tests, appended to the root suite.
const String navigationTestRoutingBody =
    '$_navigationTestRoutingTabShellBody$navigationTestRoutingSupportBody';
