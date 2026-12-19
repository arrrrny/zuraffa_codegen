/// The deterministic `package:zuraffa_flutter` navigation emitter (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_engine.dart';
import 'flutter_navigation_router.dart';
import 'flutter_navigation_shell.dart';
import 'flutter_navigation_support.dart';

/// One navigation file the emitter writes into `zuraffa_flutter`: the engine
/// library and the root test suite covering it.
final class FlutterNavigationFile {
  /// Creates a navigation file pair.
  const FlutterNavigationFile({
    required this.path,
    required this.library,
    required this.testPath,
    required this.test,
  });

  /// The engine library's package-relative path.
  final String path;

  /// The engine library.
  final Library library;

  /// The root test suite's package-relative path.
  final String testPath;

  /// The root test suite.
  final Library test;
}

/// Every navigation file the `zuraffa_flutter` emitter writes.
List<FlutterNavigationFile> flutterNavigationFiles() {
  return <FlutterNavigationFile>[
    FlutterNavigationFile(
      path: 'lib/src/navigation/zfa_navigation.dart',
      library: _navigationLibrary(),
      testPath: 'test/navigation/zfa_navigation_test.dart',
      test: _navigationTestLibrary(),
    ),
  ];
}

/// The navigation engine library.
Library _navigationLibrary() => navLibrary(
  [
    Directive.import('dart:async'),
    Directive.import('package:flutter/widgets.dart'),
    Directive.import('package:zuraffa/zuraffa.dart'),
  ],
  [
    ...flutterNavigationEngineBody(),
    ...flutterNavigationRouterBody(),
    ...flutterNavigationShellBody(),
  ],
);

Library _navigationTestLibrary() => Library(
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

/// The `main()` body of the root navigation suite.

const String _navigationTestBody = '''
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
  test('parks non-home links and replays them FIFO', () {
    final buffer = ZfaDeepLinkBuffer(homePath: '/');
    expect(buffer.park('/a'), '/');
    expect(buffer.park('/'), '/');
    expect(buffer.park('/b'), '/');
    expect(buffer.pending, <String>['/a', '/b']);
    expect(buffer.hasPending, isTrue);
    expect(buffer.take(), '/a');
    expect(buffer.take(), '/b');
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
});
''';

// ---------------------------------------------------------------------------
// Minimal code_builder helpers (the bridge emitters keep their own copies;
// these are the subset the navigation engine needs).
// ---------------------------------------------------------------------------

/// A plain reference (a local type or a `dart:core` type).
