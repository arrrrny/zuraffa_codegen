/// The bridge test-library emitters of [flutterBridgeLibrary]: the
/// smoke test each bridge ships with, in a part of the same library
/// so it shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// The root widget test for [bridge] (issue #740), emitted into the
/// `zuraffa_flutter` package's own `test/` tree.
///
/// Every bridge gets a compile-level contract test naming it through the
/// package barrel, and the bridges with a Flutter-only constructor additionally
/// get a mount test that exercises their real behavior. A bridge whose
/// dependencies are durable-runtime objects (a store adapter, a bootstrap) is
/// covered by the contract test only: constructing a fake of a kernel
/// interface in generated code would be a second, drifting definition of it.
Library flutterBridgeTestLibrary(WidgetBridgeDescriptor bridge) {
  final widget = bridge.widgetClass;
  final smoke = _bridgeSmokeTest(widget);
  return _library(
    [
      Directive.import('package:flutter_test/flutter_test.dart'),
      if (_bridgeTestUsesWidgets(widget))
        Directive.import('package:flutter/widgets.dart'),
      if (widget == 'ZuraffaAppRunner' ||
          widget == 'ZfaReactionListener' ||
          widget == 'ZfaTaskProgressBuilder' ||
          widget == 'ZfaSyncStatusBuilder')
        Directive.import(_dartAsync),
      Directive.import('package:zuraffa_flutter/zuraffa_flutter.dart'),
    ],
    [
      Method((m) {
        m.name = 'main';
        m.returns = refer('void');
        m.body = Code('''
test('$widget is exported from the zuraffa_flutter barrel', () {
  const Type bridge = $widget;
  expect(bridge, isNotNull);
});
$smoke
''');
      }),
      ..._bridgeTestSupport(widget),
    ],
  );
}

/// Whether the emitted test for [widget] renders Flutter widgets.
bool _bridgeTestUsesWidgets(String widget) => const {
  'ZfaSignalBuilder',
  'CleanView',
  'FlutterUncaughtErrorBridge',
  'ZfaScope',
  'ZfaFormField',
  'ZuraffaAppRunner',
  'ZfaMarketScope',
  'ZfaConnectivityBanner',
  'ZfaComputeBuilder',
  'ZfaReactionListener',
  'ZfaTaskProgressBuilder',
  'ZfaSyncStatusBuilder',
}.contains(widget);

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
''',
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
  'ZfaComputeBuilder' =>
    '''
testWidgets('ZfaComputeBuilder reruns when its input changes', (tester) async {
  Widget app(int input, int Function(int) work) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: input,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  int work(int value) => value * 2;
  await tester.pumpWidget(app(1, work));
  await tester.pumpAndSettle();
  expect(find.text('2'), findsOneWidget);
  await tester.pumpWidget(app(2, work));
  await tester.pumpAndSettle();
  expect(find.text('4'), findsOneWidget);
});

testWidgets('ZfaComputeBuilder reruns when its work closure changes', (
  tester,
) async {
  Widget app(int Function(int) work) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: 1,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  await tester.pumpWidget(app((value) => value * 2));
  await tester.pumpAndSettle();
  expect(find.text('2'), findsOneWidget);
  await tester.pumpWidget(app((value) => value * 3));
  await tester.pumpAndSettle();
  expect(find.text('3'), findsOneWidget);
});

testWidgets('ZfaComputeBuilder does not rerun identical work', (tester) async {
  var runs = 0;
  int work(int value) {
    runs++;
    return value * 2;
  }
  Widget app() => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: 1,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  await tester.pumpWidget(app());
  await tester.pumpAndSettle();
  expect(runs, 1);
  await tester.pumpWidget(app());
  await tester.pumpAndSettle();
  expect(runs, 1);
});
''',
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
  'ZfaTaskProgressBuilder' =>
    '''
testWidgets(
  'ZfaTaskProgressBuilder polls a replacement storage before the old read settles',
  (tester) async {
    final stalled = Completer<void>();
    final stalling = _StallingTaskStorage(stalled.future);
    final replacement = InMemoryTaskStorage();
    await replacement.upsertTask(
      const ZfaTaskRecord(
        taskId: 'task-1',
        taskName: 'demo',
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: <String, Object?>{},
        ownerId: 'owner',
        leaseExpiresAtMillis: 0,
      ),
    );
    ZfaTaskProgress? progress;
    Widget app(ZfaTaskStorage storage) => Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaTaskProgressBuilder(
        storage: storage,
        interval: const Duration(days: 1),
        builder: (context, value) {
          if (value case AsyncSliceReady<ZfaTaskProgress>(:final data)) {
            progress = data;
          }
          return const SizedBox.shrink();
        },
      ),
    );
    await tester.pumpWidget(app(stalling));
    expect(progress, isNull);
    await tester.pumpWidget(app(replacement));
    await tester.pump();
    expect(
      progress?.total,
      1,
      reason: 'the replacement storage is polled without waiting for the old read',
    );
    stalled.complete();
    await tester.pump();
    expect(
      progress?.total,
      1,
      reason: 'the stalled read must not overwrite the replacement slice',
    );
  },
);

testWidgets(
  'ZfaTaskProgressBuilder keeps the replacement generation owning the refresh',
  (tester) async {
    final first = Completer<void>();
    final second = Completer<void>();
    final older = _StallingTaskStorage(first.future);
    final newer = _StallingTaskStorage(second.future);
    Widget app(ZfaTaskStorage storage) => Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaTaskProgressBuilder(
        storage: storage,
        interval: const Duration(seconds: 1),
        builder: (context, value) => const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(app(older));
    await tester.pumpWidget(app(newer));
    expect(newer.reads, 1);
    await tester.pump(const Duration(seconds: 1));
    first.complete();
    await tester.pump();
    expect(
      newer.reads,
      1,
      reason: 'the older read settling must not start a parallel newer read',
    );
    second.complete();
    await tester.pump();
    expect(
      newer.reads,
      2,
      reason: 'the queued refresh belongs to the newer generation',
    );
  },
);
''',
  'ZfaSyncStatusBuilder' =>
    '''
testWidgets(
  'ZfaSyncStatusBuilder polls a replacement outbox before the old read settles',
  (tester) async {
    final stalled = Completer<void>();
    final stalling = _StallingOutboxStorage(stalled.future);
    final replacement = InMemoryOutboxStorage();
    int? pending;
    Widget app(ZfaOutboxStorage storage) => Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaSyncStatusBuilder<_TestEntity, String>(
        outbox: ZfaSyncOutbox<_TestEntity, String>(
          storage: storage,
          codec: const _TestCodec(),
        ),
        interval: const Duration(days: 1),
        builder: (context, value) {
          if (value case AsyncSliceReady<ZfaSyncStatus>(:final data)) {
            pending = data.pending;
          }
          return const SizedBox.shrink();
        },
      ),
    );
    await tester.pumpWidget(app(stalling));
    expect(pending, isNull);
    await tester.pumpWidget(app(replacement));
    await tester.pump();
    expect(
      pending,
      0,
      reason: 'the replacement outbox is polled without waiting for the old read',
    );
    stalled.complete();
    await tester.pump();
    expect(
      pending,
      0,
      reason: 'the stalled read must not overwrite the replacement slice',
    );
  },
);
''',
  _ => '',
};

/// The top-level fakes the refresh-ownership widget tests mount with: Dart has
/// no local classes, so they are emitted beside `main`, never inside it.
List<Class> _bridgeTestSupport(String widget) => switch (widget) {
  'ZfaTaskProgressBuilder' => [_stallingTaskStorage()],
  'ZfaSyncStatusBuilder' => [
    _testEntity(),
    _testCodec(),
    _stallingOutboxStorage(),
  ],
  _ => const [],
};

/// A [ZfaTaskStorage] whose one read waits on a gate, so a widget test can
/// hold it in flight across a `didUpdateWidget`.
Class _stallingTaskStorage() => Class((c) {
  c.name = '_StallingTaskStorage';
  c.modifier = ClassModifier.final$;
  c.implements.add(refer('ZfaTaskStorage'));
  c.constructors.add(_gateConstructor());
  c.fields.addAll([_gateField(), _readsField()]);
  c.methods.addAll([
    _stallingRead(
      'listIncompleteTasks',
      _generic('Future', [
        _generic('List', [refer('ZfaTaskRecord')]),
      ]),
      result: 'const <ZfaTaskRecord>[]',
    ),
    _missingMember(),
  ]);
});

/// A [ZfaOutboxStorage] whose pending read waits on a gate.
Class _stallingOutboxStorage() => Class((c) {
  c.name = '_StallingOutboxStorage';
  c.modifier = ClassModifier.final$;
  c.implements.add(refer('ZfaOutboxStorage'));
  c.constructors.add(_gateConstructor());
  c.fields.addAll([_gateField(), _readsField()]);
  c.methods.addAll([
    _stallingRead(
      'readPending',
      _generic('Future', [
        _generic('List', [refer('ZfaOutboxEntry')]),
      ]),
      result: 'const <ZfaOutboxEntry>[]',
    ),
    _missingMember(),
  ]);
});

/// The entity stand-in [ZfaSyncOutbox] is parameterized with: the status probe
/// never touches its members, only the type bound.
Class _testEntity() => Class((c) {
  c.name = '_TestEntity';
  c.modifier = ClassModifier.final$;
  c.implements.add(_generic('ZorphyEntityBase', [refer('String')]));
  c.constructors.add(
    Constructor((k) {
      k.constant = true;
    }),
  );
  c.methods.add(_missingMember());
});

/// The codec stand-in [ZfaSyncOutbox] requires at construction; the status
/// probe reads the queue length, never the codec.
Class _testCodec() => Class((c) {
  c.name = '_TestCodec';
  c.modifier = ClassModifier.final$;
  c.implements.add(
    _generic('ZfaOutboxCodec', [refer('_TestEntity'), refer('String')]),
  );
  c.constructors.add(
    Constructor((k) {
      k.constant = true;
    }),
  );
  c.methods.add(_missingMember());
});

/// The unnamed constructor taking the gate as `this._gate`.
Constructor _gateConstructor() => Constructor((k) {
  k.requiredParameters.add(
    Parameter((p) {
      p.name = '_gate';
      p.toThis = true;
    }),
  );
});

/// `final Future<void> _gate;` — the read the test stalls.
Field _gateField() => Field((f) {
  f.name = '_gate';
  f.modifier = FieldModifier.final$;
  f.type = _generic('Future', [refer('void')]);
});

/// `int reads = 0;` — how many reads the probe actually started.
Field _readsField() => Field((f) {
  f.name = 'reads';
  f.type = refer('int');
  f.assignment = Code('0');
});

/// A read that counts itself, waits on the gate, then answers [result].
Method _stallingRead(
  String name,
  Reference returns, {
  required String result,
}) => Method((m) {
  m.name = name;
  m.annotations.add(refer('override'));
  m.returns = returns;
  m.modifier = MethodModifier.async;
  m.body = Code('''
reads++;
await _gate;
return $result;
''');
});

/// The `noSuchMethod` forwarder an interface fake declares for every member
/// the probe never calls: the fake implements the interface, not its behavior.
Method _missingMember() => Method((m) {
  m.name = 'noSuchMethod';
  m.annotations.add(refer('override'));
  m.returns = refer('Never');
  m.requiredParameters.add(
    Parameter((p) {
      p.name = 'invocation';
      p.type = refer('Invocation');
    }),
  );
  m.body = Code('throw UnimplementedError(invocation.memberName.toString());');
});

/// A reference to [symbol] parameterized by [types].
TypeReference _generic(String symbol, List<Reference> types) =>
    TypeReference((t) {
      t.symbol = symbol;
      t.types.addAll(types);
    });
