/// The pattern/parser/buffer and delegate-core half of the emitted
/// navigation test suite (issue #769).
library;

/// The pattern, parser, buffer and delegate-core tests, prepended to the
/// routing half by the root suite.
const String navigationTestCoreBody = '''
group('ZfaRoutePattern', () {
  test('matches exact segments and captures parameters', () {
    final pattern = ZfaRoutePattern('/products/:id');
    expect(pattern.match('/products/42'), <String, String>{'id': '42'});
    expect(pattern.match('/products/42/reviews'), isNull);
    expect(pattern.match('/products'), isNull);
    expect(pattern.match('/other/42'), isNull);
  });

  test('expands a pattern from parameters', () {
    expect(
      ZfaRoutePattern('/products/:id').expand(<String, String>{'id': '42'}),
      '/products/42',
    );
    expect(ZfaRoutePattern('/').expand(const <String, String>{}), '/');
    expect(
      ZfaRoutePattern('/products/:id').expand(const <String, String>{}),
      isNull,
    );
  });

  test('selects only the parameters its pattern declares', () {
    expect(
      ZfaRoutePattern('/org/:id').select(<String, String>{
        'id': '42',
        'userId': '7',
      }),
      <String, String>{'id': '42'},
    );
    expect(
      ZfaRoutePattern('/org/:id').select(const <String, String>{}),
      isEmpty,
    );
  });

  test('folds a custom-scheme authority into the path', () {
    final pattern = ZfaRoutePattern('/product/:id');
    expect(pattern.match('zikzak://product/42'), <String, String>{'id': '42'});
    expect(pattern.match('/product/42'), <String, String>{'id': '42'});
    expect(pattern.match('zikzak://other/42'), isNull);
    expect(pattern.match('https://example.com/product/42'), <String, String>{
      'id': '42',
    });
  });

  test('a malformed location matches nothing instead of throwing', () {
    expect(ZfaRoutePattern('/products/:id').match('http://[::1'), isNull);
  });
});

group('ZfaRouteInformationParser', () {
  test('round-trips a location through the kernel state', () async {
    const parser = ZfaRouteInformationParser();
    final state = await parser.parseRouteInformation(
      RouteInformation(uri: Uri.parse('/products/42?tab=2')),
    );
    expect(state.location, '/products/42?tab=2');
    expect(state.matchedLocation, '/products/42');
    expect(state.queryParameters['tab'], '2');
    expect(
      parser.restoreRouteInformation(state).uri.toString(),
      '/products/42?tab=2',
    );
  });
});

group('ZfaDeepLinkBuffer', () {
  ZfaRouteState stateFor(String location) => ZfaRouteState(
    location: location,
    path: location,
    matchedLocation: location,
  );

  test('parks non-home states and replays them FIFO', () {
    final buffer = ZfaDeepLinkBuffer(homePath: '/');
    expect(buffer.park(stateFor('/a')), '/');
    expect(buffer.park(stateFor('/')), '/');
    expect(buffer.park(stateFor('/b')), '/');
    expect(
      buffer.pending.map((state) => state.location),
      <String>['/a', '/b'],
    );
    expect(buffer.hasPending, isTrue);
    expect(buffer.take()?.location, '/a');
    expect(buffer.take()?.location, '/b');
    expect(buffer.take(), isNull);
    expect(buffer.hasPending, isFalse);
  });
});

group('ZfaRouterDelegate', () {
  ZfaDestination home() => ZfaDestination(
    name: 'home',
    path: '/',
    builder: (state) => const Text('home'),
  );

  ZfaDestination detail() => ZfaDestination(
    name: 'detail',
    path: '/products/:id',
    builder: (state) => Text('product \${state.pathParameters['id']}'),
  );

  testWidgets('navigates by name and pops back', (tester) async {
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
    expect(find.text('home'), findsOneWidget);

    final context = ZfaContext.root();
    final go = await delegate.goNamed(
      'detail',
      pathParameters: <String, String>{'id': '7'},
      context: context,
    );
    expect(go.isOk, isTrue, reason: '\${go.errorOrNull}');
    await tester.pump();
    expect(find.text('product 7'), findsOneWidget);

    final push = await delegate.pushNamed(
      'detail',
      pathParameters: <String, String>{'id': '8'},
      context: context,
    );
    expect(push.isOk, isTrue, reason: '\${push.errorOrNull}');
    await tester.pump();
    expect(find.text('product 8'), findsOneWidget);

    final pop = await delegate.pop(context);
    expect(pop.isOk, isTrue, reason: '\${pop.errorOrNull}');
    await tester.pump();
    expect(find.text('product 7'), findsOneWidget);

    final rootPop = await delegate.pop(context);
    expect(rootPop.isOk, isFalse);
  });

  testWidgets('a single pop on a three-route stack removes one route', (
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

    final pop = await delegate.pop(context);
    expect(pop.isOk, isTrue, reason: '\${pop.errorOrNull}');
    await tester.pump();
    expect(find.text('product 1'), findsOneWidget);
    expect(find.text('product 2'), findsNothing);
  });

  testWidgets('a delegate pop racing the navigator removes one route', (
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
    final navigator = delegate.navigatorKey!.currentState!;
    final pop = await delegate.pop(context);
    expect(pop.isOk, isTrue, reason: '\${pop.errorOrNull}');
    // The navigator still holds the page the delegate just dropped: an
    // imperative pop before the rebuild must not remove a second route.
    navigator.pop();
    await tester.pump();
    expect(find.text('product 1'), findsOneWidget);
  });

  testWidgets('a deep link keeps its ingress and source URI', (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home(), detail()],
    );
    addTearDown(delegate.dispose);
    final opened = await delegate.openDeepLink(
      Uri.parse('zikzak://products/7'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isTrue, reason: '\${opened.errorOrNull}');
    expect(delegate.currentState.ingress, ZfaRouteIngress.deepLink);
    expect(delegate.currentState.sourceUri, 'zikzak://products/7');
    expect(delegate.currentState.pathParameters['id'], '7');
  });

  testWidgets('an unmatched deep link answers a typed failure', (
    tester,
  ) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
    );
    addTearDown(delegate.dispose);
    final opened = await delegate.openDeepLink(
      Uri.parse('/nowhere'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isFalse);
    expect(opened.errorOrNull, isA<NotFoundFailure>());
    expect(delegate.currentState.location, '/');
  });

  testWidgets('every deep link parked before readiness is replayed', (
    tester,
  ) async {
    var ready = false;
    final refresh = _Refresh();
    addTearDown(refresh.dispose);
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home(), detail()],
      isReady: () => ready,
      refreshListenable: refresh,
    );
    addTearDown(delegate.dispose);
    for (final id in <String>['1', '2']) {
      await delegate.setNewRoutePath(
        ZfaRouteState(
          location: '/products/\$id',
          path: '/products/\$id',
          matchedLocation: '/products/\$id',
        ),
      );
    }
    expect(delegate.currentState.location, '/');
    ready = true;
    refresh.trigger();
    await tester.pump();
    expect(delegate.currentState.location, '/products/2');
  });

  testWidgets('a deep link before readiness parks like a route path', (
    tester,
  ) async {
    var ready = false;
    final refresh = _Refresh();
    addTearDown(refresh.dispose);
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home(), detail()],
      isReady: () => ready,
      refreshListenable: refresh,
    );
    addTearDown(delegate.dispose);
    final opened = await delegate.openDeepLink(
      Uri.parse('/products/7'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isTrue, reason: '\${opened.errorOrNull}');
    expect(delegate.currentState.location, '/');
    ready = true;
    refresh.trigger();
    await tester.pump();
    expect(delegate.currentState.location, '/products/7');
    expect(delegate.currentState.ingress, ZfaRouteIngress.deepLink);
    expect(delegate.currentState.sourceUri, '/products/7');
  });

  test('a malformed initial location never throws', () {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
      initialLocation: 'http://[::1',
    );
    addTearDown(delegate.dispose);
    expect(delegate.currentState.location, 'http://[::1');
    expect(
      () => ZfaAppRouter(
        routerDelegate: delegate,
        routeInformationParser: const ZfaRouteInformationParser(),
        navigationPort: delegate,
      ),
      returnsNormally,
    );
  });

  test('a redirect that disposes the delegate stops a go', () async {
    late ZfaRouterDelegate delegate;
    delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'admin',
          path: '/admin',
          redirect: (state, context) async {
            await delegate.dispose();
            return null;
          },
          builder: (state) => const Text('admin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('admin', context: ZfaContext.root());
    expect(result.isOk, isFalse);
    expect(delegate.currentState.location, '/');
  });

  test('a redirect that disposes the delegate stops a route path', () async {
    late ZfaRouterDelegate delegate;
    delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'admin',
          path: '/admin',
          redirect: (state, context) async {
            await delegate.dispose();
            return null;
          },
          builder: (state) => const Text('admin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    await delegate.setNewRoutePath(
      const ZfaRouteState(
        location: '/admin',
        path: '/admin',
        matchedLocation: '/admin',
      ),
    );
    expect(delegate.currentState.location, '/');
  });

  test('a redirect that disposes the delegate stops a deep link', () async {
    late ZfaRouterDelegate delegate;
    delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'admin',
          path: '/admin',
          redirect: (state, context) async {
            await delegate.dispose();
            return null;
          },
          builder: (state) => const Text('admin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final opened = await delegate.openDeepLink(
      Uri.parse('/admin'),
      context: ZfaContext.root(),
    );
    expect(opened.isOk, isFalse);
    expect(delegate.currentState.location, '/');
  });

  testWidgets('an unknown name answers a typed failure', (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed(
      'missing',
      context: ZfaContext.root(),
    );
    expect(result.isOk, isFalse);
  });

  testWidgets('a redirect replaces the target location', (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'admin',
          path: '/admin',
          redirect: (state, context) async => '/',
          builder: (state) => const Text('admin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    await delegate.goNamed('admin', context: ZfaContext.root());
    expect(delegate.currentState.location, '/');
  });

  test('a redirect chain evaluates every destination guard', () async {
    final guarded = <String>[];
    ZfaDestination guardedDestination(String path, String? next) =>
        ZfaDestination(
          name: path.substring(1),
          path: path,
          redirect: (state, context) async {
            guarded.add(path);
            return next;
          },
          builder: (state) => Text(path),
        );
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        guardedDestination('/a', '/b'),
        guardedDestination('/b', '/c'),
        guardedDestination('/c', null),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('a', context: ZfaContext.root());
    expect(result.isOk, isTrue, reason: '\${result.errorOrNull}');
    expect(guarded, <String>['/a', '/b', '/c']);
    expect(delegate.currentState.location, '/c');
  });

  test('a redirect cycle answers a typed failure instead of hanging', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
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
    expect(result.errorOrNull, isA<AppFailure>());
    expect(result.errorOrNull?.message, contains('cycle'));
    expect(delegate.currentState.location, '/');
  });

  test('a redirect that never settles answers a typed hop-limit failure',
      () async {
    var hop = 0;
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'spin',
          path: '/spin',
          redirect: (state, context) async => '/spin?hop=\${hop++}',
          builder: (state) => const Text('spin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('spin', context: ZfaContext.root());
    expect(result.isOk, isFalse);
    expect(result.errorOrNull?.message, contains('hop limit'));
    expect(delegate.currentState.location, '/');
  });

  test('a redirect guard receives the navigation call context', () async {
    ZfaContext? seen;
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'admin',
          path: '/admin',
          redirect: (state, context) async {
            seen = context;
            return '/';
          },
          builder: (state) => const Text('admin'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final callContext = ZfaContext.root();
    await delegate.goNamed('admin', context: callContext);
    expect(identical(seen, callContext), isTrue);
  });

  test('a cancelled navigation context aborts the redirect chain', () async {
    final cancellation = CancellationToken();
    final callContext = ZfaContext.root(cancellation: cancellation);
    var hops = 0;
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'a',
          path: '/a',
          redirect: (state, context) async {
            hops++;
            cancellation.cancel();
            return '/b';
          },
          builder: (state) => const Text('a'),
        ),
        ZfaDestination(
          name: 'b',
          path: '/b',
          redirect: (state, context) async {
            hops++;
            return '/';
          },
          builder: (state) => const Text('b'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('a', context: callContext);
    expect(result.isOk, isFalse);
    expect(result.errorOrNull, isA<CancelledFailure>());
    expect(hops, 1);
    expect(delegate.currentState.location, '/');
  });

  test('a superseded redirect neither mutates the stack nor notifies',
      () async {
    final gate = Completer<void>();
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        detail(),
        ZfaDestination(
          name: 'slow',
          path: '/slow',
          redirect: (state, context) async {
            await gate.future;
            return '/products/1';
          },
          builder: (state) => const Text('slow'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    var notifications = 0;
    delegate.addListener(() => notifications++);
    final slow = delegate.goNamed('slow', context: ZfaContext.root());
    final fast = await delegate.goNamed(
      'detail',
      pathParameters: <String, String>{'id': '2'},
      context: ZfaContext.root(),
    );
    expect(fast.isOk, isTrue, reason: '\${fast.errorOrNull}');
    final before = notifications;
    gate.complete();
    final slowResult = await slow;
    expect(slowResult.isOk, isFalse);
    expect(delegate.currentState.location, '/products/2');
    expect(notifications, before);
  });

  test('a redirect finishing after a pop does not resurrect the popped route',
      () async {
    final gate = Completer<void>();
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        detail(),
        ZfaDestination(
          name: 'slow',
          path: '/slow',
          redirect: (state, context) async {
            await gate.future;
            return '/products/2';
          },
          builder: (state) => const Text('slow'),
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
    final slow = delegate.goNamed('slow', context: context);
    final popped = await delegate.pop(context);
    expect(popped.isOk, isTrue, reason: '\${popped.errorOrNull}');
    expect(delegate.currentState.location, '/');
    gate.complete();
    final slowResult = await slow;
    expect(slowResult.isOk, isFalse);
    expect(delegate.currentState.location, '/');
  });

  testWidgets('a redirect finishing after a tab pop does not commit', (
    tester,
  ) async {
    final gate = Completer<void>();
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
        ZfaDestination(
          name: 'slow',
          path: '/slow',
          redirect: (state, context) async {
            await gate.future;
            return '/products/2';
          },
          builder: (state) => const Text('slow'),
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
    final tab = delegate.tabNavigatorKey('profile').currentState!;
    unawaited(
      tab.push(
        PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Text('inner'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tab.canPop(), isTrue);
    final slow = delegate.goNamed('slow', context: ZfaContext.root());
    final popped = await delegate.pop(ZfaContext.root());
    expect(popped.isOk, isTrue, reason: '\${popped.errorOrNull}');
    expect(tab.canPop(), isFalse);
    gate.complete();
    final result = await slow;
    expect(result.isOk, isFalse);
    await tester.pump();
    expect(find.text('profile'), findsOneWidget);
  });

  testWidgets(
    'a redirect finishing after a navigator page removal does not commit',
    (tester) async {
      final gate = Completer<void>();
      final delegate = ZfaRouterDelegate(
        context: ZfaContext.root(),
        destinations: <ZfaDestination>[
          home(),
          detail(),
          ZfaDestination(
            name: 'slow',
            path: '/slow',
            redirect: (state, context) async {
              await gate.future;
              return '/products/2';
            },
            builder: (state) => const Text('slow'),
          ),
        ],
      );
      addTearDown(delegate.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ListenableBuilder(
            listenable: delegate,
            builder: (context, _) => delegate.build(context),
          ),
        ),
      );
      final pushed = await delegate.pushNamed(
        'detail',
        pathParameters: <String, String>{'id': '1'},
        context: ZfaContext.root(),
      );
      expect(pushed.isOk, isTrue, reason: '\${pushed.errorOrNull}');
      await tester.pump();
      expect(delegate.currentState.location, '/products/1');
      final slow = delegate.goNamed('slow', context: ZfaContext.root());
      final navigator = tester.widget<Navigator>(find.byType(Navigator).first);
      navigator.onDidRemovePage!(
        ZfaPage<Object?>(
          key: navigator.pages.last.key,
          child: const SizedBox.shrink(),
        ),
      );
      await tester.pump();
      expect(delegate.currentState.location, '/');
      gate.complete();
      final slowResult = await slow;
      expect(slowResult.isOk, isFalse);
      await tester.pump();
      expect(delegate.currentState.location, '/');
    },
  );

  test('a redirect finishing after disposal leaves the stack alone', () async {
    final gate = Completer<void>();
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        detail(),
        ZfaDestination(
          name: 'slow',
          path: '/slow',
          redirect: (state, context) async {
            await gate.future;
            return '/products/1';
          },
          builder: (state) => const Text('slow'),
        ),
      ],
    );
    final pending = delegate.goNamed('slow', context: ZfaContext.root());
    await delegate.dispose();
    final before = delegate.currentState.location;
    gate.complete();
    final result = await pending;
    expect(result.isOk, isFalse);
    expect(delegate.currentState.location, before);
  });

  testWidgets('parks a cold-start deep link until the app is ready', (
    tester,
  ) async {
    var ready = false;
    final refresh = _Refresh();
    addTearDown(refresh.dispose);
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      isReady: () => ready,
      refreshListenable: refresh,
      destinations: <ZfaDestination>[home(), detail()],
    );
    addTearDown(delegate.dispose);
    await delegate.setNewRoutePath(
      const ZfaRouteState(
        location: '/products/7',
        path: '/products/:id',
        matchedLocation: '/products/7',
      ),
    );
    expect(delegate.currentState.location, '/');

    ready = true;
    refresh.trigger();
    await tester.pump();
    expect(delegate.currentState.location, '/products/7');
  });

  test('disposal closes the state stream and is idempotent', () async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
    );
    final states = delegate.stateStream;
    await delegate.dispose();
    await delegate.dispose();
    await expectLater(states, emitsDone);
  });

  test('the route-information provider disposes its value', () {
    final provider = ZfaRouteInformationProvider(initialLocation: '/');
    provider.dispose();
    expect(() => provider.addListener(() {}), throwsFlutterError);
  });

  test('the app router disposes the provider it owns', () {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[home()],
    );
    addTearDown(delegate.dispose);
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    final provider = router.routerConfig.routeInformationProvider!;
    router.dispose();
    expect(() => provider.addListener(() {}), throwsFlutterError);
  });
''';
