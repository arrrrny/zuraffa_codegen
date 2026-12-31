/// The mount-test suites emitted beside each Flutter bridge, kept in a part of
/// [flutterBridgeLibrary] so every suite shares the one code_builder helpers.
part of 'flutter_bridges.dart';

/// The mount test for [widget], or an empty string when it has none.
String _bridgeSmokeTest(String widget) => switch (widget) {
  'ZfaSignalBuilder' =>
    '''
testWidgets('ZfaSignalBuilder rebuilds when its signal changes', (
  tester,
) async {
  final signal = ZfaSignal<int>(Object(), 0);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaSignalBuilder<int>(
        signal: signal,
        builder: (context, value) => Text('value \$value'),
      )),
  );
  expect(find.text('value 0'), findsOneWidget);
  signal.value = 1;
  await tester.pump();
  expect(find.text('value 1'), findsOneWidget);
});
''',
  'CleanView' =>
    '''
testWidgets('CleanView renders the idle and ready slots', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: CleanView<int>(
        slice: const AsyncSliceIdle<int>(),
        ready: (context, data) => Text('ready \$data'),
        empty: (context) => const Text('empty'),
      )),
  );
  expect(find.text('empty'), findsOneWidget);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: CleanView<int>(
        slice: AsyncSlice.ready(data: 1, isRefreshing: false),
        ready: (context, data) => Text('ready \$data'),
      )),
  );
  expect(find.text('ready 1'), findsOneWidget);
});
''',
  'FlutterUncaughtErrorBridge' =>
    '''
testWidgets('FlutterUncaughtErrorBridge renders its child', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: FlutterUncaughtErrorBridge(child: const Text('body')),
    ),
  );
  expect(find.text('body'), findsOneWidget);
});

testWidgets(
  'FlutterUncaughtErrorBridge out-of-order dispose restores the handlers '
  'verbatim and drops a disposed bridge from forwarding',
  (tester) async {
    final failures = <String>[];
    // A non-reporting sentinel: the default FlutterError.onError would re-report
    // every dispatched exception to the test framework, which is not what the
    // bridge under test owns.
    final previousFlutter = <FlutterErrorDetails>[].add;
    addTearDown(() => FlutterError.onError = previousFlutter);
    // Platform global sentinel, mirroring the FlutterError one: the bridge owns
    // the platform hook too, so the test installs a non-reporting sentinel and
    // pins the restore to it.
    bool platformSentinel(Object error, StackTrace stack) => true;
    final previousPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() => PlatformDispatcher.instance.onError = previousPlatform);

    final outerKey = GlobalKey();
    final innerKey = GlobalKey();
    var mountOuter = true;
    late void Function(VoidCallback) update;

    FlutterError.onError = previousFlutter;
    PlatformDispatcher.instance.onError = platformSentinel;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return mountOuter
                ? FlutterUncaughtErrorBridge(
                    key: outerKey,
                    onFailure: (f) => failures.add('outer'),
                    child: FlutterUncaughtErrorBridge(
                      key: innerKey,
                      onFailure: (f) => failures.add('inner'),
                      child: const SizedBox.shrink(),
                    ),
                  )
                : FlutterUncaughtErrorBridge(
                    key: innerKey,
                    onFailure: (f) => failures.add('inner'),
                    child: const SizedBox.shrink(),
                  );
          },
        ),
      ),
    );

    FlutterError.onError!(
      FlutterErrorDetails(exception: Exception('both'), stack: StackTrace.current),
    );
    expect(failures, containsAll(['outer', 'inner']));

    failures.clear();
    update(() => mountOuter = false);
    await tester.pump();
    FlutterError.onError!(
      FlutterErrorDetails(
        exception: Exception('inner-only'),
        stack: StackTrace.current,
      ),
    );
    expect(
      failures,
      isNot(contains('outer')),
      reason: 'a disposed outer bridge must not forward after unmount',
    );
    expect(failures, contains('inner'));

    // Platform global: a mounted bridge forwards platform errors, and a bridge
    // disposed out of order stops forwarding them while the inner stays mounted.
    failures.clear();
    PlatformDispatcher.instance.onError!(
      Exception('platform-inner-only'),
      StackTrace.current,
    );
    expect(
      failures,
      isNot(contains('outer')),
      reason:
          'a disposed outer bridge must not forward platform errors after unmount',
    );
    expect(failures, contains('inner'));

    await tester.pumpWidget(const SizedBox.shrink());
    expect(FlutterError.onError, same(previousFlutter));
    expect(PlatformDispatcher.instance.onError, same(platformSentinel));
  },
);''',
  'ZfaFlightRecorderTrigger' =>
    '''
testWidgets(
  'ZfaFlightRecorderTrigger out-of-order dispose restores the handler and '
  'stops recording from a disposed trigger',
  (tester) async {
    final original = <FlutterErrorDetails>[].add;
    // A non-reporting sentinel (see the uncaught bridge test).
    addTearDown(() => FlutterError.onError = original);
    final outerRecorder =
        ZfaFlightRecorder(clock: const ZfaSystemClock(), maxEntries: 100, maxBytes: 1 << 20);
    final innerRecorder =
        ZfaFlightRecorder(clock: const ZfaSystemClock(), maxEntries: 100, maxBytes: 1 << 20);
    final outerKey = GlobalKey();
    final innerKey = GlobalKey();
    var mountOuter = true;
    late void Function(VoidCallback) update;

    FlutterError.onError = original;

    FlutterErrorDetails details() => FlutterErrorDetails(
      exception: Exception('recorded'),
      stack: StackTrace.current,
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return mountOuter
                ? ZfaFlightRecorderTrigger(
                    key: outerKey,
                    recorder: outerRecorder,
                    traceId: 't',
                    child: ZfaFlightRecorderTrigger(
                      key: innerKey,
                      recorder: innerRecorder,
                      traceId: 't',
                      child: const SizedBox.shrink(),
                    ),
                  )
                : ZfaFlightRecorderTrigger(
                    key: innerKey,
                    recorder: innerRecorder,
                    traceId: 't',
                    child: const SizedBox.shrink(),
                  );
          },
        ),
      ),
    );

    FlutterError.onError!(details());
    expect(outerRecorder.entryCount, 1);
    expect(innerRecorder.entryCount, 1);

    update(() => mountOuter = false);
    await tester.pump();
    final outerBefore = outerRecorder.entryCount;
    FlutterError.onError!(details());
    expect(
      outerRecorder.entryCount,
      outerBefore,
      reason: 'a disposed trigger must not record after unmount',
    );
    expect(innerRecorder.entryCount, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(FlutterError.onError, same(original));
  },
);''',
  'ZfaScope' =>
    '''
testWidgets('ZfaScope exposes its value to the subtree', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaScope<int>(
        value: 7,
        child: Builder(
          builder: (context) => Text('\${ZfaScope.of<int>(context)}'),
        ),
      ),
    ),
  );
  expect(find.text('7'), findsOneWidget);
});
''',
  'ZfaFormField' =>
    '''
testWidgets('ZfaFormField binds the matching violation', (tester) async {
  const violations = <FieldViolation>[
    FieldViolation(path: '/email', expected: 'String', actual: 'int'),
  ];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaViolationScope(
        violations: violations,
        child: ZfaFormField(
          field: 'email',
          builder: (context, violation) =>
              Text(violation == null ? 'ok' : 'invalid'),
        ),
      ),
    ),
  );
  expect(find.text('invalid'), findsOneWidget);
});
''',
  'ZuraffaAppRunner' =>
    '''
testWidgets('ZuraffaAppRunner renders loading while boot is pending', (
  tester,
) async {
  final completer = Completer<Result<ZuraffaBootstrap, AppFailure>>();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZuraffaAppRunner(
        bootstrap: () => completer.future,
        loading: (context) => const Text('booting'),
        builder: (context, bootstrap) => const SizedBox.shrink())));
  expect(find.text('booting'), findsOneWidget);
});

testWidgets('ZuraffaAppRunner attaches X-Ray and detaches on dispose', (
  tester,
) async {
  final completer = Completer<Result<ZuraffaBootstrap, AppFailure>>();
  final registrar = _RecordingXrayRegistrar();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZuraffaAppRunner(
        bootstrap: () => completer.future,
        loading: (context) => const Text('booting'),
        builder: (context, bootstrap) => const SizedBox.shrink(),
        xrayRegistrar: registrar)));
  expect(registrar.attaches, 1);
  expect(registrar.detaches, 0);
  await tester.pumpWidget(const SizedBox.shrink());
  expect(registrar.detaches, 1);
});

testWidgets('ZuraffaAppRunner re-wires X-Ray when the registrar changes', (
  tester,
) async {
  final completer = Completer<Result<ZuraffaBootstrap, AppFailure>>();
  final first = _RecordingXrayRegistrar();
  final second = _RecordingXrayRegistrar();
  Widget mount(_RecordingXrayRegistrar registrar) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZuraffaAppRunner(
      bootstrap: () => completer.future,
      loading: (context) => const Text('booting'),
      builder: (context, bootstrap) => const SizedBox.shrink(),
      xrayRegistrar: registrar));
  await tester.pumpWidget(mount(first));
  expect(first.attaches, 1);
  await tester.pumpWidget(mount(second));
  expect(first.detaches, 1);
  expect(second.attaches, 1);
  expect(second.detaches, 0);
  await tester.pumpWidget(const SizedBox.shrink());
  expect(second.detaches, 1);
});
''',
  'ZfaMarketScope' =>
    '''
testWidgets('ZfaMarketScope exposes its market to the subtree', (tester) async {
  const market = ZfaMarketContext(
    languageTag: 'en',
    countryCode: 'US',
    currencyCode: 'USD',
    timeZoneId: 'UTC',
    isRtl: false,
  );
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaMarketScope(
        market: market,
        child: Builder(
          builder: (context) => Text(ZfaMarketScope.of(context).countryCode),
        ),
      ),
    ),
  );
  expect(find.text('US'), findsOneWidget);
});
''',
  'ZfaComputeBuilder' => _computeBuilderSmokeTest,
  'ZfaConnectivityBanner' =>
    '''
testWidgets('ZfaConnectivityBanner follows the link state', (tester) async {
  final service = ZfaConnectivityService(
    initial: ZfaConnectivityState.offline,
  );
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaConnectivityBanner(service: service),
    ),
  );
  expect(find.text('Offline'), findsOneWidget);
  service.update(ZfaConnectivityState.wifi);
  await tester.pump();
  expect(find.text('Offline'), findsNothing);
});
''',
  'ZfaReactionListener' =>
    '''
testWidgets('ZfaReactionListener does not call onRun after unmount', (
  tester,
) async {
  final gate = Completer<Result<Object?, AppFailure>>();
  final intents = ZfaSignal<Object?>(Object(), 'intent');
  var onRunCalls = 0;
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaReactionListener(
        bus: ZfaReactionBus(),
        intents: intents,
        handler: (intent, context) => gate.future,
        onRun: (result) => onRunCalls++,
        child: const SizedBox.shrink(),
      ),
    ),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  gate.complete(const Ok<Object?, AppFailure>(null));
  await tester.pump();
  expect(onRunCalls, 0);
});

testWidgets('ZfaReactionListener reports async errors', (tester) async {
  final intents = ZfaSignal<Object?>(Object(), 'intent');
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaReactionListener(
        bus: ZfaReactionBus(),
        intents: intents,
        handler: (intent, context) async =>
            const Ok<Object?, AppFailure>(null),
        onRun: (result) => throw StateError('onRun failed'),
        child: const SizedBox.shrink(),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isStateError);
});

testWidgets('ZfaReactionListener does not refire an unchanged intent', (
  tester,
) async {
  var runs = 0;
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), 'intent');
  Widget app() => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaReactionListener(
      bus: bus,
      intents: intents,
      handler: (intent, context) async {
        runs++;
        return const Ok<Object?, AppFailure>(null);
      },
      child: const SizedBox.shrink(),
    ),
  );
  await tester.pumpWidget(app());
  await tester.pump();
  expect(runs, 1);
  await tester.pumpWidget(app());
  await tester.pump();
  expect(runs, 1);
});

testWidgets('ZfaReactionListener uses an updated context', (tester) async {
  ZfaContext? seen;
  var runs = 0;
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), 'first');
  Widget app(ZfaContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaReactionListener(
      bus: bus,
      intents: intents,
      context: context,
      handler: (intent, runContext) async {
        seen = runContext;
        runs++;
        return const Ok<Object?, AppFailure>(null);
      },
      child: const SizedBox.shrink(),
    ),
  );
  final first = ZfaContext.root();
  final second = ZfaContext.root();
  await tester.pumpWidget(app(first));
  await tester.pump();
  expect(seen, same(first));
  expect(runs, 1);
  await tester.pumpWidget(app(second));
  await tester.pump();
  expect(runs, 1, reason: 'a context-only rebuild must not refire the intent');
  intents.value = 'second';
  await tester.pump();
  expect(seen, same(second));
  expect(runs, 2);
});
''',
  'ZfaStoreQueryBuilder' =>
    '''
testWidgets('ZfaStoreQueryBuilder renders loading, ready and failed slices',
    (tester) async {
  final controller = StreamController<List<_TestEntity>>();
  addTearDown(controller.close);
  final adapter = _StubStoreAdapter(controller);

  Widget build() => Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaStoreQueryBuilder<_TestEntity>(
          adapter: adapter,
          builder: (context, slice) {
            if (slice is AsyncSliceReady<List<_TestEntity>>) {
              return Text('ready:\${slice.data.length}');
            }
            if (slice is AsyncSliceFailed) {
              return const Text('failed');
            }
            return const Text('loading');
          },
        ),
      );

  await tester.pumpWidget(build());
  expect(find.text('loading'), findsOneWidget);

  controller.add(const [_TestEntity()]);
  await tester.pumpAndSettle();
  expect(find.text('ready:1'), findsOneWidget);

  controller.addError(StateError('boom'));
  await tester.pumpAndSettle();
  expect(find.text('failed'), findsOneWidget);
});
''',
  'ZfaWindowScope' =>
    '''
testWidgets(
  'ZfaWindowScope.of exposes the window id and maybeOf is null outside the '
  'scope',
  (tester) async {
    ZfaContainer container() => ZfaContainer(
          registry: ZfaTypeRegistry(),
          store: null,
          outboxStorage: InMemoryOutboxStorage(),
          reactionBus: ZfaReactionBus(),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaWindowScope(
          windowId: 'w1',
          container: container(),
          child: Builder(
            builder: (context) => Text(ZfaWindowScope.of(context).windowId),
          ),
        ),
      ),
    );
    expect(find.text('w1'), findsOneWidget);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) => Text(
            ZfaWindowScope.maybeOf(context) == null ? 'none' : 'some',
          ),
        ),
      ),
    );
    expect(find.text('none'), findsOneWidget);
  },
);

testWidgets(
  'ZfaWindowScope updates its dependents when the window id changes and '
  'stays stable on an identical scope',
  (tester) async {
    final container = ZfaContainer(
      registry: ZfaTypeRegistry(),
      store: null,
      outboxStorage: InMemoryOutboxStorage(),
      reactionBus: ZfaReactionBus(),
    );
    var builds = 0;
    final child = Builder(
      builder: (context) {
        builds++;
        return Text(ZfaWindowScope.of(context).windowId);
      },
    );
    Widget build(String windowId) => Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaWindowScope(
            windowId: windowId,
            container: container,
            child: child,
          ),
        );
    await tester.pumpWidget(build('w1'));
    expect(find.text('w1'), findsOneWidget);
    final buildsAfterFirst = builds;

    // A new window id notifies dependents and they render the new id.
    await tester.pumpWidget(build('w2'));
    expect(find.text('w2'), findsOneWidget);
    expect(
      builds,
      greaterThan(buildsAfterFirst),
      reason: 'a new window id must notify dependents',
    );

    // An identical scope (same container, same window id) must not rebuild
    // its dependents: updateShouldNotify returns false.
    final buildsAfterChange = builds;
    await tester.pumpWidget(build('w2'));
    expect(find.text('w2'), findsOneWidget);
    expect(
      builds,
      buildsAfterChange,
      reason: 'an identical window id must not notify dependents',
    );
  },
);
''',
  'ControlledWidget' =>
    '''
testWidgets(
  'ControlledWidget.value renders and rebuilds when the controller state changes',
  (tester) async {
    final controller = _StubController();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ControlledWidget.value(
          controller: controller,
          builder: (context, c) => Text('value \${c.state.value}'),
        ),
      ),
    );
    expect(find.text('value 0'), findsOneWidget);
    controller.state.value = 1;
    await tester.pump();
    expect(find.text('value 1'), findsOneWidget);
  },
);
''',
  'ZfaAppLifecycleBridge' =>
    '''
testWidgets(
  'ZfaAppLifecycleBridge mounts, calls onPause on paused and disposes cleanly',
  (tester) async {
    final bootstrap = await tester.runAsync(() async {
      final tempDir = await Directory.systemTemp.createTemp('lifecycle_');
      final bootstrapped = await ZuraffaBootstrap.run(
        descriptors: const [],
        persistence: ZfaPersistenceDescriptor.fileWal(
          directoryPath: tempDir.path,
        ),
      );
      expect(bootstrapped.errorOrNull, isNull);
      return bootstrapped.valueOrNull;
    });
    expect(bootstrap, isNotNull);

    var pauseCalls = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaAppLifecycleBridge(
          bootstrap: bootstrap!,
          onPause: () async {
            pauseCalls++;
          },
          child: const Text('body'),
        ),
      ),
    );
    expect(find.text('body'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(pauseCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(pauseCalls, 1, reason: 'unmount must not re-fire onPause');

    await tester.runAsync(() => bootstrap.dispose());
  },
);
''',
  'ZfaAppVersionGate' =>
    '''
testWidgets(
  'ZfaAppVersionGate renders its child while the version is allowed',
  (tester) async {
    AppVersionGateService gate(String current, String minimum) =>
        AppVersionGateService(
          market: const ZfaMarketContext(
            languageTag: 'en',
            countryCode: 'US',
            currencyCode: 'USD',
            timeZoneId: 'UTC',
            isRtl: false,
          ),
          currentVersion: current,
          policy: ZfaAppVersionPolicy(
            minimumSupportedVersion: minimum,
            latestVersion: current,
          ),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaAppVersionGate(
          gate: gate('2.0.0', '1.0.0'),
          child: const Text('allowed'),
        ),
      ),
    );
    expect(find.text('allowed'), findsOneWidget);
  },
);

testWidgets(
  'ZfaAppVersionGate renders the blocked slot when the version is blocked',
  (tester) async {
    AppVersionGateService gate(String current, String minimum) =>
        AppVersionGateService(
          market: const ZfaMarketContext(
            languageTag: 'en',
            countryCode: 'US',
            currencyCode: 'USD',
            timeZoneId: 'UTC',
            isRtl: false,
          ),
          currentVersion: current,
          policy: ZfaAppVersionPolicy(
            minimumSupportedVersion: minimum,
            latestVersion: current,
          ),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaAppVersionGate(
          gate: gate('0.1.0', '1.0.0'),
          child: const Text('allowed'),
          blocked: (context, status) => Text('blocked:\$status'),
        ),
      ),
    );
    expect(find.text('allowed'), findsNothing);
    expect(
      find.text('blocked:AppVersionStatus.forceUpgradeRequired'),
      findsOneWidget,
    );
  },
);
''',
  'ZfaFeatureFlagBuilder' =>
    '''
testWidgets(
  'ZfaFeatureFlagBuilder renders orElse for a missing flag',
  (tester) async {
    final service = FeatureFlagService(
      market: const ZfaMarketContext(
        languageTag: 'en',
        countryCode: 'US',
        currencyCode: 'USD',
        timeZoneId: 'UTC',
        isRtl: false,
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaFeatureFlagBuilder(
          service: service,
          flag: 'absent',
          orElse: 'orElse',
          builder: (context, value) => Text('value:\$value'),
        ),
      ),
    );
    expect(find.text('value:orElse'), findsOneWidget);
  },
);

testWidgets(
  'ZfaFeatureFlagBuilder rebuilds when the flag is set',
  (tester) async {
    final service = FeatureFlagService(
      market: const ZfaMarketContext(
        languageTag: 'en',
        countryCode: 'US',
        currencyCode: 'USD',
        timeZoneId: 'UTC',
        isRtl: false,
      ),
      defaults: [const ZfaFeatureFlag(key: 'feat', boolValue: false)],
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaFeatureFlagBuilder(
          service: service,
          flag: 'feat',
          builder: (context, value) => Text('value:\$value'),
        ),
      ),
    );
    expect(find.text('value:false'), findsOneWidget);

    service.applySnapshot([const ZfaFeatureFlag(key: 'feat', boolValue: true)]);
    await tester.pump();
    expect(find.text('value:true'), findsOneWidget);
  },
);
''',
  'ZfaIntentShortcuts' =>
    '''
testWidgets(
  'ZfaIntentShortcuts dispatches the bound intent through the enclosing '
  'ControlledWidget',
  (tester) async {
    final controller = _StubController();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ControlledWidget.value(
          controller: controller,
          builder: (context, c) => ZfaIntentShortcuts<_StubController>(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): () =>
                  const _MyIntent(),
            },
            child: const Text('target'),
          ),
        ),
      ),
    );
    expect(find.text('target'), findsOneWidget);
    expect(controller.dispatched, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(controller.dispatched, hasLength(1));
    expect(controller.dispatched.single, isA<_MyIntent>());
  },
);
''',
  'ZfaPlatformMenuBar' =>
    '''
testWidgets(
  'ZfaPlatformMenuBar renders its child above the menu entries',
  (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaPlatformMenuBar(
          entries: [
            ZfaMenuEntry(
              label: 'File',
              items: [
                ZfaMenuEntry(label: 'Open', onSelected: () {}),
                ZfaMenuEntry(label: 'Quit', onSelected: () {}),
              ],
            ),
            ZfaMenuEntry(label: 'Edit', onSelected: () {}),
          ],
          child: const Text('content'),
        ),
      ),
    );
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(PlatformMenuBar), findsOneWidget);
  },
);
''',
  _ => _bridgeSmokeTestTail(widget),
};
