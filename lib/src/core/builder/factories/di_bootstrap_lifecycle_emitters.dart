part of 'di_bootstrap_factory.dart';

extension _DiBootstrapLifecycleEmitters on DiBootstrapFactory {
  /// The emitted `ZfaStartupReport`: the typed projection of one `run`.
  Class _startupReportClass() => Class((c) {
    c
      ..docs.add(
        '/// What one [ZuraffaBootstrap.run] recovered, in typed rows.',
      )
      ..name = 'ZfaStartupReport'
      ..modifier = ClassModifier.final$
      ..fields.addAll(<Field>[
        _finalField('recoveredTasks', 'int'),
        _finalField('failedRecoveries', 'List<ZfaTaskRecoveryOutcome>'),
        _finalField('waitingTasks', 'int'),
        _finalField('hydratedEntities', 'int'),
        _finalField('syncOutboxPending', 'int'),
        _finalField('durationMillis', 'int'),
      ])
      ..constructors.add(
        Constructor((constructor) {
          constructor
            ..constant = true
            ..optionalParameters.addAll(<Parameter>[
              _namedThis('recoveredTasks'),
              _namedThis('failedRecoveries'),
              _namedThis('waitingTasks'),
              _namedThis('hydratedEntities'),
              _namedThis('syncOutboxPending'),
              _namedThis('durationMillis'),
            ]);
        }),
      );
  });

  /// The static `run` factory — the application's composition root.
  ///
  /// Answers `Result<ZuraffaBootstrap, AppFailure>`: every failure path
  /// (an out-of-scope storage backend, a WAL recovery error, a corrupt
  /// persisted record, a failed hydration, an incomplete task registry) is a
  /// typed [AppFailure] returned to the caller with the storage lock already
  /// released, never a raw `StateError` / `UnsupportedError` thrown from
  /// generated code.
  ///
  /// Every recovery duration read goes through `ZfaContext.clock`, so a proof
  /// passing a `ZfaVirtualClock` drives the recorded times deterministically.
  /// The per-task deadline is a real-time bound (`Future.timeout` schedules a
  /// real timer), which #493 leaves explicit rather than overstating the change.
  Method _runMethod(DiBootstrapSpec spec, String coreVersion) => Method((m) {
    m
      ..docs.add(
        '/// Composes the application root and resumes interrupted durable '
        'work.\n'
        '///\n'
        '/// Recovery durations are read from `ZfaContext.clock`, so passing a\n'
        '/// `ZfaVirtualClock` drives them deterministically. The per-task\n'
        '/// deadline is still a real-time bound (`Future.timeout` schedules a\n'
        '/// real timer) (#493).\n'
        '///\n'
        '/// `closeStorageOverride` is a testing seam: it runs after the real\n'
        '/// storage close (so the single-owner lock is released) and before\n'
        '/// the bootstrap is marked disposed, so an injected failure leaves\n'
        '/// it retryable exactly as a real close failure does.',
      )
      ..name = 'run'
      ..static = true
      ..returns = refer('Future<Result<${spec.className}, AppFailure>>')
      ..modifier = MethodModifier.async
      ..optionalParameters.addAll(_runParameters(spec, coreVersion))
      ..body = Code(_runBody(spec, coreVersion).join('\n'));
  });

  /// One named parameter of [type] with [defaultCode] as its default.
  Parameter _optionalNamed(String name, String type, Code defaultCode) =>
      Parameter((p) {
        p
          ..name = name
          ..named = true
          ..type = refer(type)
          ..defaultTo = defaultCode;
      });

  /// The `run` parameters: the runtime knobs first, then one required named
  /// parameter per external dependency and per supervised use case, so the
  /// application cannot forget to supply either.
  ///
  /// Behavioural knobs are policy VALUES, never `bool` flags (ZFA007): the
  /// emitted `switch` over each policy is exhaustive, so a new kernel policy
  /// breaks the generated code instead of silently changing meaning.
  List<Parameter> _runParameters(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => <Parameter>[
    _named('descriptors', 'List<ZorphyEntityDescriptor>'),
    Parameter((p) {
      p
        ..name = 'modules'
        ..named = true
        ..type = refer('List<ZfaModule>')
        ..defaultTo = const Code('const <ZfaModule>[]');
    }),
    _named('persistence', 'ZfaPersistenceDescriptor'),
    _optionalNamed(
      'singletons',
      'ZfaSingletonPolicy',
      Code(_singletonPolicyDefault(spec.singletonPolicy)),
    ),
    _optionalNamed(
      'recovery',
      'ZfaRecoveryPolicy',
      Code(_recoveryPolicyDefault(spec.recoveryPolicy)),
    ),
    Parameter((p) {
      p
        ..name = 'recoveryPool'
        ..named = true
        ..type = refer('ZfaPool?');
    }),
    Parameter((p) {
      p
        ..name = 'resumeConcurrency'
        ..named = true
        ..type = refer('int')
        ..defaultTo = literalNum(4).code;
    }),
    Parameter((p) {
      p
        ..name = 'perTaskDeadline'
        ..named = true
        ..type = refer('Duration')
        ..defaultTo = Code('const Duration(minutes: 5)');
    }),
    // The task runner's lease length (#1364): forwarded to ZfaTaskRunner, so a
    // bootstrapped app is not locked to the kernel's 30s default.
    _optionalNamed(
      'leaseDuration',
      'Duration',
      Code('const Duration(seconds: 30)'),
    ),
    // The bounded shutdown budget (#1364): dispose() cancels the module
    // schedules, then drains the reaction bus, the supervisor and the task
    // runner within this ONE shared deadline before closing storage.
    _optionalNamed(
      'drainTimeout',
      'Duration',
      Code('const Duration(seconds: 10)'),
    ),
    Parameter((p) {
      p
        ..name = 'context'
        ..named = true
        ..type = refer('ZfaContext Function()?');
    }),
    Parameter((p) {
      p
        ..name = 'sync'
        ..named = true
        // `Object?`, not `dynamic`: same top type, but the public signature
        // says what it accepts instead of opting out of checking (#2515).
        ..type = refer('ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>?');
    }),
    // The transport passed as `sync` is disposed through this hook: the
    // kernel's ZfaSyncTransport declares no close, while the emitted HTTP and
    // GraphQL transports own an http.Client. Passing the closer keeps the
    // bootstrap's dispose() from leaking that TCP pool (#739).
    Parameter((p) {
      p
        ..name = 'closeSyncTransport'
        ..named = true
        ..type = refer('Future<void> Function()?');
    }),
    // The testing seam for the durable-storage close (#1325): the real close
    // runs first (releasing the single-owner lock), then this hook runs so a
    // consumer can prove its unmount path reports a bootstrap dispose
    // failure. Null in production.
    Parameter((p) {
      p
        ..name = 'closeStorageOverride'
        ..named = true
        ..type = refer('Future<void> Function()?');
    }),
    Parameter((p) {
      p
        ..name = 'cache'
        ..named = true
        ..type = refer('CachePolicy?');
    }),
    Parameter((p) {
      p
        ..name = 'storeAdapters'
        ..named = true
        ..type = refer('List<ZfaStoreAdapter>')
        ..defaultTo = Code('const <ZfaStoreAdapter>[]');
    }),
    // The store the caller's adapters were hydrated into. Accepting it is
    // what keeps the container and the adapters on ONE instance: without it
    // the bootstrap builds a second ZfaStore and a repository resolving the
    // container sees a store disjoint from the hydrated data
    // (zuraffa_codegen#521).
    Parameter((p) {
      p
        ..name = 'store'
        ..named = true
        ..type = refer('ZfaStore?');
    }),
    Parameter((p) {
      p
        ..name = 'registerUseCases'
        ..named = true
        ..type = refer('void Function(ZfaSupervisor supervisor)?');
    }),
    // The host's durable-task registration runs INSIDE `run`, once the
    // container, registry and runner exist and BEFORE completeness
    // verification, WAL recovery and the resume sweep: an interrupted durable
    // task is resumed by recovery only when its hydrator was registered first
    // (zuraffa_codegen#782), and a name registered here must satisfy the
    // completeness check (#1158).
    Parameter((p) {
      p
        ..name = 'registerTasks'
        ..named = true
        ..type = refer(
          'void Function(ZfaContainer container, ZfaTaskRegistry registry, '
          'ZfaTaskRunner runner, Set<String> registeredTaskNames)?',
        );
    }),
    if (spec.emitsSqliteStorage)
      Parameter((p) {
        p
          ..name = 'sqliteDatabasePath'
          ..named = true
          ..type = refer('String')
          ..defaultTo = literalString('zuraffa_durable.db').code;
      }),
    // The host's ONE SQLite connection: it also serves the host's rows store,
    // so the durable runtime and the rows never contend as two handles over
    // one file (zuraffa_codegen#782).
    if (spec.emitsSqliteStorage)
      Parameter((p) {
        p
          ..name = 'sqliteDatabase'
          ..named = true
          ..type = refer('Database?');
      }),
    // One process identity for both lease-holding seams (#347): the host
    // supplies it when a crashed process's successor must resume inside the
    // old lease; it defaults to the generated process-owner capability's id.
    Parameter((p) {
      p
        ..name = 'ownerId'
        ..named = true
        ..type = refer('String?');
    }),
    // The runner's host-supplied runtime seams (#1158): a connectivity service
    // pauses/resumes tasks with the link, telemetry receives one span per run,
    // and the retry policy is the schedule a task declaring none runs under.
    Parameter((p) {
      p
        ..name = 'connectivity'
        ..named = true
        ..type = refer('ZfaConnectivityService?');
    }),
    Parameter((p) {
      p
        ..name = 'telemetry'
        ..named = true
        ..type = refer('TelemetryInstrumentation?');
    }),
    _optionalNamed(
      'retryPolicy',
      'ZfaTaskRetryPolicy',
      Code('const ZfaTaskRetryPolicy.noRetry()'),
    ),
    // The OS-tier wakeup seam (#1166, zuraffa_core#412) joins the same
    // host-supplied set: it is optional, and only the kernel that declares the
    // port can name it.
    if (kernelShipsBackgroundSchedulerPort(coreVersion))
      Parameter((p) {
        p
          ..name = 'backgroundScheduler'
          ..named = true
          ..type = refer('ZfaBackgroundSchedulerPort?');
      }),
    Parameter((p) {
      p
        ..name = 'idempotencyTtl'
        ..named = true
        ..type = refer('Duration')
        ..defaultTo = _durationLiteral(spec.defaultIdempotencyTtl).code;
    }),
    for (final dependency in spec.externalDependencies.entries)
      _named(dependency.key, dependency.value),
    for (final intent in spec.supervisedIntents)
      _named(intent.useCaseParamName, intent.useCaseType),
  ];

  /// A required named parameter of [type].
  Parameter _named(String name, String type) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type);
  });

  /// A `const Duration(milliseconds: n)` literal.
  Expression _durationLiteral(Duration duration) => refer('Duration')
      .constInstance(<Expression>[], <String, Expression>{
        'milliseconds': literalNum(duration.inMilliseconds),
      });

  /// The emitted default for [policy], as the const redirecting factory the
  /// kernel generates. A `switch` with no default arm: a new kernel policy is
  /// a compile error here, never a silently stale default.
  String _singletonPolicyDefault(ZfaSingletonPolicy policy) => switch (policy) {
    EagerSingletonPolicy() => 'const ZfaSingletonPolicy.eager()',
    LazySingletonPolicy() => 'const ZfaSingletonPolicy.lazy()',
  };

  /// The emitted default for [policy], as the const redirecting factory the
  /// kernel generates.
  String _recoveryPolicyDefault(ZfaRecoveryPolicy policy) => switch (policy) {
    RecoverOnStartupPolicy() => 'const ZfaRecoveryPolicy.recoverOnStartup()',
    DeferRecoveryPolicy() => 'const ZfaRecoveryPolicy.deferRecovery()',
  };

  /// Module-contributed task registrars (zuraffa_core#496).
  ///
  /// Invoked BEFORE the module start loop: a module's `start()` may submit one
  /// of the durable tasks its own registrar hydrates, and a hydrator installed
  /// afterwards answers `unregistered_durable_task` (zuraffa#2574 finding 3).
  ///
  /// The kernel's registrar hook receives only the registry and the runner, so
  /// a name a module registers here is invisible to
  /// [verifyTaskRegistryCompleteness]: modules must not register the
  /// bootstrap's declared durable use-case tasks.
  List<String> _moduleTaskRegistrarStatements() => <String>[
    "  // A registrar receives no registered-name set, so the bootstrap's",
    '  // completeness check cannot see a name a module registers here:',
    "  // modules must not register the bootstrap's declared durable tasks.",
    '  for (final registrar in moduleBuilder.taskRegistrars) {',
    '    registrar(taskRegistry, taskRunner);',
    '  }',
  ];

  /// Module-contributed OS wakeups (zuraffa_core#496).
  ///
  /// Registered after the modules start and before recovery. A failed
  /// registration cancels the ones already made, and each successful one arms
  /// `moduleSchedulesRegistered` so run()'s outer catch releases them when a
  /// later startup step throws: either path answers Err, so no bootstrap
  /// exists whose dispose could release them.
  List<String> _moduleScheduleStatements() => <String>[
    '  final scheduler = backgroundScheduler;',
    '  if (scheduler != null) {',
    '    for (final schedule in moduleBuilder.backgroundSchedules) {',
    '      final scheduled = await scheduler.schedulePeriodic(',
    '        schedule,',
    '        effectiveContext,',
    '      );',
    '      if (scheduled.isErr) {',
    '        await scheduler.cancelAll(effectiveContext);',
    '        throw scheduled.errorOrNull!;',
    '      }',
    '      moduleSchedulesRegistered = true;',
    '    }',
    '  }',
  ];

  /// The storage-open statements of the emitted `run` body: the four
  /// single-owner storages, the exhaustive `switch (persistence)` that opens
  /// them, and the `closeStorage` handle every failure path releases.
  List<String> _storageOpenBody(
    DiBootstrapSpec spec,
    bool hasModuleContract,
  ) => <String>[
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
  ];
}
