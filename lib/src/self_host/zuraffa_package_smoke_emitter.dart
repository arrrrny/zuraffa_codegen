part of 'zuraffa_package_emitter.dart';

/// One compiling assertion per probe-able capability provider, so the
/// emitted smoke test exercises only symbols the emitted facade declares.
///
/// A provider is absent when its constructor needs a caller-supplied value
/// (`VirtualClockProvider(nowMs)`, `SeededRandomIdProvider(seed)`,
/// `PersistedSessionProvider(tokens)`) and its no-arg sibling carries the
/// capability's probe instead; an absent provider is still emitted, just not
/// asserted.
const Map<CapabilityProvider, String> _kProviderProbes =
    <CapabilityProvider, String>{
      CapabilityProvider.systemClock:
          'expect(const SystemClockProvider().now(), isA<DateTime>());',
      CapabilityProvider.uuidRandomId:
          'expect(const UuidRandomIdProvider().nextId(), isA<String>());',
      CapabilityProvider.sha256CryptoHash:
          'expect(const Sha256CryptoHashProvider().sha256(<int>[1, 2, 3]), '
          'isA<String>());',
      CapabilityProvider.mapI18n:
          "expect(MapI18nProvider(<String, String>{'k': 'v'}).t('k'), 'v');",
      CapabilityProvider.inMemorySession:
          "expect(InMemorySessionProvider().read('k'), isNull);",
      CapabilityProvider.processIdempotencyOwner:
          'expect(ProcessIdempotencyOwnerProvider().ownerId, isNotEmpty);\n'
          'expect(\n'
          '  ProcessIdempotencyOwnerProvider.resolveBootId(\n'
          '    isLinux: false,\n'
          '    isMacOS: true,\n'
          '    sysctl: (executable, arguments) {\n'
          "      expect(executable, 'sysctl');\n"
          "      expect(arguments, <String>['-n', 'kern.bootsessionuuid']);\n"
          "      return 'mac-boot';\n"
          '    },\n'
          '  ),\n'
          "  'mac-boot',\n"
          ');',
      CapabilityProvider.inMemoryKeyValueStore:
          "expect(InMemoryKeyValueStoreProvider().watch('k'), "
          'isA<ZfaSignal<Object?>>());',
    };

/// The emitted smoke test of [ZuraffaPackageEmitter].
extension ZuraffaPackageSmokeTestEmitter on ZuraffaPackageEmitter {
  /// The emitted `test/smoke_test.dart`: passing tests that import the facade
  /// barrel, so the package's own `dart test` is green (issue #128). It asserts
  /// the curated core surface (`ZfaContext.root()`) and exercises one real
  /// emitted symbol per probe-able [providers] entry ([_kProviderProbes]), so
  /// the test proves the facade surface the axis factories compose rather than
  /// core alone — and never names a provider the manifest did not emit. The
  /// probe set is empty unless the capability axis is part of [axes]: a probe
  /// names a symbol only that axis emits (issue #201).
  ///
  /// On top of the probes it carries the durable acceptance (issue #377): one
  /// durable task runs end-to-end against an in-memory task journal, is killed
  /// at a fault-injected checkpoint write, is resumed by a new owner from the
  /// journal, and completes exactly once; a second task asserts a committed
  /// phase's compensation ran. It is deterministic by construction
  /// ([_kDurableTests] runs under `ZfaVirtualClock`) and names the durable
  /// runtime surface plus the facade's curated re-exports. On kernels where the
  /// clock is testing-only it also requires the testing axis; dev.53's runtime
  /// re-export removes that requirement.
  String _smokeTest(
    Manifest manifest,
    Set<SelfHostAxis> axes,
    List<CapabilityProvider> providers,
  ) {
    final probes = axes.contains(SelfHostAxis.capability)
        ? providers
              .map((provider) => _kProviderProbes[provider])
              .nonNulls
              .toList(growable: false)
        : const <String>[];
    // Between dev.34 and dev.52 the clock is reachable only through
    // `package:zuraffa_testing.dart`, which the testing axis emits. Dev.53
    // re-exported it from the runtime barrel (kernel #421), so the durable
    // acceptance needs no testing axis on that surface.
    final clockInTesting = !virtualClockLivesInRuntime(manifest.coreVersion);
    final hasTestingAxis = axes.contains(SelfHostAxis.testing);
    final emitDurableAcceptance = !clockInTesting || hasTestingAxis;
    // The kill-resume assertion follows the target kernel's runtime conversion:
    // dev.73+ returns a typed AppFailure Err, older kernels propagate the
    // StateError (issue #2743).
    final typedRuntime =
        Version.parse(manifest.coreVersion) >= Version.parse('8.0.0-dev.73');
    final durableAcceptance = typedRuntime
        ? _kDurableTests.replaceFirst(
            _kKillResumeAssertionLegacy,
            _kKillResumeAssertionModern,
          )
        : _kDurableTests;

    final lines = <String>[
      _header(manifest.coreVersion),
      '',
      "import 'package:test/test.dart';",
      // The facade barrel re-exports the full kernel runtime and durable
      // barrels (#553), so importing them here too is an `unnecessary_import`
      // under `--fatal-infos`.
      "import '${SpecUrls.zuraffa}';",
      // Testing symbols come through the facade's own testing barrel, never a
      // direct `package:zuraffa_core/testing.dart` import: a Layer 3 consumer
      // sees one facade surface, and the direct kernel import is what the
      // facade exists to hide (zuraffa_codegen#619).
      if (clockInTesting && hasTestingAxis)
        "import 'package:zuraffa/zuraffa_testing.dart';",
      '',
      'void main() {',
      "  test('the facade exposes the curated core surface', () {",
      '    expect(ZfaContext.root(), isA<ZfaContext>());',
      '  });',
      if (probes.isNotEmpty) ...[
        '',
        "  test('the facade wires the emitted axis providers', () {",
        for (final probe in probes) '    $probe',
        '  });',
      ],
      if (emitDurableAcceptance) ...[
        durableAcceptance,
        '}',
        _kDurableSupport,
      ] else
        '}',
      '',
    ];
    return lines.join('\n');
  }
}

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

      await expectLater(
        ZfaTaskRunner(storage: storage, registry: registry, ownerId: 'lane-a')
            .runOrResume(
              _task(executed: executed, compensated: compensated),
              ZfaContext.root(clock: clock),
            ),
        throwsA(isA<StateError>()),
      );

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
const String _kKillResumeAssertionLegacy = r'''      await expectLater(
        ZfaTaskRunner(storage: storage, registry: registry, ownerId: 'lane-a')
            .runOrResume(
              _task(executed: executed, compensated: compensated),
              ZfaContext.root(clock: clock),
            ),
        throwsA(isA<StateError>()),
      );''';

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
