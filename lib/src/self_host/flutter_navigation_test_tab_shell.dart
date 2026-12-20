/// The tab-shell tests of the emitted navigation suite (issue #769), split
/// out of `flutter_navigation_test_routing.dart`.
library;

/// The tab-shell tests that open the routing suite.
const String navigationTestTabShellBody = '''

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

  testWidgets('a tab guard that leaves the shell keeps the tab index', (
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
              builder: (state) => const Text('profile'),
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              redirect: (state, context) async => '/login',
              builder: (state) => const Text('billing'),
            ),
          ],
        ),
        ZfaDestination(
          name: 'login',
          path: '/login',
          builder: (state) => const Text('login'),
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
    expect(delegate.currentTab, 0);
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    expect(delegate.currentState.location, '/login');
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

  testWidgets('an inactive branch reads only its own parameters', (
    tester,
  ) async {
    final seen = <String, ZfaRouteState>{};
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/org/42/users/7',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'org',
          path: '/org/:id',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/org/:id/users/:userId',
              builder: (state) {
                seen['profile'] = state;
                return const Text('profile');
              },
            ),
            ZfaTabDestination(
              name: 'settings',
              path: '/org/:id/settings',
              builder: (state) {
                seen['settings'] = state;
                return const Text('settings');
              },
            ),
            ZfaTabDestination(
              name: 'audit',
              path: '/org/:id/audit/:section',
              builder: (state) {
                seen['audit'] = state;
                return const Text('audit');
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
    expect(
      seen['profile']?.pathParameters,
      <String, String>{'id': '42', 'userId': '7'},
    );
    // The inactive branch is expanded from its own pattern: the
    // unrelated `userId` never reaches its builder.
    expect(seen['settings']?.location, '/org/42/settings');
    expect(seen['settings']?.pathParameters, <String, String>{'id': '42'});
    // A missing parameter keeps the shell location, still with only
    // the branch's own known values.
    expect(seen['audit']?.location, '/org/42/users/7');
    expect(seen['audit']?.pathParameters, <String, String>{'id': '42'});
  });

''';
