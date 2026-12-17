part of 'di_bootstrap_factory.dart';

extension _DiBootstrapLifecycleEmitters on DiBootstrapFactory {
  /// The process-scoped owner both durable seams lease under (#347).
  ///
  /// One kernel port, one instance, one [ownerId] read by the task runner and
  /// the idempotency store together. The host supplies the identity through
  /// `run(ownerId:)`; without one the process identity stands in (#493).
  Class _processOwnerClass() => Class((c) {
    c
      ..docs.add('/// The identity this process leases durable work under.')
      ..name = '_ProcessOwner'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('IdempotencyOwnerService'))
      ..constructors.add(
        Constructor((constructor) {
          constructor
            ..constant = true
            ..requiredParameters.add(
              Parameter((parameter) {
                parameter
                  ..name = 'ownerId'
                  ..toThis = true;
              }),
            );
        }),
      )
      ..fields.add(
        Field((field) {
          field
            ..name = 'ownerId'
            ..annotations.add(refer('override'))
            ..modifier = FieldModifier.final$
            ..type = refer('String');
        }),
      );
  });

  /// The default owner identity: `<host>-<pid>-<bootId>`.
  ///
  /// The same shape `ProcessIdempotencyOwnerProvider` exposes in the runtime,
  /// derived here instead of imported: a self-hosted emission IS the facade, so
  /// importing its own barrel would be a circular self-dependency the emitted
  /// pubspec cannot declare. A bare pid collides across hosts (and containers
  /// sharing a pid) and is reused after a reboot; the boot id makes the
  /// identity distinct per boot, so a successor can only resume inside the old
  /// lease when it really is the same process.
  Method _processOwnerIdFunction() => Method((m) {
    m
      ..name = '_processOwnerId'
      ..returns = refer('String')
      ..body = const Code(
        "return '\${Platform.localHostname}-\$pid-\${_bootId()}';",
      );
  });

  /// The memo of [_bootIdFunction]'s resolved identity.
  ///
  /// The last-resort identity is wall-clock derived, so without the memo two
  /// calls in ONE process would disagree and no lease taken by the first could
  /// be recognized by the second (#739).
  Field _cachedBootIdField() => Field((f) {
    f
      ..name = '_cachedBootId'
      ..type = refer('String?');
  });

  /// The boot identity, resolved once per process.
  Method _bootIdFunction() => Method((m) {
    m
      ..name = '_bootId'
      ..returns = refer('String')
      ..body = const Code(
        'final cached = _cachedBootId;\n'
        'if (cached != null) {\n'
        '  return cached;\n'
        '}\n'
        'return _cachedBootId = _readBootId();',
      );
  });

  /// The boot identity read from the platform: procfs on Linux/Android, the
  /// boot session UUID on macOS, and a wall-clock fallback where neither
  /// exists (or is masked).
  Method _readBootIdFunction() => Method((m) {
    m
      ..name = '_readBootId'
      ..returns = refer('String')
      ..body = const Code(
        'if (Platform.isLinux || Platform.isAndroid) {\n'
        "  final boot = File('/proc/sys/kernel/random/boot_id');\n"
        '  if (boot.existsSync()) {\n'
        '    try {\n'
        '      final id = boot.readAsStringSync().trim();\n'
        '      if (id.isNotEmpty) {\n'
        '        return id;\n'
        '      }\n'
        '    } on FileSystemException {\n'
        '      // procfs masked/unreadable: use the boot-unique fallback below.\n'
        '    }\n'
        '  }\n'
        '}\n'
        'if (Platform.isMacOS) {\n'
        '  try {\n'
        "    final result = Process.runSync('sysctl', <String>[\n"
        "      '-n',\n"
        "      'kern.bootsessionuuid',\n"
        '    ]);\n'
        '    if (result.exitCode == 0) {\n'
        '      final id = (result.stdout as String).trim();\n'
        '      if (id.isNotEmpty) {\n'
        '        return id;\n'
        '      }\n'
        '    }\n'
        '  } on ProcessException {\n'
        '    // sysctl unavailable/sandboxed: use the fallback below.\n'
        '  }\n'
        '}\n'
        'return DateTime.now().microsecondsSinceEpoch.toRadixString(16);',
      );
  });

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
        '/// real timer) (#493).',
      )
      ..name = 'run'
      ..static = true
      ..returns = refer('Future<Result<${spec.className}, AppFailure>>')
      ..modifier = MethodModifier.async
      ..optionalParameters.addAll(_runParameters(spec))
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
  List<Parameter> _runParameters(DiBootstrapSpec spec) => <Parameter>[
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
        ..type = refer('ZfaSyncTransport<ZorphyEntityBase<dynamic>, dynamic>?');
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
    // container, registry and runner exist and BEFORE WAL recovery and the
    // resume sweep: an interrupted durable task is resumed by recovery only
    // when its hydrator was registered first (zuraffa_codegen#782).
    Parameter((p) {
      p
        ..name = 'registerTasks'
        ..named = true
        ..type = refer(
          'void Function(ZfaContainer container, ZfaTaskRegistry registry, '
          'ZfaTaskRunner runner)?',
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
    // old lease; it defaults to this process's pid.
    Parameter((p) {
      p
        ..name = 'ownerId'
        ..named = true
        ..type = refer('String?');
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
}
