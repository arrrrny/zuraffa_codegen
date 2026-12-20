/// The stack-routing half of the routing suite: the tab-branch, stack and
/// deep-link transitions above the tab shell.
part of 'flutter_navigation_test_routing.dart';

const String _navigationTestRoutingStackBody =
    '''  testWidgets('an inactive branch reads only its own parameters', (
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
''';
