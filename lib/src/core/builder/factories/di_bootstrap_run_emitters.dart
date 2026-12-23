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
  List<String> _runBody(DiBootstrapSpec spec, String coreVersion) {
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
      // store exists, so a recovered record's type is already known.
      'for (final module in orderedModules) {',
      '  module.registerDescriptors(registry);',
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
        'for (final module in orderedModules) {',
        '  module.configure(moduleBuilder);',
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
        '    case FileWalPersistenceDescriptor(:final directoryPath):'
      else
        '    case FileWalPersistenceDescriptor():',
      if (spec.emitsJsonlStorage) ...<String>[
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
      '    case SqlitePersistenceDescriptor():',
      if (spec.emitsSqliteStorage) ...<String>[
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
      '  final containerStore = switch (singletons) {',
      '    EagerSingletonPolicy() => store ?? ZfaStore(registry: registry),',
      '    LazySingletonPolicy() => store,',
      '  };',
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
      '      await _teardownModules(startedModules, hydratedAdapters, closeStorage);',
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
      '  final dueOutcomes = recovery is RecoverOnStartupPolicy',
      '      ? await taskRunner.resumeDue(effectiveContext, pool: pool)',
      '      : const <ZfaTaskResumeOutcome>[];',
      '  if (recoveryPool == null) {',
      '    await pool.close();',
      '  }',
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
      '        failureWire: <String, Object?>{',
      "          'message': failure.message,",
      "          'code': failure.code,",
      '        },',
      '      ),',
      '    );',
      '  }',
      // The due half is classified like the sweep: a due retry that resumed
      // successfully is a recovered task, and one that failed is a report row
      // instead of a silent disappearance. `resumeOutcomes` already carries the
      // due rows, so this loop only counts and classifies them.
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
      '        durationMillis: durationsMillis[outcome.taskId] ?? 0,',
      '        failureWire: <String, Object?>{',
      "          'message': failure.message,",
      "          'code': failure.code,",
      '        },',
      '      ),',
      '    );',
      '  }',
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
      for (final field in DiBootstrapCoreEmitters._runtimeFields)
        '      ${field.name}: ${field.name},',
      for (final useCase in spec.durableUseCases)
        '      ${useCase.fieldName}: ${useCase.fieldName},',
      '      startupTaskRecoveryResults: resumeOutcomes,',
      '      startupReport: startupReport,',
      '      syncTransport: sync,',
      '      cachePolicy: cache,',
      '      drainTimeout: drainTimeout,',
      if (hasModuleContract) '      failureClassifier: failureClassifier,',
      if (kernelShipsBackgroundSchedulerPort(coreVersion))
        '      backgroundScheduler: backgroundScheduler,',
      '    ),',
      '  );',
      '} on Object catch (error, stackTrace) {',
      // The schedules are producers: a periodic wakeup still firing after
      // this catch would submit to a disposed runner and reach modules that
      // are about to stop, so release them exactly as dispose() does.
      if (hasModuleContract && kernelShipsModuleRegistrations(coreVersion)) ...[
        '  if (moduleSchedulesRegistered) {',
        '    await backgroundScheduler?.cancelAll(effectiveContext);',
        '  }',
      ],
      '  taskRunnerForTeardown?.dispose();',
      '  await _teardownModules(startedModules, hydratedAdapters, closeStorage);',
      '  return Err<${spec.className}, AppFailure>(',
      if (hasModuleContract)
        '    AppFailure.from(error, stackTrace, failureClassifier),'
      else
        '    AppFailure.from(error, stackTrace),',
      '  );',
      '}',
    ];
  }

  /// The task runner, idempotency store, intent registry, WAL journal and
  /// supervisor, each built from the single-owner storage opened above.
  ///
  /// ONE owner identity for the process (#347): both lease-holding seams read
  /// the same `ownerId` string, so a host-supplied `ownerId` reaches them
  /// together and a diagnostic can correlate the two leases. Without one the
  /// generated process-owner capability supplies the identity (#877), so two
  /// processes never collide on a bare pid and no host without procfs derives a
  /// different id than that capability. The identity is a plain `String`: a
  /// private `IdempotencyOwnerService` implementation emitted here was a
  /// `ZFA002` finding on the generated facade (arrrrny/zuraffa_codegen#1179).
  List<String> _runtimeWiringStatements() => <String>[
    '  final processOwnerId = '
        'ownerId ?? ProcessIdempotencyOwnerProvider().ownerId;',
    '  final taskRegistry = ZfaTaskRegistry();',
    '  final taskRunner = taskRunnerForTeardown = ZfaTaskRunner(',
    '    storage: taskStorage,',
    '    registry: taskRegistry,',
    '    ownerId: processOwnerId,',
    // The host's lease length (#1364): a bootstrapped app is not locked to
    // the kernel's 30s default, and a long phase renews against this value.
    '    leaseDuration: leaseDuration,',
    '    connectivity: connectivity,',
    '    telemetry: telemetry,',
    '    retryPolicy: retryPolicy,',
    '  );',
    '  final idempotencyStore = ZfaIdempotencyStore(',
    '    storage: idempotencyStorage,',
    '    ownerId: processOwnerId,',
    '  );',
    '  final intentRegistry = ZfaIntentRegistry();',
    '  final walJournal = ZfaWalJournal(journalStorage, intentRegistry);',
    '  final supervisor = ZfaSupervisor(',
    '    storage: journalStorage,',
    '    registry: intentRegistry,',
    '    journal: walJournal,',
    '  );',
    '  final registeredTaskNames = <String>{};',
  ];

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
}
