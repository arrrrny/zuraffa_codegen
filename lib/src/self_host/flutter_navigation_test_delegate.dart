/// The core delegate contracts of the emitted navigation test suite (issue #769), split out of
/// `flutter_navigation_test_core.dart`.
library;

/// The core delegate contracts of the emitted navigation test suite.
const String navigationTestDelegateBody = '''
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

  test(
      'a terminal guard exactly at the hop ceiling lands on the terminal state',
      () async {
    // _maxRedirectHops is private to the delegate, so the probe reads the
    // ceiling from the hop-limit failure instead of repeating the constant.
    var hop = 0;
    final probe = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        ZfaDestination(
          name: 'probe',
          path: '/probe',
          redirect: (state, context) async => '/probe?hop=\${hop++}',
          builder: (state) => const Text('probe'),
        ),
      ],
    );
    addTearDown(probe.dispose);
    final probeResult =
        await probe.goNamed('probe', context: ZfaContext.root());
    final ceiling = int.parse(
      RegExp(r'hop limit of (\\d+)')
          .firstMatch(probeResult.errorOrNull!.message)!
          .group(1)!,
    );
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        home(),
        for (var index = 0; index < ceiling; index++)
          ZfaDestination(
            name: 'r\${index}',
            path: '/r\${index}',
            redirect: (state, context) async =>
                index == ceiling - 1 ? '/terminal' : '/r\${index + 1}',
            builder: (state) => Text('/r\${index}'),
          ),
        ZfaDestination(
          name: 'terminal',
          path: '/terminal',
          builder: (state) => const Text('terminal'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    final result = await delegate.goNamed('r0', context: ZfaContext.root());
    expect(result.isOk, isTrue, reason: '\${result.errorOrNull}');
    expect(delegate.currentState.location, '/terminal');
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

''';
