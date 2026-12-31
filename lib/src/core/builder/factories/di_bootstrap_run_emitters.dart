part of 'di_bootstrap_factory.dart';

extension _DiBootstrapRunEmitters on DiBootstrapFactory {
  /// The emitted `run` body, one statement per entry.
  ///
  /// Kept as short plain fragments — no raw strings, no nested quotes — and
  /// emitted interpolation is avoided by string concatenation, so the
  /// emitting source stays trivially parseable.
  ///
  /// The order is the contract: storage, registries, use-case registration,
  /// WAL recovery, hydration, bounded resume, sync/cache wiring, report.
  /// Every failure path throws a typed [AppFailure] inside the second `try`,
  /// whose `catch` releases the storage lock and answers `Err`; the first
  /// `try` does the same for the storage-open switch.
  List<String> _runBody(
    DiBootstrapSpec spec,
    String coreVersion, {
    bool extractRecovery = false,
    bool positionalOwnedStore = false,
  }) {
    final hasModuleContract = kernelShipsModuleContract(coreVersion);
    return <String>[
      'final effectiveContext = context?.call() ?? ZfaContext.root();',
      // Time is read from the context clock, never a Stopwatch: a proof passes
      // a ZfaVirtualClock and recovery becomes deterministic (#493).
      'final startedAt = effectiveContext.clock.now;',
      'final sortedModules = _sortModules(modules);',
      'if (sortedModules.isErr) {',
      '  return Err<${spec.className}, AppFailure>(sortedModules.errorOrNull!);',
      '}',
      'final orderedModules = sortedModules.valueOrNull!;',
      'final registry = ZfaTypeRegistry();',
      'for (final descriptor in descriptors) {',
      '  registry.register(descriptor);',
      '}',
      // Phase 1 (pre-store): a module registers its descriptors before the
      // store exists, so a recovered record's type is already known. A
      // registerDescriptors that throws is a typed Err, never a raw throw
      // out of run (issue #2227).
      'try {',
      '  for (final module in orderedModules) {',
      '    module.registerDescriptors(registry);',
      '  }',
      '} on Object catch (error, stackTrace) {',
      '  return Err<${spec.className}, AppFailure>(',
      '    AppFailure.from(error, stackTrace),',
      '  );',
      '}',
      // Phase 2 exists only in the kernel's contract (8.0.0-dev.34+, zuraffa_core
      // #291). A bootstrap emitted for an older kernel declares its own two-phase
      // module type, which has no `configure` to drive.
      if (hasModuleContract) ...[
        // Phase 2 (pre-store): a module contributes store adapters, failure
        // classifiers and reaction registrars before the store is constructed, so
        // hydration loads through the adapter the module registered, raw errors
        // normalize through the composed host classifier chain, and its
        // reactions are on the bus.
        'final moduleBuilder = ZfaBootstrapBuilder();',
        'try {',
        '  for (final module in orderedModules) {',
        '    module.configure(moduleBuilder);',
        '  }',
        '} on Object catch (error, stackTrace) {',
        '  return Err<${spec.className}, AppFailure>(',
        '    AppFailure.from(error, stackTrace),',
        '  );',
        '}',
        'final ZfaFailureClassifier<AppFailure>? failureClassifier =',
        '    moduleBuilder.failureClassifiers.isEmpty',
        '        ? null',
        '        : ZfaChainedFailureClassifier<AppFailure>(',
        '            moduleBuilder.failureClassifiers',
        '                .map(',
        '                  (classifier) => ZfaCallbackFailureClassifier<AppFailure>(',
        '                    (error, stackTrace) =>',
        '                        classifier(error, stackTrace ?? StackTrace.empty),',
        '                  ),',
        '                )',
        '                .toList(growable: false),',
        '          );',
      ],
      'late final ZfaTaskStorage taskStorage;',
      'late final ZfaIdempotencyStorage idempotencyStorage;',
      'late final ZfaJournalStorage journalStorage;',
      'late final ZfaOutboxStorage outboxStorage;',
      'Future<void> Function() closeStorage = () async {};',
      'try {',
      '  switch (persistence) {',
      if (spec.emitsJsonlStorage)
        '    case FileWalPersistenceDescriptor(:final directoryPath, :final schemaVersion):'
      else
        '    case FileWalPersistenceDescriptor():',
      if (spec.emitsJsonlStorage) ...<String>[
        '      if (schemaVersion != 1) {',
        '        throw AppFailure.policyDenied(',
        "            message: 'FileWalPersistenceDescriptor.schemaVersion is not "
            'forwarded by the jsonl facade --> fix: use the default schemaVersion '
            "(1) or select a persistence backend that forwards it.',",
        "            code: 'bootstrap.persistence_schema_version',",
        '        );',
        '      }',
        "      final jsonlFile = File('\$directoryPath/zuraffa_durable.jsonl');",
        '      final jsonlStorage = await JsonlDurableStorage.open(jsonlFile);',
        '      taskStorage = jsonlStorage;',
        '      idempotencyStorage = jsonlStorage;',
        '      journalStorage = jsonlStorage;',
        '      outboxStorage = jsonlStorage;',
        '      closeStorage = jsonlStorage.close;',
      ] else ...<String>[
        '      throw AppFailure.storage(',
        "        message: 'FileWalPersistenceDescriptor does not support "
            'single-owner durable storage in this facade '
            "--> fix: select the file_wal persistence backend.',",
        "        code: 'storage.unsupported_backend',",
        '      );',
      ],
      if (spec.emitsSqliteStorage)
        '    case SqlitePersistenceDescriptor(:final tasksTable, :final checkpointsTable, :final idempotencyTable, :final journalTable, :final outboxTable):'
      else
        '    case SqlitePersistenceDescriptor():',
      if (spec.emitsSqliteStorage) ...<String>[
        '      if (tasksTable != \'zfa_tasks\' || checkpointsTable != \'zfa_task_checkpoints\' || idempotencyTable != \'zfa_idempotency\' || journalTable != \'zfa_wal_journal\' || outboxTable != \'zfa_sync_outbox\') {',
        '        throw AppFailure.policyDenied(',
        '            message: \'SqlitePersistenceDescriptor carries custom table names, which this facade does not forward --> fix: use the default table names (zfa_tasks, zfa_task_checkpoints, zfa_idempotency, zfa_wal_journal, zfa_sync_outbox) or select a persistence backend that forwards them.\',',
        '            code: \'bootstrap.persistence_table_names\',',
        '        );',
        '      }',
        '      final dbFile = File(sqliteDatabasePath);',
        '      final sqliteStorage = await SqliteDurableStorage.open(',
        '        dbFile,',
        '        database: sqliteDatabase,',
        '      );',
        '      taskStorage = sqliteStorage;',
        '      idempotencyStorage = sqliteStorage;',
        '      journalStorage = sqliteStorage;',
        '      outboxStorage = sqliteStorage;',
        '      closeStorage = sqliteStorage.close;',
      ] else ...<String>[
        '      throw AppFailure.storage(',
        "        message: 'SqlitePersistenceDescriptor does not support "
            'single-owner durable storage in this facade '
            "--> fix: select the sqlite persistence backend.',",
        "        code: 'storage.unsupported_backend',",
        '      );',
      ],
      '    case InMemoryPersistenceDescriptor():',
      '      taskStorage = InMemoryTaskStorage();',
      '      idempotencyStorage = InMemoryIdempotencyStorage();',
      '      journalStorage = InMemoryJournalStorage();',
      '      outboxStorage = InMemoryOutboxStorage();',
      '  }',
      '} on Object catch (error, stackTrace) {',
      '  await closeStorage();',
      '  return Err<${spec.className}, AppFailure>(',
      if (hasModuleContract)
        '    AppFailure.from(error, stackTrace, failureClassifier),'
      else
        '    AppFailure.from(error, stackTrace),',
      '  );',
      '}',
      'final startedModules = <ZfaModule>[];',
      // Declared beside `startedModules`: the outer failure catch must dispose
      // every adapter hydrated before the failure, exactly like the module
      // teardown, and a list declared inside the `try` is out of its scope.
      'final hydratedAdapters = <ZfaStoreAdapter>[];',
      // Declared beside `hydratedAdapters` for the same reason: a runner the
      // `try` constructed must be disposed by the outer failure catch, and a
      // local declared inside the `try` is out of its scope (zuraffa#2540
      // finding 3).
      'ZfaTaskRunner? taskRunnerForTeardown;',
      // Declared beside the teardown handles for the same reason: the module
      // schedules are armed before the remaining startup steps (the host
      // registration hook, the completeness check, recovery, the resume
      // sweep) can throw, and no bootstrap is constructed on that path whose
      // dispose could release them (zuraffa#2574).
      if (hasModuleContract && kernelShipsModuleRegistrations(coreVersion))
        'var moduleSchedulesRegistered = false;',
      // issue #2227: declared before the main try, like the teardown handles
      // above, so the OUTER failure catch (outside the try) can release the
      // bootstrap-owned store; a local declared inside the try would be out
      // of the catch's scope.
      '  final bootstrapStore = singletons is EagerSingletonPolicy && store == null',
      '      ? ZfaStore(registry: registry)',
      '      : null;',
      'try {',
      ..._runtimeWiringStatements(),
      ..._durableUseCaseStatements(spec),
      ..._supervisedIntentStatements(spec),
      '  registerUseCases?.call(supervisor);',
      // Hydration happens before the container's store is resolved, so a
      // consumer can never observe an exposed-but-empty store: the adapters load
      // first, then the container that holds them is constructed with the SAME
      // store they were hydrated into when the caller supplied one, and they are
      // registered onto it. A later `register<Entity>` reuses the adapter instead
      // of building a second handle over the same rows (zuraffa_codegen#393).
      '  var hydratedEntities = 0;',
      if (hasModuleContract) ...<String>[
        '  for (final adapter in <ZfaStoreAdapter>[',
        '    ...storeAdapters,',
        '    ...moduleBuilder.storeAdapters,',
        '  ]) {',
      ] else
        '  for (final adapter in storeAdapters) {',
      '    final loaded = await adapter.load();',
      '    if (loaded.isErr) {',
      '      throw loaded.errorOrNull!;',
      '    }',
      '    hydratedEntities += loaded.valueOrNull?.length ?? 0;',
      '    hydratedAdapters.add(adapter);',
      '  }',
      // The caller-supplied store wins: it is the one the adapters above were
      // hydrated into, so the container and the adapters share ONE instance
      // (zuraffa_codegen#521). A lazy policy still defers building a store when
      // the caller supplied none.
      // issue #2227: the container reuses the store the bootstrap owns
      // (or the caller's); it never resolves a second one when the caller
      // supplied a store (zuraffa_codegen#521).
      '  final containerStore = store ?? bootstrapStore;',
      '  final reactionBus = ZfaReactionBus();',
      if (hasModuleContract) ...<String>[
        '  for (final registrar in moduleBuilder.reactionRegistrars) {',
        '    registrar(reactionBus);',
        '  }',
      ],
      ..._reactionStatements(spec),
      '  final container = ZfaContainer(',
      '    registry: registry,',
      '    store: containerStore,',
      '    outboxStorage: outboxStorage,',
      '    reactionBus: reactionBus,',
      '  );',
      '  for (final adapter in hydratedAdapters) {',
      '    container.registerStoreAdapter(adapter);',
      '  }',
      // Phase 3 (post-store, pre-recovery, the kernel's numbering): module ports
      // such as a transport or a session are live now, so recovery and the resume
      // sweep can use them.
      // Module-contributed task registrars run BEFORE the modules start: a
      // module that submits one of its own durable tasks from start() needs
      // the hydrator its registrar installs to exist first (zuraffa#2574
      // finding 3). Their hook carries no registered-name set, so a module
      // must not register the bootstrap's declared durable tasks.
      if (hasModuleContract && kernelShipsModuleRegistrations(coreVersion))
        ..._moduleTaskRegistrarStatements(),
      '  for (final module in orderedModules) {',
      '    try {',
      // The module joins the teardown list BEFORE its start result is
      // checked: a start that returns Err or throws may still have acquired
      // resources, and `stop()` is idempotent and safe after a partial start
      // (zuraffa_core#291, issue #597).
      '      startedModules.add(module);',
      '      final started = await module.start(effectiveContext);',
      '      if (started.isErr) {',
      '        throw started.errorOrNull!;',
      '      }',
      '    } on Object catch (error, stackTrace) {',
      if (hasModuleContract)
        '      final failure = AppFailure.from(error, stackTrace, failureClassifier);'
      else
        '      final failure = AppFailure.from(error, stackTrace);',
      '      taskRunnerForTeardown.dispose();',
      '      await _teardownModules(startedModules, hydratedAdapters, closeStorage);',
      '      bootstrapStore?.dispose();',
      '      return Err<${spec.className}, AppFailure>(failure);',
      '    }',
      '  }',
      // The host registers its durable task hydrators HERE: the container is
      // live, the registry and runner exist, and recovery has not run yet, so
      // a crashed task resumes in THIS boot instead of after run returns
      // (zuraffa_codegen#782). The hook receives the name set, and the
      // completeness check runs AFTER it, so a host-registered task name is
      // validated instead of being invisible to the check (#1158).
      if (hasModuleContract && kernelShipsModuleRegistrations(coreVersion))
        ..._moduleScheduleStatements(),
      '  registerTasks?.call(',
      '    container,',
      '    taskRegistry,',
      '    taskRunner,',
      '    registeredTaskNames,',
      '  );',
      '  verifyTaskRegistryCompleteness(registeredTaskNames);',
      '  switch (recovery) {',
      '    case RecoverOnStartupPolicy():',
      '      final walRecovery = await supervisor.recover(effectiveContext);',
      '      if (walRecovery.isErr) {',
      '        throw walRecovery.errorOrNull!;',
      '      }',
      '      await idempotencyStore.compactOlderThan(',
      '        idempotencyTtl,',
      '        context: effectiveContext,',
      '      );',
      '    case DeferRecoveryPolicy():',
      '      break;',
      '  }',
      // The sweep is gated by the SAME policy as the WAL replay. The kernel
      // documents `deferRecovery` as "the caller drives recovery after bootstrap
      // returns", so a deferred bootstrap must not re-drive the backlog itself —
      // otherwise the policy only defers the replay half and resumes anyway.
      // A parked retry is resumed by its due instant, never by the immediate
      // sweep: resuming it here would defeat the backoff the runner scheduled.
      // `resumeDue` below owns the waiting ones, bounded by the same pool.
      '  final pendingTasks = recovery is RecoverOnStartupPolicy',
      '      ? (await taskStorage.listIncompleteTasks())',
      '          .where((record) => record.status != ZfaTaskStatus.waiting)',
      '          .toList()',
      '      : const <ZfaTaskRecord>[];',
      '  final pool = recoveryPool ?? ZfaPool(resumeConcurrency);',
      '  try {',
      '  final durationsMillis = <String, int>{};',
      '  final settled = await Future.wait(',
      '    <Future<Result<ZfaTaskResumeOutcome, AppFailure>>>[',
      '      for (final record in pendingTasks)',
      // The SINGULAR form: the aggregate withResources answers one List and
      // drops every value once any task fails, so the per-task rows the
      // startup report needs would be lost.
      '        pool.withResource<ZfaTaskResumeOutcome>(() async {',
      '          final taskStartedAt = effectiveContext.clock.now;',
      // The timeout bounds how long the sweep WAITS; cancelling the child
      // context in the timeout callback is what actually stops the task.
      // Without it `withResource` releases the pool slot while `resumeOne`
      // keeps running, so a hung backlog can exceed `resumeConcurrency` and
      // keep touching storage after `run` has returned.
      '          final taskContext = effectiveContext.child();',
      '          try {',
      '            return await taskRunner',
      '                .resumeOne(record, taskContext)',
      '                .timeout(',
      '                  perTaskDeadline,',
      '                  onTimeout: () {',
      '                    taskContext.cancellation.cancel(',
      "                      'resume deadline exceeded',",
      '                    );',
      '                    throw TimeoutException(',
      "                      'resume deadline exceeded',",
      '                      perTaskDeadline,',
      '                    );',
      '                  },',
      '                );',
      '          } finally {',
      '            final taskElapsedMillis = effectiveContext.clock.now',
      '                .difference(taskStartedAt)',
      '                .inMilliseconds;',
      '            durationsMillis[record.taskId] =',
      '                taskElapsedMillis < 0 ? 0 : taskElapsedMillis;',
      '          }',
      '        }),',
      '    ],',
      '  );',
      // The scheduled half of the retry loop: a waiting task whose next attempt
      // is due resumes now, under the same bounded pool as the sweep above.
      '  final dueStartedAt = effectiveContext.clock.now;',
      '  final dueOutcomes = recovery is RecoverOnStartupPolicy',
      '      ? await taskRunner.resumeDue(effectiveContext, pool: pool)',
      '      : const <ZfaTaskResumeOutcome>[];',
      '  final dueElapsedRaw = effectiveContext.clock.now',
      '      .difference(dueStartedAt)',
      '      .inMilliseconds;',
      '  final dueElapsedMillis = dueElapsedRaw < 0 ? 0 : dueElapsedRaw;',
      if (extractRecovery) ...<String>[
        '  final collected = _collectRecoveryOutcomes(',
        '    settled,',
        '    pendingTasks,',
        '    durationsMillis,',
        '    dueOutcomes,',
        '    dueElapsedMillis,',
        '  );',
        '  final resumeOutcomes = collected.resumeOutcomes;',
        '  final recoveredTasks = collected.recoveredTasks;',
        '  final failedRecoveries = collected.failedRecoveries;',
      ] else ...<String>[
        '  final resumeOutcomes = <ZfaTaskResumeOutcome>[...dueOutcomes];',
        '  var recoveredTasks = 0;',
        '  final failedRecoveries = <ZfaTaskRecoveryOutcome>[];',
        '  for (var index = 0; index < settled.length; index++) {',
        '    final result = settled[index];',
        '    final record = pendingTasks[index];',
        '    final outcome = result.valueOrNull;',
        '    if (outcome != null) {',
        '      resumeOutcomes.add(outcome);',
        '    }',
        '    final failure = result.errorOrNull ?? outcome?.result.errorOrNull;',
        '    if (failure == null) {',
        '      recoveredTasks++;',
        '      continue;',
        '    }',
        '    failedRecoveries.add(',
        '      ZfaTaskRecoveryOutcome.fromTrusted(',
        '        taskId: outcome?.taskId ?? record.taskId,',
        '        taskName: outcome?.taskName ?? record.taskName,',
        '        durationMillis: durationsMillis[record.taskId] ?? 0,',
        '        failureWire: failure.toWire(),'
            '      ),',
        '    );',
        '  }',
        // The due half is classified like the sweep: a due retry that resumed
        // successfully is a recovered task, and one that failed is a report row
        // instead of a silent disappearance. `resumeOutcomes` already carries
        // the due rows, so this loop only counts and classifies them.
        '  for (final outcome in dueOutcomes) {',
        '    final failure = outcome.result.errorOrNull;',
        '    if (failure == null) {',
        '      recoveredTasks++;',
        '      continue;',
        '    }',
        '    failedRecoveries.add(',
        '      ZfaTaskRecoveryOutcome.fromTrusted(',
        '        taskId: outcome.taskId,',
        '        taskName: outcome.taskName,',
        '        durationMillis: durationsMillis[outcome.taskId] ?? dueElapsedMillis,',
        '        failureWire: failure.toWire(),',
        '      ),',
        '    );',
        '  }',
      ],
      // A task still parked after both halves is waiting on its backoff, not
      // lost: the report carries the count so the host can surface it.
      '  final waitingTasks = recovery is RecoverOnStartupPolicy',
      '      ? (await taskStorage.listIncompleteTasks())',
      '          .where((record) => record.status == ZfaTaskStatus.waiting)',
      '          .length',
      '      : 0;',
      '  final syncOutboxPending = sync == null',
      '      ? 0',
      '      : (await outboxStorage.readPending()).length;',
      '  final elapsedMillis =',
      '      effectiveContext.clock.now.difference(startedAt).inMilliseconds;',
      '  final startupReport = ZfaStartupReport(',
      '    recoveredTasks: recoveredTasks,',
      '    failedRecoveries: failedRecoveries,',
      '    waitingTasks: waitingTasks,',
      '    hydratedEntities: hydratedEntities,',
      '    syncOutboxPending: syncOutboxPending,',
      '    durationMillis: elapsedMillis < 0 ? 0 : elapsedMillis,',
      '  );',
      '  return Ok<${spec.className}, AppFailure>(',
      '    ${spec.className}._(',
      '      container,',
      '      registry,',
      '      closeStorage,',
      '      closeStorageOverride,',
      '      closeSyncTransport,',
      '      startedModules,',
      if (kernelShipsBackgroundSchedulerPort(coreVersion))
        '      effectiveContext,',
      if (positionalOwnedStore) '      bootstrapStore,',
      for (final field in DiBootstrapCoreEmitters._runtimeFields)
        '      ${field.name}: ${field.name},',
      for (final useCase in spec.durableUseCases)
        '      ${useCase.fieldName}: ${useCase.fieldName},',
      '      startupTaskRecoveryResults: resumeOutcomes,',
      '      startupReport: startupReport,',
      '      syncTransport: sync,',
      '      cachePolicy: cache,',
      '      drainTimeout: drainTimeout,',
      if (!positionalOwnedStore) '      ownedStore: bootstrapStore,',
      if (hasModuleContract) '      failureClassifier: failureClassifier,',
      if (kernelShipsBackgroundSchedulerPort(coreVersion))
        '      backgroundScheduler: backgroundScheduler,',
      if (kernelShipsBackgroundSchedulerPort(coreVersion))
        '      backgroundShutdown: backgroundShutdown,',
      '    ),',
      '  );',
      '  } finally {',
      '    if (recoveryPool == null) {',
      '      await pool.close();',
      '    }',
      '  }',
      '} on Object catch (error, stackTrace) {',
      // The schedules are producers: a periodic wakeup still firing after
      // this catch would submit to a disposed runner and reach modules that
      // are about to stop, so release them exactly as dispose() does.
      if (hasModuleContract && kernelShipsModuleRegistrations(coreVersion)) ...[
        '  if (moduleSchedulesRegistered) {',
        '    try {',
        '      final cancelFuture = backgroundScheduler?.cancelAll(effectiveContext.withoutCancellation());',
        '      if (cancelFuture != null) {',
        '        final cancelResult = await cancelFuture;',
        '        if (cancelResult.isErr) {',
        '          throw cancelResult.errorOrNull!;',
        '        }',
        '      }',
        '    } on Object {',
        '      // Isolated: a scheduler that fails to cancel must not skip the',
        '      // teardown or the startup error reported below.',
        '    }',
        '  }',
      ],
      '  taskRunnerForTeardown?.dispose();',
      '  try {',
      '    await _teardownModules(startedModules, hydratedAdapters, closeStorage);',
      '  } on Object {',
      '    // Isolated: the startup failure below is reported as Err; a',
      '    // teardown failure must not replace it with a raw error outside',
      '    // the Err contract.',
      '  }',
      '  bootstrapStore?.dispose();',
      '  return Err<${spec.className}, AppFailure>(',
      if (hasModuleContract)
        '    AppFailure.from(error, stackTrace, failureClassifier),'
      else
        '    AppFailure.from(error, stackTrace),',
      '  );',
      '}',
    ];
  }

  /// One instantiation, one registration and one bookkeeping add per durable
  /// use case.
  List<String> _durableUseCaseStatements(DiBootstrapSpec spec) => <String>[
    for (final useCase in spec.durableUseCases) ...<String>[
      '  final ${useCase.fieldName} = ${useCase.useCaseClassName}(',
      '    taskRunner,',
      for (final argument in useCase.constructorArgs.entries)
        '    ${argument.key}: ${argument.value},',
      '  );',
      '  ${useCase.registerFunctionName}(taskRegistry, ${useCase.fieldName});',
      "  registeredTaskNames.add('${useCase.taskName}');",
    ],
  ];

  /// One `supervisor.registerUseCase<I, O>` per supervised intent, decoding
  /// through the generated `fromWire` boundary exactly as recovery does.
  List<String> _supervisedIntentStatements(DiBootstrapSpec spec) => <String>[
    for (final intent in spec.supervisedIntents) ...<String>[
      '  supervisor.registerUseCase<${intent.intentType}, ${intent.outputType}>(',
      "    intentName: '${intent.intentName}',",
      '    decodeIntent: (wire) =>',
      '        ${intent.intentType}.fromWire(',
      '          wire,',
      '          mode: ZorphyWireMode.strict,',
      '        ).getOrThrow(),',
      '    useCase: ${intent.useCaseParamName},',
      '  );',
    ],
  ];

  /// One typed `reactionBus.onSuccess<I, O>` per declared reaction.
  ///
  /// The registration is the architecture glue: the closure maps the matched
  /// `(event, outcome)` pair to the next intent, and [ReactionBindingSpec]
  /// carries the already-rendered expressions so this method stays a pure
  /// formatter.
  List<String> _reactionStatements(DiBootstrapSpec spec) => <String>[
    for (final reaction in spec.reactions) ...<String>[
      '  reactionBus.onSuccess<${reaction.inputType}, ${reaction.outputType}>(',
      '    (event, outcome) => ${reaction.toIntent},',
      '    reactionId: ${DiBootstrapFactory._quote(reaction.reactionId)},',
      if (reaction.maxDepth != null) '    maxDepth: ${reaction.maxDepth},',
      if (reaction.retryKey != null)
        '    retryKey: (event, outcome) => ${reaction.retryKey},',
      '  );',
    ],
  ];

  /// The recovery aggregation, moved out of the composition body so the
  /// emitted facade and lifecycle parts stay under the 450-LOC cap: a resumed
  /// task counts toward the report and a failed recovery becomes a report row,
  /// never a silent drop.
  Method _collectRecoveryOutcomesMethod() => Method((m) {
    m
      ..name = '_collectRecoveryOutcomes'
      ..static = true
      ..returns = refer(
        '({List<ZfaTaskResumeOutcome> resumeOutcomes, '
        'int recoveredTasks, '
        'List<ZfaTaskRecoveryOutcome> failedRecoveries})',
      )
      ..requiredParameters.addAll(<Parameter>[
        _param('settled', 'List<Result<ZfaTaskResumeOutcome, AppFailure>>'),
        _param('pendingTasks', 'List<ZfaTaskRecord>'),
        _param('durationsMillis', 'Map<String, int>'),
        _param('dueOutcomes', 'List<ZfaTaskResumeOutcome>'),
        _param('dueElapsedMillis', 'int'),
      ])
      ..body = const Code("""
final resumeOutcomes = <ZfaTaskResumeOutcome>[...dueOutcomes];
var recoveredTasks = 0;
final failedRecoveries = <ZfaTaskRecoveryOutcome>[];
for (var index = 0; index < settled.length; index++) {
  final result = settled[index];
  final record = pendingTasks[index];
  final outcome = result.valueOrNull;
  if (outcome != null) {
    resumeOutcomes.add(outcome);
  }
  final failure = result.errorOrNull ?? outcome?.result.errorOrNull;
  if (failure == null) {
    recoveredTasks++;
    continue;
  }
  failedRecoveries.add(
    ZfaTaskRecoveryOutcome.fromTrusted(
      taskId: outcome?.taskId ?? record.taskId,
      taskName: outcome?.taskName ?? record.taskName,
      durationMillis: durationsMillis[record.taskId] ?? 0,
      failureWire: failure.toWire(),
    ),
  );
}
// The due half is classified like the sweep: a due retry that resumed
// successfully is a recovered task, and one that failed is a report row
// instead of a silent disappearance. The due rows already ride in
// resumeOutcomes, so this loop only counts and classifies them.
for (final outcome in dueOutcomes) {
  final failure = outcome.result.errorOrNull;
  if (failure == null) {
    recoveredTasks++;
    continue;
  }
  failedRecoveries.add(
    ZfaTaskRecoveryOutcome.fromTrusted(
      taskId: outcome.taskId,
      taskName: outcome.taskName,
      durationMillis: durationsMillis[outcome.taskId] ?? dueElapsedMillis,
      failureWire: failure.toWire(),
    ),
  );
}
return (
  resumeOutcomes: resumeOutcomes,
  recoveredTasks: recoveredTasks,
  failedRecoveries: failedRecoveries,
);
""");
  });
}
