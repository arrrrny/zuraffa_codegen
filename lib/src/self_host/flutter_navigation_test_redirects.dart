/// The redirect guards, hop bounds and call-context contracts of the emitted
/// navigation test suite (issue #769), split from
/// `flutter_navigation_test_delegate.dart` to keep each source reviewable.
library;

/// The redirect contracts that follow the core delegate navigation tests.
const String navigationTestRedirectsBody = '''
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
            name: 'r\$index',
            path: '/r\$index',
            redirect: (state, context) async =>
                index == ceiling - 1 ? '/terminal' : '/r\${index + 1}',
            builder: (state) => Text('/r\$index'),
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
