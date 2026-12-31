/// The bridge test-library emitters of [flutterBridgeLibrary]: the
/// smoke test each bridge ships with, in a part of the same library
/// so it shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// The root widget test for [bridge] (issue #740), emitted into the
/// `zuraffa_flutter` package's own `test/` tree.
///
/// Every bridge gets a compile-level contract test naming it through the
/// package barrel, and the bridges with a Flutter-only constructor additionally
/// get a mount test that exercises their real behavior. The #2115 stub-only
/// bridges — including the durable-runtime ones (`ZfaStoreQueryBuilder` over a
/// store adapter, `ZfaAppLifecycleBridge` over a bootstrap) — run those mount
/// tests against minimal generated stubs (`_StubController`,
/// `_StubStoreAdapter`, `_TestEntity`, `_MyIntent`) that implement only the
/// kernel surface the bridge touches: a surface-limited stand-in, not a second
/// full definition of the kernel, so the behavioral assertions run in generated
/// code.
Library flutterBridgeTestLibrary(WidgetBridgeDescriptor bridge) {
  final widget = bridge.widgetClass;
  final smoke = _bridgeSmokeTest(widget);
  return _library(
    [
      Directive.import('package:flutter_test/flutter_test.dart'),
      if (_bridgeTestUsesWidgets(widget))
        Directive.import('package:flutter/widgets.dart'),
      if (widget == 'FlutterUncaughtErrorBridge')
        Directive.import('package:flutter/foundation.dart'),
      if (widget == 'ZuraffaAppRunner' ||
          widget == 'ZfaReactionListener' ||
          widget == 'ZfaTaskProgressBuilder' ||
          widget == 'ZfaSyncStatusBuilder' ||
          widget == 'ZfaStoreQueryBuilder')
        Directive.import(_dartAsync),
      if (widget == 'ZfaAppLifecycleBridge') Directive.import('dart:io'),
      if (widget == 'ZfaIntentShortcuts')
        Directive.import('package:flutter/services.dart'),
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
  'ZfaFlightRecorderTrigger',
  'ZfaScope',
  'ZfaFormField',
  'ZuraffaAppRunner',
  'ZfaMarketScope',
  'ZfaConnectivityBanner',
  'ZfaComputeBuilder',
  'ZfaReactionListener',
  'ZfaTaskProgressBuilder',
  'ZfaSyncStatusBuilder',
  'ControlledWidget',
  'ZfaAppLifecycleBridge',
  'ZfaAppVersionGate',
  'ZfaFeatureFlagBuilder',
  'ZfaIntentShortcuts',
  'ZfaPlatformMenuBar',
  'ZfaStoreQueryBuilder',
  'ZfaWindowScope',
}.contains(widget);

// --- Stubs for the remaining bridges (issue #2115) ---

/// A minimal [ZfaController] whose state signal the ControlledWidget mount
/// test writes to prove the widget rebuilds. `final` because `ZfaController`
/// is a base class and the stub is a leaf.
Class _stubController() => Class((c) {
  c.name = '_StubController';
  c.modifier = ClassModifier.final$;
  c.extend = _generic('ZfaController', [
    refer('Object'),
    refer('ZorphyIntentBase'),
    refer('Object'),
  ]);
  c.fields.add(
    Field((f) {
      f.name = '_state';
      f.type = _generic('ZfaSignal', [refer('Object')]);
      f.modifier = FieldModifier.final$;
      f.late = true;
    }),
  );
  c.constructors.add(
    Constructor((k) {
      k.body = Code('_state = ZfaSignal<Object>(this, 0);');
    }),
  );
  c.methods.addAll([
    Method((m) {
      m.name = 'state';
      m.type = MethodType.getter;
      m.returns = _generic('ZfaSignal', [refer('Object')]);
      m.body = Code('return _state;');
      m.annotations.add(refer('override'));
    }),
    _method(
      'dispatch',
      returns: _generic('Future', [
        _generic('Result', [refer('Object?'), refer('AppFailure')]),
      ]),
      required: [
        _param('intent', refer('ZorphyIntentBase')),
        _param('context', refer('ZfaContext')),
      ],
      body: Code('return const Ok<Object?, AppFailure>(null);'),
      async: true,
      override: true,
    ),
    _method('dispose', returns: refer('void'), body: Code(''), override: true),
  ]);
});

/// The recording controller the intent-shortcuts test dispatches through: it
/// keeps every dispatched intent so the test can assert the binding fired.
Class _stubControllerRecording() => Class((c) {
  c.name = '_StubController';
  c.modifier = ClassModifier.final$;
  c.extend = _generic('ZfaController', [
    refer('Object'),
    refer('ZorphyIntentBase'),
    refer('Object'),
  ]);
  c.fields.add(
    Field((f) {
      f.name = '_state';
      f.type = _generic('ZfaSignal', [refer('Object')]);
      f.modifier = FieldModifier.final$;
      f.late = true;
    }),
  );
  c.fields.add(
    Field((f) {
      f.name = 'dispatched';
      f.type = _generic('List', [refer('ZorphyIntentBase')]);
      f.assignment = Code('<ZorphyIntentBase>[]');
    }),
  );
  c.constructors.add(
    Constructor((k) {
      k.body = Code('_state = ZfaSignal<Object>(this, 0);');
    }),
  );
  c.methods.addAll([
    Method((m) {
      m.name = 'state';
      m.type = MethodType.getter;
      m.returns = _generic('ZfaSignal', [refer('Object')]);
      m.body = Code('return _state;');
      m.annotations.add(refer('override'));
    }),
    _method(
      'dispatch',
      returns: _generic('Future', [
        _generic('Result', [refer('Object?'), refer('AppFailure')]),
      ]),
      required: [
        _param('intent', refer('ZorphyIntentBase')),
        _param('context', refer('ZfaContext')),
      ],
      body: Code(
        'dispatched.add(intent);\n'
        '    return const Ok<Object?, AppFailure>(null);',
      ),
      async: true,
      override: true,
    ),
    _method('dispose', returns: refer('void'), body: Code(''), override: true),
  ]);
});

/// A concrete intent the shortcuts test dispatches; `ZorphyIntentBase` is an
/// interface class, so the stub implements it rather than extending it.
Class _myIntent() => Class((c) {
  c.name = '_MyIntent';
  c.implements.add(refer('ZorphyIntentBase'));
  c.constructors.add(
    Constructor((k) {
      k.constant = true;
    }),
  );
});

/// The entity stand-in the store adapter is parameterized with; the query
/// builder never touches its members.
Class _storeTestEntity() => Class((c) {
  c.name = '_TestEntity';
  c.modifier = ClassModifier.final$;
  c.implements.add(_generic('ZorphyEntityBase', [_nullable(refer('Object'))]));
  c.constructors.add(
    Constructor((k) {
      k.constant = true;
    }),
  );
  c.methods.add(_missingMember());
});

/// A [ZfaStoreAdapter] whose watch stream the test drives: ready on `add`,
/// failed on `addError`; every other member is never called.
Class _stubStoreAdapter() => Class((c) {
  c.name = '_StubStoreAdapter';
  c.modifier = ClassModifier.final$;
  c.implements.add(_generic('ZfaStoreAdapter', [refer('_TestEntity')]));
  c.fields.add(
    Field((f) {
      f.name = '_controller';
      f.type = _generic('StreamController', [
        _generic('List', [refer('_TestEntity')]),
      ]);
      f.modifier = FieldModifier.final$;
    }),
  );
  c.constructors.add(
    Constructor((k) {
      k.requiredParameters.add(
        Parameter((p) {
          p.name = '_controller';
          p.toThis = true;
        }),
      );
    }),
  );
  c.methods.addAll([
    _method(
      'watch',
      returns: _generic('Stream', [
        _generic('List', [refer('_TestEntity')]),
      ]),
      named: [
        _namedParam(
          'where',
          _nullable(_generic('ZorphyFilter', [refer('_TestEntity')])),
          required: false,
        ),
      ],
      body: Code('return _controller.stream;'),
      override: true,
    ),
    _missingMember(),
  ]);
});

/// The top-level fakes the refresh-ownership widget tests mount with: Dart has
/// no local classes, so they are emitted beside `main`, never inside it.
List<Class> _bridgeTestSupport(String widget) => switch (widget) {
  'ZuraffaAppRunner' => [_recordingXrayRegistrar()],
  'ZfaTaskProgressBuilder' => [_stallingTaskStorage()],
  'ZfaSyncStatusBuilder' => [
    _testEntity(),
    _testCodec(),
    _stallingOutboxStorage(),
  ],
  'ControlledWidget' => [_stubController()],
  'ZfaIntentShortcuts' => [_stubControllerRecording(), _myIntent()],
  'ZfaStoreQueryBuilder' => [_storeTestEntity(), _stubStoreAdapter()],
  _ => const [],
};

/// A [ZfaXrayUiRegistrar] recording the runner's attach/detach calls.
Class _recordingXrayRegistrar() => Class((c) {
  c.name = '_RecordingXrayRegistrar';
  c.modifier = ClassModifier.final$;
  c.implements.add(refer('ZfaXrayUiRegistrar'));
  c.fields.addAll([_counterField('attaches'), _counterField('detaches')]);
  c.methods.addAll([
    _counterMethod('attach', 'attaches'),
    _counterMethod('detach', 'detaches'),
  ]);
});

/// `int <name> = 0;` — one recorded call count.
Field _counterField(String name) => Field((f) {
  f.name = name;
  f.type = refer('int');
  f.assignment = Code('0');
});

/// A [method] override counting itself into [counter].
Method _counterMethod(String method, String counter) => Method((m) {
  m.name = method;
  m.annotations.add(refer('override'));
  m.returns = refer('void');
  m.body = Code('$counter++;');
});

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

/// The `ZfaComputeBuilder` mount suites: rerun on input change, on a work
/// closure change, and never on identical work.
const String _computeBuilderSmokeTest = '''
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
''';
