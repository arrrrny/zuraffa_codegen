/// The routing half of the emitted navigation test suite (issue #769): the
/// tab shell and the stack transitions above it.
library;

/// The tab-shell and stack-routing tests, appended to the root suite.
const String navigationTestRoutingBody = '''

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

  test('push onto a mounted shell lands on the shell', () async {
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
    expect(delegate.currentState.location, '/products/1');

    final shell = await delegate.pushNamed('billing', context: context);
    expect(shell.isOk, isTrue, reason: '\${shell.errorOrNull}');
    expect(delegate.currentState.location, '/settings/billing');
  });

  testWidgets('pushing the same route twice keeps both pages', (tester) async {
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
    for (var index = 0; index < 2; index++) {
      final pushed = await delegate.pushNamed(
        'detail',
        pathParameters: <String, String>{'id': '7'},
        context: context,
      );
      expect(pushed.isOk, isTrue, reason: '\${pushed.errorOrNull}');
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('product 7'), findsNWidgets(2));
  });

  test('go onto a mounted shell rebuilds the stack above it', () async {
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
    expect(delegate.currentState.location, '/products/1');

    final go = await delegate.goNamed('billing', context: context);
    expect(go.isOk, isTrue, reason: '\${go.errorOrNull}');
    expect(delegate.currentState.location, '/settings/billing');
  });

  test('a missing path parameter answers a typed failure', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home(), detail()],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed(
      'detail',
      context: ZfaContext.root(),
    );
    expect(result.isOk, isFalse);
    expect(delegate.currentState.location, '/');
  });

  test('the port stream is broadcast and disposal is idempotent', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
    );
    expect(delegate.stateStream.isBroadcast, isTrue);
    await delegate.dispose();
    await delegate.dispose();
  });

  testWidgets('a tab switch expands the tab path with path parameters', (
    tester,
  ) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/org/42/profile',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'org',
          path: '/org/:id',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/org/:id/profile',
              builder: (state) => Text('profile \${state.pathParameters['id']}'),
            ),
            ZfaTabDestination(
              name: 'settings',
              path: '/org/:id/settings',
              builder: (state) =>
                  Text('settings \${state.pathParameters['id']}'),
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
    expect(delegate.currentState.pathParameters['id'], '42');
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    expect(delegate.currentState.location, '/org/42/settings');
    expect(delegate.currentState.pathParameters['id'], '42');
    expect(delegate.currentTab, 1);
    expect(find.text('settings 42'), findsOneWidget);
  });

  testWidgets('a tab switch with a missing parameter keeps the location', (
    tester,
  ) async {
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
              builder: (state) => const Text('profile'),
            ),
            ZfaTabDestination(
              name: 'settings',
              path: '/org/:id/settings',
              builder: (state) => const Text('settings'),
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
    expect(delegate.currentState.location, '/org');
    expect(delegate.currentTab, 0);
  });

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

  test('a redirect loop stops at the bound', () async {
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
    expect(result.isOk, isTrue, reason: '\${result.errorOrNull}');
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
