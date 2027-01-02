part of 'zuraffa_package_emitter.dart';

/// The durable kill/resume assertions of the emitted smoke test (issue #377),
/// as the body of `main()` after the facade probes.
///
/// Every wait is simulated: the recovery sweep runs under a
/// `ZfaVirtualClock`, advanced explicitly past the dead owner's lease, so no
/// test reads the wall clock, sleeps, or touches the network. The kill is a
/// fault injected through a [_kDurableSupport] storage double, the resume
/// goes through `ZfaTaskRegistry` / `resumeAll` (the real recovery path), and
/// the assertions read the journal back (`loadCheckpoints`), not just the
/// returned value.
const String _kDurableTests = r'''
  test(
    'a durable task killed mid-phase resumes from the journal and completes exactly once',
    () async {
      final executed = <String>[];
      final compensated = <String>[];
      final storage = _KillOnceStorage(InMemoryTaskStorage(), killAt: 'commit');
      final registry = ZfaTaskRegistry()
        ..register<Object?, Object?>(
          taskName: 'smoke_durable',
          decodeInitialInput: (wire) => wire['n'],
          buildTask: (input) => _task(
            input: input,
            executed: executed,
            compensated: compensated,
          ),
        );
      final clock = ZfaVirtualClock(0);
      final taskId = _task(executed: executed, compensated: compensated).taskId;

      final firstRun = await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-a',
      ).runOrResume(
        _task(executed: executed, compensated: compensated),
        ZfaContext.root(clock: clock),
      );
      expect(firstRun.isErr, isTrue);

      // The kill left the journal intact: `reserve` committed, `commit` never ran.
      expect((await storage.loadTask(taskId))!.status, ZfaTaskStatus.running);
      final journal = await storage.loadCheckpoints(taskId);
      expect(journal.single.phaseName, 'reserve');
      expect(journal.single.status, ZfaCheckpointStatus.committed);
      expect(executed, <String>['reserve']);

      // A new process waits out the dead owner's lease and recovers the record.
      clock.advance(const Duration(minutes: 1));
      final recovered = (await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-b',
      ).resumeAll(ZfaContext.root(clock: clock))).single;
      expect(recovered.status, ZfaTaskStatus.completed);
      expect(recovered.result.valueOrNull, 8);
      expect(
        executed,
        <String>['reserve', 'commit'],
        reason: 'the committed phase is replayed from the journal, not re-run',
      );

      // Completing is exactly once: another sweep finds no incomplete work and
      // re-runs no phase.
      final replay = await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-c',
      ).resumeAll(ZfaContext.root(clock: clock));
      expect(replay, isEmpty);
      expect(executed, <String>['reserve', 'commit']);
      expect(compensated, isEmpty);
    },
  );

  test('a failing phase compensates its committed predecessor', () async {
    final executed = <String>[];
    final compensated = <String>[];
    final storage = InMemoryTaskStorage();
    final task = _task(
      executed: executed,
      compensated: compensated,
      commitFails: true,
    );

    final outcome = await ZfaTaskRunner(
      storage: storage,
      ownerId: 'lane-a',
    ).runOrResume(task, ZfaContext.root(clock: ZfaVirtualClock(0)));

    expect(outcome.isErr, isTrue);
    expect(compensated, <String>['reserve']);
    final journal = await storage.loadCheckpoints(task.taskId);
    expect(
      journal.firstWhere((entry) => entry.phaseName == 'reserve').status,
      ZfaCheckpointStatus.compensated,
    );
    expect((await storage.loadTask(task.taskId))!.status, ZfaTaskStatus.failed);
  });

  test('a retryable failure resumes only the failed phase', () async {
    final executed = <String>[];
    final storage = InMemoryTaskStorage();
    final registry = ZfaTaskRegistry()
      ..register<Object?, Object?>(
        taskName: 'smoke_retry',
        decodeInitialInput: (wire) => wire['n'],
        buildTask: (input) => _retryTask(input: input, executed: executed),
      );
    final clock = ZfaVirtualClock(0);
    final task = _retryTask(executed: executed);

    final first = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-a',
    ).runOrResume(task, ZfaContext.root(clock: clock));

    // The retryable failure parked the task for a retry instead of
    // compensating the committed phase.
    expect(first.isErr, isTrue);
    expect(executed, <String>['fetch', 'parse']);
    expect(
      (await storage.loadTask(task.taskId))!.status,
      ZfaTaskStatus.waiting,
    );

    // Nothing is due before the backoff elapses.
    final early = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-b',
    ).resumeDue(ZfaContext.root(clock: clock));
    expect(early, isEmpty);
    expect(executed, <String>['fetch', 'parse']);

    clock.advance(const Duration(seconds: 1));
    final resumed = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-b',
    ).resumeDue(ZfaContext.root(clock: clock));

    expect(resumed.single.status, ZfaTaskStatus.completed);
    expect(
      executed,
      <String>['fetch', 'parse', 'parse'],
      reason: 'the retry re-runs the failed phase only, never the committed '
          'fetch',
    );
  });

  test('the durable proof is deterministic under a virtual clock', () async {
    final clock = ZfaVirtualClock(7);
    Future<Object?> run() => ZfaTaskRunner(
      storage: InMemoryTaskStorage(),
      ownerId: 'lane-a',
    )
        .runOrResume(
          _task(executed: <String>[], compensated: <String>[]),
          ZfaContext.root(clock: clock),
        )
        .then((result) => result.valueOrNull);

    expect(await run(), await run());
    expect(await run(), 8);
    expect(clock.elapsed, Duration.zero, reason: 'nothing ever moves real time');
  });
''';

/// The dev.73+ kill-resume assertion: the runner returns a typed, non-retryable
/// `UnexpectedFailure` Err instead of throwing the `StateError` the injected
/// kill throws, so the emitted test awaits the result and asserts the Err.
const String _kKillResumeAssertionModern =
    r'''      final killed = await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-a',
      ).runOrResume(
        _task(executed: executed, compensated: compensated),
        ZfaContext.root(clock: clock),
      );
      expect(killed.isErr, isTrue);
      expect(
        killed.errorOrNull,
        isA<UnexpectedFailure>(),
        reason:
            'dev.73+ wraps the injected checkpoint kill in a typed, '
            'non-retryable failure instead of letting the StateError escape',
      );
      expect(
        killed.errorOrNull!.message,
        contains('simulated process kill'),
        reason: 'the typed failure carries the injected kill message',
      );''';

/// The pre-dev.73 kill-resume assertion: the public runner let the boundary
/// throw escape, so the kill surfaced as a `StateError`. Byte-identical to the
/// assertion inside [_kDurableTests] that the dev.73+ replacement swaps in.
// WORKAROUND(release-82-format-drift): https://github.com/arrrrny/zuraffa_codegen/issues/2788 — .workarounds/release-82-format-drift/workaround.md
const String _kKillResumeAssertionLegacy =
    r'''      final firstRun = await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-a',
      ).runOrResume(
        _task(executed: executed, compensated: compensated),
        ZfaContext.root(clock: clock),
      );
      expect(firstRun.isErr, isTrue);''';

/// The durable fixtures [_kDurableTests] keeps outside `main()`: the
/// fault-injecting storage double and the two-phase task builder.
///
/// `_KillOnceStorage` throws on the FIRST pending checkpoint write for
/// `killAt` instead of landing it: that is exactly the state a process crash
/// leaves behind (the previous phase's committed checkpoint is on disk, the
/// next phase has not run), and unlike a phase that returns an error it is
/// not caught by the runner's compensation path.
const String _kDurableSupport = r'''
/// A [ZfaTaskStorage] that simulates a process kill at the write-ahead
/// boundary: the first pending checkpoint write for [killAt] throws instead of
/// landing, so the journal keeps exactly the phases that committed before the
/// crash.
final class _KillOnceStorage implements ZfaTaskStorage {
  _KillOnceStorage(this._inner, {required this.killAt});

  final ZfaTaskStorage _inner;
  final String killAt;
  bool _armed = true;

  @override
  Future<void> upsertTask(ZfaTaskRecord record) => _inner.upsertTask(record);

  @override
  Future<ZfaTaskRecord?> loadTask(String taskId) => _inner.loadTask(taskId);

  @override
  Future<bool> tryAcquire(ZfaTaskRecord candidate, {required int nowMillis}) =>
      _inner.tryAcquire(candidate, nowMillis: nowMillis);

  @override
  Future<bool> renewLease({
    required String taskId,
    required String ownerId,
    required int newLeaseExpiresAtMillis,
  }) => _inner.renewLease(
    taskId: taskId,
    ownerId: ownerId,
    newLeaseExpiresAtMillis: newLeaseExpiresAtMillis,
  );

  @override
  Future<bool> updateTaskStatus(
    String taskId,
    ZfaTaskStatus status, {
    required String ownerId,
  }) => _inner.updateTaskStatus(taskId, status, ownerId: ownerId);

  @override
  Future<List<ZfaTaskRecord>> listIncompleteTasks() =>
      _inner.listIncompleteTasks();

  @override
  Future<List<ZfaTaskRecord>> listDueTasks(int nowMillis) =>
      _inner.listDueTasks(nowMillis);

  @override
  Future<bool> recordAttempt({
    required String taskId,
    required String ownerId,
    required int attemptCount,
    required int? nextAttemptAtMillis,
    required Map<String, Object?> lastFailure,
    required int updatedAtMillis,
  }) => _inner.recordAttempt(
    taskId: taskId,
    ownerId: ownerId,
    attemptCount: attemptCount,
    nextAttemptAtMillis: nextAttemptAtMillis,
    lastFailure: lastFailure,
    updatedAtMillis: updatedAtMillis,
  );

  @override
  Future<bool> saveCheckpoint(
    ZfaTaskCheckpoint checkpoint, {
    required String ownerId,
  }) async {
    if (_armed &&
        checkpoint.phaseName == killAt &&
        checkpoint.status == ZfaCheckpointStatus.pending) {
      _armed = false;
      throw StateError('simulated process kill before phase $killAt');
    }
    return _inner.saveCheckpoint(checkpoint, ownerId: ownerId);
  }

  @override
  Future<List<ZfaTaskCheckpoint>> loadCheckpoints(String taskId) =>
      _inner.loadCheckpoints(taskId);

  @override
  Future<void> compactCompletedBefore(int maxRetainedCompleted) =>
      _inner.compactCompletedBefore(maxRetainedCompleted);
}

/// One durable task: `reserve` commits a value, `commit` derives the final
/// answer from it. Both phase bodies record their execution, and `reserve`
/// declares a compensation that records its own run.
ZfaTask<Object?, Object?> _task({
  Object? input = 3,
  required List<String> executed,
  required List<String> compensated,
  bool commitFails = false,
}) => ZfaTask<Object?, Object?>(
  name: 'smoke_durable',
  version: 1,
  input: input,
  extractIdentity: (value) => <String, Object?>{'n': value},
  encodeInitialInput: (value) => <String, Object?>{'n': value},
  decodeFinalOutput: (wire) => wire['n'],
  phases: <ZfaTaskPhase<Object?, Object?>>[
    ZfaTaskPhase<Object?, Object?>(
      name: 'reserve',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('reserve');
        return Result<Object?, AppFailure>.ok((value! as int) + 1);
      },
      compensate: (value, runtime) async {
        compensated.add('reserve');
        return const Result<void, AppFailure>.ok(null);
      },
    ),
    ZfaTaskPhase<Object?, Object?>(
      name: 'commit',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('commit');
        if (commitFails) {
          return Result<Object?, AppFailure>.err(
            AppFailure.policyDenied(message: 'commit refused by the test double'),
          );
        }
        return Result<Object?, AppFailure>.ok((value! as int) * 2);
      },
    ),
  ],
);

/// One retrying durable task: `fetch` commits a value, `parse` fails its
/// first attempt with a retryable failure and succeeds on the retry.
///
/// The shared [executed] log is both the assertion surface and the attempt
/// counter: a task rebuilt by the registry on resume starts a fresh closure,
/// so the phase reads how many times it already ran from the log, never from
/// a captured counter that a resume would reset.
ZfaTask<Object?, Object?> _retryTask({
  Object? input = 4,
  required List<String> executed,
}) => ZfaTask<Object?, Object?>(
  name: 'smoke_retry',
  version: 1,
  input: input,
  extractIdentity: (value) => <String, Object?>{'n': value},
  encodeInitialInput: (value) => <String, Object?>{'n': value},
  decodeFinalOutput: (wire) => wire['n'],
  retryPolicy: ZfaTaskRetryPolicy.linear(
    maxAttempts: 2,
    retryBackoff: const Duration(seconds: 1),
  ),
  phases: <ZfaTaskPhase<Object?, Object?>>[
    ZfaTaskPhase<Object?, Object?>(
      name: 'fetch',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('fetch');
        return Result<Object?, AppFailure>.ok((value! as int) + 1);
      },
    ),
    ZfaTaskPhase<Object?, Object?>(
      name: 'parse',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        final attempt = executed.where((step) => step == 'parse').length + 1;
        executed.add('parse');
        if (attempt == 1) {
          return Result<Object?, AppFailure>.err(
            AppFailure.network(message: 'transient network failure'),
          );
        }
        return Result<Object?, AppFailure>.ok((value! as int) * 2);
      },
    ),
  ],
);
''';
