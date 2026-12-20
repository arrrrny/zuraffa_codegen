/// The redirect-race, readiness and disposal contracts of the emitted navigation test suite (issue #769), split out of
/// `flutter_navigation_test_core.dart`.
library;

/// The redirect-race, readiness and disposal contracts of the emitted navigation test suite.
const String navigationTestDelegateLifecycleBody = '''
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

  test('a parked configuration supersedes a pending guard', () async {
    var ready = true;
    final gate = Completer<void>();
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      isReady: () => ready,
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
    final pending = delegate.setNewRoutePath(
      const ZfaRouteState(
        location: '/slow',
        path: '/slow',
        matchedLocation: '/slow',
      ),
    );
    ready = false;
    await delegate.setNewRoutePath(
      const ZfaRouteState(
        location: '/products/2',
        path: '/products/:id',
        matchedLocation: '/products/2',
      ),
    );
    expect(delegate.currentState.location, '/');
    gate.complete();
    await pending;
    expect(delegate.currentState.location, '/');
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
