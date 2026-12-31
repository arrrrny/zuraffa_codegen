part of 'di_bootstrap_factory.dart';

extension _DiBootstrapRuntimeEmitters on DiBootstrapFactory {
  /// `verifyTaskRegistryCompleteness`: fails startup when a declared durable
  /// use case was never registered, naming what is missing and how to fix it.
  Method _verifyTaskRegistryCompletenessMethod(DiBootstrapSpec spec) =>
      Method((m) {
        m
          ..name = 'verifyTaskRegistryCompleteness'
          ..static = true
          ..returns = refer('void')
          ..requiredParameters.add(
            Parameter((p) {
              p
                ..name = 'registeredTaskNames'
                ..type = refer('Set<String>');
            }),
          )
          ..body = Code(_verifyBody(spec).join('\n'));
      });

  List<String> _verifyBody(DiBootstrapSpec spec) {
    if (spec.durableUseCases.isEmpty) {
      // This kernel declares no durable use cases, so the registry completeness
      // check is a no-op: a throwing branch here would be unreachable and a
      // structurally dead coverage gap (zuraffa_codegen#1918).
      return <String>[
        '  // The registry completeness check is a no-op: this kernel declares '
            'no durable use cases.',
        '  return;',
      ];
    }
    return <String>[
      'final missing = expectedDurableTaskNames',
      '    .where((name) => !registeredTaskNames.contains(name))',
      '    .toList(growable: false);',
      'if (missing.isNotEmpty) {',
      '  throw AppFailure.policyDenied(',
      "    message: 'Incomplete ZfaTaskRegistry registration; missing durable "
          "task hydrators: \${missing.join(', ')}"
          ' --> fix: invoke register<Name>DurableTask(taskRegistry, '
          'useCase) for every declared durable use case (bootstrap: '
          "${spec.className}).',",
      "    code: 'bootstrap.task_registry_incomplete',",
      '  );',
      '}',
    ];
  }

  /// `dispose` releases the single-owner storage lock at most once.
  ///
  /// Oracle Guardrail 3: `ZuraffaAppRunner` may call it before a retry and
  /// `State.dispose()` calls it again, so the second call must be a clean
  /// no-op rather than a double close.
  ///
  /// Shutdown is ordered and bounded (#1364, zuraffa#2574 findings 1-2): the
  /// module-contributed background schedules are cancelled first, then the
  /// in-flight durable work drains producers-first ([ZfaReactionBus] ->
  /// [ZfaSupervisor] -> [ZfaTaskRunner]) under ONE [drainTimeout] deadline, so
  /// a reaction hop or a dispatch accepted before its drain can still submit a
  /// task while the runner accepts. Only after the drain do the started
  /// modules stop, the sync transport close, the container dispose and the
  /// single-owner storage lock release, so an in-flight task never finishes
  /// against torn-down dependencies.
  ///
  /// Memoized: the shutdown future is stored in [_disposeFuture], so a call
  /// while another is in flight awaits the SAME shutdown instead of returning
  /// early, and a call after a completed run returns the settled future — so a
  /// runner may call it before a retry and again from `State.dispose()`
  /// without double-stopping a module or double-closing storage. A shutdown
  /// that throws clears [_disposeFuture] inside [_shutdown], leaving the
  /// bootstrap retryable while in-flight callers still see the original
  /// error.
  ///
  /// An incomplete container drain is PROPAGATED, not swallowed: the storage
  /// lock stays open because an accepted write may still be running, and the
  /// container itself stays retryable (zuraffa#2540 finding 3). The modules
  /// and the sync transport are released exactly once even across that
  /// retry; the bootstrap-owned store is released after the container and
  /// before the storage lock, and a failed shutdown clears [_disposeFuture]
  /// so the retry re-runs the whole shutdown.
  ///
  /// [_closeStorageOverride] is a testing seam (#1325): it runs after the
  /// real storage close, so the lock is released even when it throws, and
  /// before the shutdown settles, so an injected failure leaves the bootstrap
  /// retryable exactly as a real close failure does.
  ///
  /// A run that outlives the budget is never torn down mid-phase; it keeps
  /// running to its own settle, and [drainTimedOut] records that the budget
  /// expired so a host can tell a clean shutdown from a bounded one.
  ///
  /// The drain is emitted only for a kernel that declares it
  /// ([kernelShipsDrainAndClose]): the emitter still targets older kernels,
  /// where naming the member would make the generated bootstrap uncompilable.
  Method _disposeMethod() => Method((m) {
    m
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        <String>[
          'final pending = _disposeFuture;',
          'if (pending != null) {',
          '  await pending;',
          '  return;',
          '}',
          'final future = _shutdown();',
          '_disposeFuture = future;',
          'await future;',
        ].join('\n'),
      );
  });

  /// The bounded shutdown body behind [dispose], run at most once — the
  /// [_disposeFuture] memo in [dispose] guards it. issue #2227 also releases
  /// the bootstrap-owned ZfaStore after the container and before the storage
  /// lock, and clears [_disposeFuture] on failure so a retry re-runs the
  /// shutdown while an in-flight caller still observes the original error.
  Method _shutdownMethod(String coreVersion) => Method((m) {
    m
      ..name = '_shutdown'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        <String>[
          'try {',
          // A schedule is a producer: a wakeup firing during or after the
          // drain would submit to a closed runner, so cancel them first.
          if (kernelShipsBackgroundSchedulerPort(coreVersion)) ...<String>[
            '  final scheduler = backgroundScheduler;',
            '  if (scheduler != null) {',
            '    // #2100: an exhaustive switch over the shutdown policy —',
            '    // cancelAll releases the OS schedules, preserveScheduled',
            '    // leaves durable OS wakeups intact across shutdown.',
            '    switch (_backgroundShutdownPolicy) {',
            '      case ZfaBackgroundShutdownPolicy.cancelAll:',
            '        try {',
            '          final cancelResult = await scheduler.cancelAll(_runContext.withoutCancellation());',
            '          if (cancelResult.isErr) {',
            '            throw cancelResult.errorOrNull!;',
            '          }',
            '        } on Object {',
            '          // Isolated: a scheduler that fails to cancel must not',
            '          // skip the drain or the storage lock.',
            '        }',
            '      case ZfaBackgroundShutdownPolicy.preserveScheduled:',
            '        // Leave the OS-persisted wakeups intact; nothing to cancel.',
            '    }',
            '  }',
          ],
          // In-flight durable phases, supervised dispatches and reactions
          // settle BEFORE the modules and the storage they write through are
          // closed (#1364). Producers drain before the sink, and the three
          // drains share ONE deadline: three full timeouts in sequence would
          // make shutdown take 3 x drainTimeout.
          if (kernelShipsDrainAndClose(coreVersion)) ...<String>[
            '  final drainStartedAt = Stopwatch()..start();',
            '  Duration remainingDrain() {',
            '    final remaining = drainTimeout - drainStartedAt.elapsed;',
            '    return remaining.isNegative ? Duration.zero : remaining;',
            '  }',
            '  final reactionDrain = await _container.reactionBus',
            '      .drainAndClose(remainingDrain());',
            '  final supervisorDrain = await supervisor',
            '      .drainAndClose(remainingDrain());',
            '  final taskDrain = await taskRunner',
            '      .drainAndClose(remainingDrain());',
            '  drainTimedOut =',
            '      reactionDrain == ZfaDrainOutcome.timedOut ||',
            '      supervisorDrain == ZfaDrainOutcome.timedOut ||',
            '      taskDrain == ZfaDrainOutcome.timedOut;',
          ],
          '  for (final module in _startedModules.reversed) {',
          '    try {',
          '      await module.stop();',
          '    } on Object {',
          '      // Isolated: one failing stop must not skip the rest.',
          '    }',
          '  }',
          '  _startedModules.clear();',
          '  final closeSyncTransport = _closeSyncTransport;',
          '  _closeSyncTransport = null;',
          '  if (closeSyncTransport != null) {',
          '    try {',
          '      await closeSyncTransport();',
          '    } on Object {',
          '      // Isolated: a transport that fails to close must not skip',
          '      // the container or the storage lock.',
          '    }',
          '  }',
          '  Object? containerError;',
          '  StackTrace? containerStack;',
          '  try {',
          '    await _container.dispose();',
          '  } on Object catch (error, stackTrace) {',
          '    containerError = error;',
          '    containerStack = stackTrace;',
          '  }',
          '  taskRunner.dispose();',
          '  if (containerError != null) {',
          '    // The container could not drain every adapter: keep the',
          '    // storage lock open for the still-running accepted write and',
          '    // let the caller retry the container.',
          '    Error.throwWithStackTrace(containerError, containerStack!);',
          '  }',
          '  try {',
          '    _ownedStore?.dispose();',
          '  } on Object {',
          '    // Isolated: a store that fails to dispose must not skip the',
          '    // storage lock release.',
          '  }',
          '  await _closeStorage();',
          '  final closeStorageOverride = _closeStorageOverride;',
          '  if (closeStorageOverride != null) {',
          '    await closeStorageOverride();',
          '  }',
          '} on Object catch (error, stackTrace) {',
          '  // issue #2227: a failed shutdown clears the memo so a retry can',
          '  // re-run it; in-flight callers still observe this failure.',
          '  _disposeFuture = null;',
          '  Error.throwWithStackTrace(error, stackTrace);',
          '}',
        ].join('\n'),
      );
  });

  /// Orders the declared modules topologically by `id` / `dependsOn`.
  Method _sortModulesMethod() => Method((m) {
    m
      ..docs.add(
        '/// Orders [modules] so every dependency starts before its dependents.\n'
        '///\n'
        '/// An empty id, a duplicate id, a `dependsOn` naming no declared\n'
        '/// module, or a dependency cycle is a typed [AppFailure], never a\n'
        '/// raw throw. Dependencies are visited in sorted order so the\n'
        '/// emitted order is deterministic (issue #2227).',
      )
      ..name = '_sortModules'
      ..static = true
      ..returns = refer('Result<List<ZfaModule>, AppFailure>')
      ..requiredParameters.add(_param('modules', 'List<ZfaModule>'))
      ..body = const Code(
        'final byId = <String, ZfaModule>{};\n'
        'for (final module in modules) {\n'
        '  if (module.id.isEmpty) {\n'
        '    return Err<List<ZfaModule>, AppFailure>(\n'
        '      _moduleFailure(\n'
        '        \'ZfaModule id is empty\',\n'
        '        \'bootstrap.module_empty_id\',\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '  if (byId.containsKey(module.id)) {\n'
        '    return Err<List<ZfaModule>, AppFailure>(\n'
        '      _moduleFailure(\n'
        '        \'Duplicate ZfaModule id "\${module.id}"\',\n'
        '        \'bootstrap.module_duplicate_id\',\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '  byId[module.id] = module;\n'
        '}\n'
        'for (final module in modules) {\n'
        '  for (final dependency in module.dependsOn.toList()..sort()) {\n'
        '    if (!byId.containsKey(dependency)) {\n'
        '      return Err<List<ZfaModule>, AppFailure>(\n'
        '        _moduleFailure(\n'
        '          \'ZfaModule "\${module.id}" depends on missing module "\$dependency"\',\n'
        '          \'bootstrap.module_missing_dependency\',\n'
        '        ),\n'
        '      );\n'
        '    }\n'
        '  }\n'
        '}\n'
        'final sorted = <ZfaModule>[];\n'
        'final visited = <String>{};\n'
        'final visiting = <String>{};\n'
        'Result<void, AppFailure> visit(ZfaModule module) {\n'
        '  if (visited.contains(module.id)) {\n'
        '    return const Ok<void, AppFailure>(null);\n'
        '  }\n'
        '  if (!visiting.add(module.id)) {\n'
        '    return Err<void, AppFailure>(\n'
        '      _moduleFailure(\n'
        '        \'ZfaModule dependency cycle through "\${module.id}"\',\n'
        '        \'bootstrap.module_cycle\',\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '  for (final dependency in module.dependsOn.toList()..sort()) {\n'
        '    final failure = visit(byId[dependency]!).errorOrNull;\n'
        '    if (failure != null) {\n'
        '      return Err<void, AppFailure>(failure);\n'
        '    }\n'
        '  }\n'
        '  visiting.remove(module.id);\n'
        '  visited.add(module.id);\n'
        '  sorted.add(module);\n'
        '  return const Ok<void, AppFailure>(null);\n'
        '}\n'
        'for (final module in modules) {\n'
        '  final failure = visit(module).errorOrNull;\n'
        '  if (failure != null) {\n'
        '    return Err<List<ZfaModule>, AppFailure>(failure);\n'
        '  }\n'
        '}\n'
        'return Ok<List<ZfaModule>, AppFailure>(\n'
        '  List<ZfaModule>.unmodifiable(sorted),\n'
        ');',
      );
  });

  /// The typed failure a module-graph defect answers.
  Method _moduleFailureMethod() => Method((m) {
    m
      ..name = '_moduleFailure'
      ..static = true
      ..returns = refer('AppFailure')
      ..requiredParameters.addAll(<Parameter>[
        _param('message', 'String'),
        _param('code', 'String'),
      ])
      ..body = const Code(
        'return AppFailure.policyDenied(\n'
        '  message: \'\$message --> fix: give every ZfaModule a unique id \'\n'
        '      \'and declare only existing ids in dependsOn.\',\n'
        '  code: code,\n'
        ');',
      );
  });

  /// Stops every module in [startedModules] in reverse start order, disposes
  /// every hydrated adapter in reverse hydration order, then releases the
  /// single-owner storage lock.
  ///
  /// ONE helper for both failure paths (a module start failure and a later
  /// wiring failure): the teardown cannot drift between the two catches, and
  /// the module whose `start()` failed is in the list, so its partial
  /// resources are released too (issue #597).
  ///
  /// The adapters are torn down here because a failure after hydration leaves
  /// them owning live handles (broadcast controllers, sockets) that the store
  /// never closes; the container that also holds them is unreachable once
  /// `run` answers `Err`, so nobody else can dispose them (issue #2515).
  Method _teardownModulesMethod() => Method((m) {
    m
      ..docs.add(
        '/// Stops every started module in reverse order, isolating a failing\n'
        '/// stop, disposes the hydrated adapters in reverse order, then\n'
        '/// releases the single-owner storage lock.',
      )
      ..name = '_teardownModules'
      ..static = true
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(_param('startedModules', 'List<ZfaModule>'))
      ..requiredParameters.add(
        _param('hydratedAdapters', 'List<ZfaStoreAdapter>'),
      )
      ..requiredParameters.add(
        _param('closeStorage', 'Future<void> Function()'),
      )
      ..body = const Code(
        'for (final startedModule in startedModules.reversed) {\n'
        '  try {\n'
        '    await startedModule.stop();\n'
        '  } on Object {\n'
        '    // Isolated: one failing stop must not skip the rest.\n'
        '  }\n'
        '}\n'
        'for (final hydratedAdapter in hydratedAdapters.reversed) {\n'
        '  try {\n'
        '    await hydratedAdapter.dispose();\n'
        '  } on Object {\n'
        '    // Isolated: one failing adapter must not skip the rest.\n'
        '  }\n'
        '}\n'
        'await closeStorage();',
      );
  });

  /// The `container` getter.
  Method _containerGetter() => Method(
    (m) => m
      ..name = 'container'
      ..type = MethodType.getter
      ..returns = refer('ZfaContainer')
      ..body = const Code('return _container;'),
  );

  /// The `supervise` method — drives the store under the typed
  /// [ZfaMisuseError] contract. The empty-registry diagnostic runs *before*
  /// `requireStore` (which throws on the same condition) so the
  /// supervise-specific message can actually be emitted.
  Method _superviseMethod() => Method(
    (m) => m
      ..name = 'supervise'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(_superviseBody().join('\n')),
  );

  List<String> _superviseBody() => [
    'if (_registry.typeNames.isEmpty) {',
    '  throw const ZfaMisuseError(',
    "    'ZuraffaBootstrap supervised a host with no registered descriptors',",
    "    fixHint: 'Pass at least one ZorphyEntityDescriptor to run',",
    '  );',
    '}',
    '_container.requireStore();',
  ];

  /// The `registerUseCase` passthrough (Q25): the host binds a supervised use
  /// case by intent name through the bootstrap, so dispatch and recovery share
  /// one decoder set. Generic in `<I, O>` exactly like
  /// `ZfaSupervisor.registerUseCase`.
  Method _registerUseCaseMethod() => Method(
    (m) => m
      ..name = 'registerUseCase'
      ..returns = refer('void')
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'I'
            ..bound = refer('ZorphyIntentBase'),
        ),
      )
      ..types.add(refer('O'))
      ..optionalParameters.addAll(<Parameter>[
        _namedParam('intentName', 'String'),
        Parameter(
          (p) => p
            ..name = 'decodeIntent'
            ..named = true
            ..required = true
            ..type = refer('I Function(Map<String, Object?> wire)'),
        ),
        Parameter(
          (p) => p
            ..name = 'useCase'
            ..named = true
            ..required = true
            ..type = refer('ZfaUseCase<I, O>'),
        ),
      ])
      ..body = Code(_registerUseCaseBody().join('\n')),
  );

  List<String> _registerUseCaseBody() => [
    'supervisor.registerUseCase<I, O>(',
    '  intentName: intentName,',
    '  decodeIntent: decodeIntent,',
    '  useCase: useCase,',
    ');',
  ];

  /// The cache pipeline (ZFC-009): the bootstrap's [CachePolicy] as the
  /// outermost [ZfaStoreCacheMiddleware], over the caller's own layers.
  ///
  /// A bootstrap without a cache policy answers the pipeline unchanged, so a
  /// host opts into caching by passing one to `run`.
  Method _cachePipelineMethod() => Method(
    (m) => m
      ..name = 'cachePipeline'
      ..types.add(refer('I'))
      ..types.add(refer('O'))
      ..returns = refer('ZfaPipeline<I, O>')
      ..requiredParameters.add(_param('decode', 'ZfaCacheDecoder<I>'))
      // Required rather than defaulted: a default value naming `I`/`O`
      // crashes the analyzer's manifest encoder (a type parameter inside a
      // const default), and an inferred `const []` would name them anyway.
      ..optionalParameters.add(
        _namedParam('middlewares', 'List<ZfaMiddleware<I, O>>'),
      )
      ..body = Code(_cachePipelineBody().join('\n')),
  );

  List<String> _cachePipelineBody() => [
    'final policy = cachePolicy;',
    'return ZfaPipeline<I, O>(',
    '  middlewares: <ZfaMiddleware<I, O>>[',
    '    if (policy != null)',
    '      ZfaStoreCacheMiddleware<I, O>(policy: policy, decode: decode),',
    '    ...middlewares,',
    '  ],',
    ');',
  ];

  /// The sync-worker seam (ZFC-013): one [ZfaSyncWorker] per outbox over the
  /// transport `run` was given.
  ///
  /// The transport is a raw [ZfaSyncTransport] on the bootstrap because the
  /// entity types are the host's; the type test here is what makes a mismatched
  /// transport a typed [AppFailure] instead of a cast error.
  Method _startSyncWorkerMethod() => Method(
    (m) => m
      ..name = 'startSyncWorker'
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'T'
            ..bound = refer('ZorphyEntityBase<K>'),
        ),
      )
      ..types.add(refer('K'))
      ..returns = refer('Result<ZfaSyncWorker<T, K>, AppFailure>')
      ..requiredParameters.addAll(<Parameter>[
        _param('outbox', 'ZfaSyncOutbox<T, K>'),
        _param('clock', 'ClockService'),
      ])
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'policy'
            ..named = true
            ..type = refer('ZfaSyncDrainPolicy')
            ..defaultTo = Code('const ZfaSyncDrainPolicy.manual()');
        }),
      )
      ..body = Code(_startSyncWorkerBody().join('\n')),
  );

  List<String> _startSyncWorkerBody() => [
    'final transport = syncTransport;',
    'if (transport is! ZfaSyncTransport<T, K>) {',
    '  return Err<ZfaSyncWorker<T, K>, AppFailure>(',
    '    AppFailure.policyDenied(',
    "      message: 'No ZfaSyncTransport<T, K> configured for this outbox',",
    "      code: 'sync.transport_missing',",
    '    ),',
    '  );',
    '}',
    'return Ok<ZfaSyncWorker<T, K>, AppFailure>(',
    '  ZfaSyncWorker<T, K>(',
    '    outbox: outbox,',
    '    clock: clock,',
    '    transport: transport,',
    '    policy: policy,',
    '  ),',
    ');',
  ];
}
