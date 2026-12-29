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
