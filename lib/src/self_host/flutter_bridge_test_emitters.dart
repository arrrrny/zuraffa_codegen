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
      if (widget == 'ZuraffaAppRunner' || widget == 'ZfaReactionListener')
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
testWidgets('ZfaReactionListener skips onRun after unmount', (tester) async {
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), null);
  final pending = Completer<Result<Object?, AppFailure>>();
  final started = Completer<void>();
  final reported = <Result<ZfaReactionRun, AppFailure>>[];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaReactionListener(
        bus: bus,
        intents: intents,
        handler: (intent, context) {
          started.complete();
          return pending.future;
        },
        onRun: reported.add,
        child: const SizedBox.shrink(),
      ),
    ),
  );
  intents.value = 'dispatch';
  // The run must be in flight before the unmount: without this the test
  // passes vacuously when the handler never ran at all.
  await started.future;
  await tester.pumpWidget(const SizedBox.shrink());
  pending.complete(const Result<Object?, AppFailure>.ok(null));
  await tester.pump();
  expect(reported, isEmpty);
});

testWidgets('ZfaReactionListener reports a throwing onRun', (tester) async {
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), null);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaReactionListener(
        bus: bus,
        intents: intents,
        handler: (intent, context) async =>
            const Result<Object?, AppFailure>.ok(null),
        onRun: (result) => throw StateError('onRun boom'),
        child: const SizedBox.shrink(),
      ),
    ),
  );
  intents.value = 'dispatch';
  await tester.pump();
  expect(tester.takeException(), isA<StateError>());
});

testWidgets('ZfaReactionListener does not re-fire an unchanged intent', (
  tester,
) async {
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), null);
  var runs = 0;
  Widget app() => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaReactionListener(
      bus: bus,
      intents: intents,
      handler: (intent, context) async {
        runs++;
        return const Result<Object?, AppFailure>.ok(null);
      },
      child: const SizedBox.shrink(),
    ),
  );
  await tester.pumpWidget(app());
  intents.value = 'dispatch';
  await tester.pump();
  expect(runs, 1);
  await tester.pumpWidget(app());
  await tester.pump();
  expect(runs, 1);
});

testWidgets(
  'ZfaReactionListener dispatches with the updated context',
  (tester) async {
  final bus = ZfaReactionBus();
  final intents = ZfaSignal<Object?>(Object(), null);
  final seen = <ZfaContext>[];
  final first = ZfaContext.root();
  final second = ZfaContext.root();
  Future<Result<Object?, AppFailure>> handler(
    Object? intent,
    ZfaContext context,
  ) async {
    seen.add(context);
    return const Result<Object?, AppFailure>.ok(null);
  }

  Widget app(ZfaContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaReactionListener(
      bus: bus,
      intents: intents,
      handler: handler,
      context: context,
      child: const SizedBox.shrink(),
    ),
  );
  await tester.pumpWidget(app(first));
  intents.value = 'one';
  await tester.pump();
  expect(seen.single, same(first));
  // _onIntent reads widget.context live, so the next dispatch uses `second`
  // with or without the didUpdateWidget identity check (the _lastIntent
  // guard suppresses the recreated effect's immediate re-run): that check is
  // a churn guard, documented as defensive in the bridge emitter.
  await tester.pumpWidget(app(second));
  intents.value = 'two';
  await tester.pump();
  expect(seen.last, same(second));
  expect(seen, hasLength(2));
});
''',
  _ => '',
};
