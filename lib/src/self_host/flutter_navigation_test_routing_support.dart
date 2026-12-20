/// The stack-routing half of the emitted navigation test suite (issue #769).
library;

/// The stack-routing tests that follow the tab-shell half.
const String navigationTestRoutingSupportBody = '''

  test('a redirected match does not switch the tab', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile',
      destinations: <ZfaDestination>[
        home(),
        detail(),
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
              redirect: (state, context) async => '/products/9',
              builder: (state) => const Text('billing'),
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    expect(delegate.currentTab, 0);
    final opened = await delegate.openDeepLink(
      Uri.parse('/settings/billing'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isTrue, reason: '\${opened.errorOrNull}');
    expect(delegate.currentState.location, '/products/9');
    expect(delegate.currentTab, 0);
  });

  testWidgets('a removed middle page removes its own stack entry', (
    tester,
  ) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home(), detail()],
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
    final context = ZfaContext.root();
    for (var id = 1; id <= 2; id++) {
      final pushed = await delegate.pushNamed(
        'detail',
        pathParameters: <String, String>{'id': '\$id'},
        context: context,
      );
      expect(pushed.isOk, isTrue, reason: '\${pushed.errorOrNull}');
      await tester.pump();
    }
    expect(find.text('product 2'), findsOneWidget);
    final navigator = tester.widget<Navigator>(find.byType(Navigator).first);
    final keys = <LocalKey?>[for (final page in navigator.pages) page.key];
    expect(keys, hasLength(3));
    // The navigator reports the page it removed: the middle one
    // (\$home, /products/1, /products/2\$), never the tail.
    navigator.onDidRemovePage!(
      ZfaPage<Object?>(key: keys[1], child: const SizedBox.shrink()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('product 1'), findsNothing);
    expect(find.text('product 2'), findsOneWidget);
    final after = tester.widget<Navigator>(find.byType(Navigator).first);
    // The surviving entry keeps its identity: a positional key would
    // renumber it and recreate the route (state loss).
    expect(after.pages.last.key, keys.last);
    final pop = await delegate.pop(context);
    expect(pop.isOk, isTrue, reason: '\${pop.errorOrNull}');
    expect(delegate.currentState.location, '/');
  });

  testWidgets('a shell root branch expands its tab template', (tester) async {
    final seen = <String, ZfaRouteState>{};
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/org/42',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'org',
          path: '/org/:id',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/org/:id/profile',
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
    expect(seen['profile']?.location, '/org/42/profile');
    expect(seen['profile']?.pathParameters['id'], '42');
    expect(seen['settings']?.location, '/org/42/settings');
  });

  testWidgets('a branch with a missing parameter builds from the shell state', (
    tester,
  ) async {
    final seen = <String, ZfaRouteState>{};
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/org',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'org',
          path: '/org',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/org/:id/profile',
              builder: (state) {
                seen['profile'] = state;
                return const Text('profile');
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
    expect(seen['profile']?.location, '/org');
    expect(seen['profile']?.pathParameters, isEmpty);
  });

  test('a redirect target runs its own guard', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/a',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'a',
          path: '/a',
          redirect: (state, context) async => '/b',
          builder: (state) => const Text('a'),
        ),
        ZfaDestination(
          name: 'b',
          path: '/b',
          redirect: (state, context) async => '/c',
          builder: (state) => const Text('b'),
        ),
        ZfaDestination(
          name: 'c',
          path: '/c',
          builder: (state) => const Text('c'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('a', context: ZfaContext.root());
    expect(result.isOk, isTrue, reason: '\${result.errorOrNull}');
    expect(delegate.currentState.location, '/c');
  });

  test('a guarded notFoundPath runs its guard', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      notFoundPath: '/not-found',
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'notFound',
          path: '/not-found',
          redirect: (state, context) async => '/login',
          builder: (state) => const Text('not found'),
        ),
        ZfaDestination(
          name: 'login',
          path: '/login',
          builder: (state) => const Text('login'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    await delegate.setNewRoutePath(
      const ZfaRouteState(
        location: '/missing',
        path: '/missing',
        matchedLocation: '/missing',
      ),
    );
    expect(delegate.currentState.location, '/login');
  });

  test('a redirect loop answers a typed cycle failure', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/a',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'a',
          path: '/a',
          redirect: (state, context) async => '/b',
          builder: (state) => const Text('a'),
        ),
        ZfaDestination(
          name: 'b',
          path: '/b',
          redirect: (state, context) async => '/a',
          builder: (state) => const Text('b'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('a', context: ZfaContext.root());
    expect(result.isOk, isFalse);
    expect('\${result.errorOrNull}', contains('redirect cycle detected at /a'));
    expect(delegate.currentState.location, '/a');
  });

  testWidgets('a deep link branch keeps its ingress and source URI', (
    tester,
  ) async {
    final seen = <String, ZfaRouteState>{};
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
              builder: (state) {
                seen['profile'] = state;
                return const Text('profile');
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
    final opened = await delegate.openDeepLink(
      Uri.parse('/settings/profile'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isTrue, reason: '\${opened.errorOrNull}');
    await tester.pump();
    expect(seen['profile']?.ingress, ZfaRouteIngress.deepLink);
    expect(seen['profile']?.sourceUri, '/settings/profile');
  });

  testWidgets('a tab shell without branch states builds from its state', (
    tester,
  ) async {
    const state = ZfaRouteState(
      location: '/settings',
      path: '/settings',
      matchedLocation: '/settings',
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaTabShellNavigator(
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (branch) => Text('profile \${branch.location}'),
            ),
          ],
          currentIndex: 0,
          state: state,
          navigatorKeys: const <String, GlobalKey<NavigatorState>>{},
        ),
      ),
    );
    expect(find.text('profile /settings'), findsOneWidget);
  });

  test('a tab push onto a mounted shell brings the shell forward', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile',
      destinations: <ZfaDestination>[
        home(),
        detail(),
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
    final context = ZfaContext.root();
    final pushed = await delegate.pushNamed(
      'detail',
      pathParameters: <String, String>{'id': '1'},
      context: context,
    );
    expect(pushed.isOk, isTrue, reason: '\${pushed.errorOrNull}');
    final shell = await delegate.pushNamed('billing', context: context);
    expect(shell.isOk, isTrue, reason: '\${shell.errorOrNull}');
    expect(delegate.currentState.location, '/settings/billing');
    // The shell is a singleton: the routes above it are discarded, so
    // the shell is the root and a pop answers the root failure.
    final pop = await delegate.pop(context);
    expect(pop.isOk, isFalse);
    expect(delegate.currentState.location, '/settings/billing');
  });

  testWidgets('the last tab tap wins over a pending guard', (tester) async {
    final gates = <Completer<String?>>[];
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
              redirect: (state, context) {
                final gate = Completer<String?>();
                gates.add(gate);
                return gate.future;
              },
              builder: (state) => const Text('billing'),
            ),
            ZfaTabDestination(
              name: 'support',
              path: '/settings/support',
              redirect: (state, context) {
                final gate = Completer<String?>();
                gates.add(gate);
                return gate.future;
              },
              builder: (state) => const Text('support'),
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
    await tester.pump();
    final shell = tester.widget<ZfaTabShellNavigator>(
      find.byType(ZfaTabShellNavigator),
    );
    shell.select(1);
    shell.select(2);
    expect(gates, hasLength(2));
    // The earlier tap's guard completes first: it must be dropped.
    gates[0].complete(null);
    await tester.idle();
    expect(delegate.currentTab, 0);
    gates[1].complete(null);
    await tester.idle();
    expect(delegate.currentTab, 2);
  });
});
''';
