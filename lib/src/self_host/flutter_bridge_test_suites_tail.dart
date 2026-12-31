part of 'flutter_bridges.dart';

/// The mount-test suites for the later bridges, kept in a part of
/// [flutterBridgeLibrary] so every suite shares the one code_builder helpers.
String _bridgeSmokeTestTail(String widget) => switch (widget) {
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

/// `ZfaTaskProgressBuilder`: polls incomplete durable tasks into a progress
/// view.
///
/// Binds `ZfaTaskStorage.listIncompleteTasks` (issue #740) on a timer, so a
/// progress panel follows the task store without a stream the kernel does not
/// expose. The timer is cancelled on unmount and restarted when the storage or
/// interval changes.
Library _taskProgressBuilder() {
  const widget = 'ZfaTaskProgressBuilder';
  const state = '_ZfaTaskProgressBuilderState';
  const progress = 'ZfaTaskProgress';
  final widgetType = _type(widget);
  final slice = _zfa('AsyncSlice', [_type(progress)]);

  return _library(
    [_dartAsyncImport, _flutterImport, _zuraffaImport],
    [
      _class(
        progress,
        modifier: ClassModifier.final$,
        docs: [
          '/// The derived progress of the durable tasks still in flight.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.add(_namedToThis('records'));
            c.optionalParameters.add(_namedToThis('nowMillis'));
          }),
        ],
        fields: [
          _field('records', _type('List', [_zfa('ZfaTaskRecord')])),
          _field('nowMillis', refer('int')),
        ],
        methods: [
          _getter('total', refer('int'), Code('return records.length;')),
          _getter(
            'running',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.running).length;',
            ),
          ),
          _getter(
            'waiting',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.waiting).length;',
            ),
          ),
          _getter(
            'due',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.waiting && '
              'record.nextAttemptAtMillis != null && '
              'record.nextAttemptAtMillis! <= nowMillis).length;',
            ),
          ),
          _getter(
            'fraction',
            refer('double'),
            Code('return total == 0 ? 0 : (total - waiting) / total;'),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Polls [storage] every [interval] and hands [builder] the',
          '/// [AsyncSlice] of the derived [$progress].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('storage'),
              _namedToThis('builder'),
              _namedDefault('interval', Code('const Duration(seconds: 2)')),
              _namedDefault('clock', Code('const ZfaSystemClock()')),
            ]);
          }),
        ],
        fields: [
          _field('storage', _zfa('ZfaTaskStorage')),
          _field('interval', _type('Duration')),
          _field('clock', _zfa('ZfaClock')),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), slice]),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        fields: [
          _field('_timer', _nullable(_type('Timer')), finalField: false),
          _field(
            '_refreshingGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_queuedGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_generation',
            refer('int'),
            assignment: Code('0'),
            finalField: false,
          ),
          _field(
            '_slice',
            slice,
            assignment: Code('const AsyncSliceLoading()'),
            finalField: false,
          ),
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('''
super.initState();
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
unawaited(_refresh());
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
if (identical(oldWidget.storage, widget.storage) &&
    identical(oldWidget.clock, widget.clock) &&
    oldWidget.interval == widget.interval) {
  return;
}
_generation++;
_timer?.cancel();
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
unawaited(_refresh());
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_timer?.cancel();
_timer = null;
_generation++;
super.dispose();
'''),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
final generation = _generation;
if (_refreshingGeneration == generation) {
  _queuedGeneration = generation;
  return;
}
_refreshingGeneration = generation;
_queuedGeneration = null;
try {
  final records = await widget.storage.listIncompleteTasks();
  if (!mounted || generation != _generation) {
    return;
  }
  final current = _slice;
  if (current is AsyncSliceReady<ZfaTaskProgress> &&
      _sameRecords(current.data.records, records)) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.ready(
      data: $progress(
        records: records,
        nowMillis: widget.clock.nowMillis,
      ),
      isRefreshing: false,
    );
  });
} on Object catch (error, stack) {
  if (!mounted || generation != _generation) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));
  });
} finally {
  if (_refreshingGeneration == generation) {
    _refreshingGeneration = null;
    if (_queuedGeneration == generation && mounted) {
      _queuedGeneration = null;
      unawaited(_refresh());
    }
  }
}
'''),
          ),
          _method(
            '_sameRecords',
            returns: refer('bool'),
            types: [refer('T')],
            required: [
              _param('a', _type('List', [refer('T')])),
              _param('b', _type('List', [refer('T')])),
            ],
            body: Code('''
if (identical(a, b)) {
  return true;
}
if (a.length != b.length) {
  return false;
}
for (var index = 0; index < a.length; index++) {
  if (a[index] != b[index]) {
    return false;
  }
}
return true;
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _slice);'),
          ),
        ],
      ),
    ],
  );
}

String _connectivityBannerSmokeTest() => '''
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
''';
