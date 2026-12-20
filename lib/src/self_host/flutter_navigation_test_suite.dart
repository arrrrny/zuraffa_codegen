/// The root `zuraffa_flutter` navigation test suite (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';
import 'flutter_navigation_test_routing.dart';

Library navigationTestLibrary() => Library(
  (b) => b
    ..directives.addAll([
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:flutter_test/flutter_test.dart'),
      // `zuraffa_flutter` re-exports the kernel surface the test uses, so a
      // second import of `zuraffa` is an unnecessary_import under
      // `--fatal-infos`.
      Directive.import('package:zuraffa_flutter/zuraffa_flutter.dart'),
    ])
    ..body.addAll([
      Method(
        (m) => m
          ..name = 'main'
          ..returns = refer('void')
          ..body = const Code(_navigationTestBody),
      ),
      Class(
        (b) => b
          ..name = '_Refresh'
          ..modifier = ClassModifier.final$
          ..extend = refer('ChangeNotifier')
          ..docs.addAll([
            '/// A notifier the test can fire from outside the delegate.',
          ])
          ..methods.add(
            navMethod(
              'trigger',
              returns: refer('void'),
              body: const Code('notifyListeners();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_Counter'
          ..modifier = ClassModifier.final$
          ..extend = navFlutter('StatefulWidget')
          ..docs.addAll([
            '/// A stateful tab body: its count survives a tab switch only when',
            '/// the tab\'s navigator stays alive.',
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'label'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
                ),
            ),
          )
          ..fields.add(navField('label', refer('String')))
          ..methods.add(
            navMethod(
              'createState',
              returns: refer('State<_Counter>'),
              override: true,
              body: const Code('return _CounterState();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_CounterState'
          ..modifier = ClassModifier.final$
          ..extend = navType('State', [refer('_Counter')])
          ..fields.add(
            navField(
              '_count',
              refer('int'),
              assignment: const Code('0'),
              finalField: false,
            ),
          )
          ..methods.add(
            navMethod(
              'build',
              returns: navFlutter('Widget'),
              required: [navParam('context', navFlutter('BuildContext'))],
              override: true,
              body: const Code(
                'return Column(\n'
                '  children: <Widget>[\n'
                "    Text('\${widget.label}:\$_count'),\n"
                '    GestureDetector(\n'
                '      onTap: () => setState(() => _count++),\n'
                "      child: const Text('increment'),\n"
                '    ),\n'
                '  ],\n'
                ');',
              ),
            ),
          ),
      ),
    ]),
);

/// The delegate half of the suite: the pattern, parser, buffer and delegate
/// navigation contracts, followed by the routing half from
/// [navigationTestRoutingBody].
const String _navigationTestBody = '$_coreTestBody$navigationTestRoutingBody';

/// The pattern/parser/buffer and delegate-core tests.
const String _coreTestBody = '''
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
''';
