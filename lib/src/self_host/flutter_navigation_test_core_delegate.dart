/// The delegate half of the emitted navigation test suite (issue #769):
/// redirects, supersession and disposal, split out of
/// `flutter_navigation_test_core.dart`.
part of 'flutter_navigation_test_core.dart';

const String _navigationTestCoreDelegateBody =
    '''  testWidgets('a redirect replaces the target location', (tester) async {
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
