part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreBuilders on DiBootstrapFactory {
  ///
  /// Hoisted out of [_buildClass] so the #1866 split can place the composition
  /// body on the private side of the root+part emission while the single-file
  /// emission spreads the same list back onto the class. The static
  /// `expectedDurableTaskNames` is deliberately NOT here — statics are not
  /// inherited, so it stays on the root class and the public API is unchanged.
  List<Field> _bootstrapInstanceFields(
    DiBootstrapSpec spec,
    String coreVersion,
  ) {
    final allFields = <({String name, String type})>[
      ...DiBootstrapCoreEmitters._runtimeFields,
      ..._useCaseFields(spec),
    ];
    final fields = <Field>[
      _finalField('_container', 'ZfaContainer'),
      _finalField('_registry', 'ZfaTypeRegistry'),
      _finalField('_startedModules', 'List<ZfaModule>'),
      ...allFields.map((f) => _finalField(f.name, f.type)),
      _finalField('_closeStorage', 'Future<void> Function()'),
      // The injected storage-close failure (#1325): awaited AFTER the real
      // close, so the single-owner lock is always released before it runs.
      Field((f) {
        f
          ..docs.add(
            '/// The injected storage-close failure (#1325), awaited after\n'
            '/// the real close so the lock is released even when it throws.',
          )
          ..name = '_closeStorageOverride'
          ..modifier = FieldModifier.final$
          ..type = refer('Future<void> Function()?');
      }),
      // Mutable: dispose nulls it after the one close, so a retry after an
      // incomplete container drain cannot close the transport twice.
      Field(
        (f) => f
          ..name = '_closeSyncTransport'
          ..type = refer('Future<void> Function()?'),
      ),
      // issue #2227: the memoized shutdown future. A concurrent dispose()
      // awaits this same future instead of returning early; a failed shutdown
      // clears it so the bootstrap stays retryable.
      Field((f) {
        f
          ..name = '_disposeFuture'
          ..type = refer('Future<void>?');
      }),
      // issue #2227: the ZfaStore the bootstrap constructed itself (eager
      // singletons with no caller store), owned and released by dispose() and
      // by the startup failure paths. Null when the caller owns the store.
      Field((f) {
        f
          ..name = '_ownedStore'
          ..type = refer('ZfaStore?')
          ..modifier = FieldModifier.final$;
      }),
      // The bounded-shutdown verdict (#1364): set when the drain budget
      // expired with durable work still in flight. The storage close proceeds
      // unless the container drain fails, so a host reads this to tell a clean
      // shutdown from a bounded one.
      Field((f) {
        f
          ..docs.add(
            '/// Whether the last [dispose] hit [drainTimeout] with durable\n'
            '/// work still in flight. The storage close proceeds unless the\n'
            '/// container drain fails, so a host reads this to tell a clean\n'
            '/// shutdown from a bounded one.',
          )
          ..name = 'drainTimedOut'
          ..type = refer('bool')
          ..assignment = literalFalse.code;
      }),
      // Q26: recovery outcomes are retained for the application to inspect.
      _finalField('startupTaskRecoveryResults', 'List<ZfaTaskResumeOutcome>'),
      // #154/#233: the typed projection a UI reads instead of an untyped bag.
      _finalField('startupReport', 'ZfaStartupReport'),
      // Spelled out: `strict-raw-types` rejects the bare
      // `ZfaSyncTransport`, and this is the instantiation the raw type means.
      // `Object?`, not `dynamic`: the pair is the top of the type hierarchy
      // either way, and `Object?` keeps the public API honest about what it
      // accepts (issue #2515).
      _finalField(
        'syncTransport',
        'ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>?',
      ),
      _finalField('cachePolicy', 'CachePolicy?'),
      // The bounded shutdown budget (#1364): dispose() cancels the module
      // schedules, then drains the reaction bus, the supervisor and the task
      // runner within this ONE shared deadline before closing storage.
      _finalField('drainTimeout', 'Duration'),
    ];
    if (kernelShipsModuleContract(coreVersion)) {
      fields.add(
        _finalField('failureClassifier', 'ZfaFailureClassifier<AppFailure>?'),
      );
    }
    if (kernelShipsBackgroundSchedulerPort(coreVersion)) {
      fields.add(
        _finalField('backgroundScheduler', 'ZfaBackgroundSchedulerPort?'),
      );
      // Retained so dispose() can cancel the module schedules registered on
      // that scheduler: the port's cancelAll takes the ambient context.
      fields.add(
        Field((f) {
          f
            ..docs.add(
              '/// The context [run] composed the application under, kept so\n'
              '/// [dispose] can cancel the module schedules it registered.',
            )
            ..name = '_runContext'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaContext');
        }),
      );
    }
    if (kernelShipsBackgroundSchedulerPort(coreVersion)) {
      // #2100: the shutdown policy stored by the constructor and read by the
      // exhaustive switch in dispose(). Gated like the scheduler field so an
      // old kernel's emitted class is byte-identical.
      fields.add(
        Field((f) {
          f
            ..docs.add(
              '/// How [dispose] treats OS-persisted background schedules: '
              '`cancelAll` (the default) releases them, `preserveScheduled` '
              'leaves them intact across shutdown.',
            )
            ..name = '_backgroundShutdownPolicy'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaBackgroundShutdownPolicy');
        }),
      );
    }
    return fields;
  }

  /// The [List] of `({String name, String type})` pairs the constructor's
  /// named parameters are built from: the runtime fields plus the bound use
  /// cases. Shared by [_fullBootstrapCtor] and the split builders so the
  /// single-file and split emissions can never drift on the parameter set.
  List<({String name, String type})> _useCaseFields(DiBootstrapSpec spec) =>
      <({String name, String type})>[
        for (final useCase in spec.durableUseCases)
          (name: useCase.fieldName, type: useCase.useCaseClassName),
      ];

  /// The full private constructor of [ZuraffaBootstrap]: one positional
  /// formal per storage seam plus the named storage/supervisor dependencies,
  /// binding every instance field. Used by both the single-file and the
  /// root+part emissions; the root class of the split uses the same
  /// constructor and delegates its `run` body to the part.
  Constructor _fullBootstrapCtor(
    DiBootstrapSpec spec,
    String coreVersion, {
    bool positionalOwnedStore = false,
  }) => Constructor((c) {
    c
      ..name = '_'
      ..requiredParameters.addAll(<Parameter>[
        _param('container', 'ZfaContainer'),
        _param('registry', 'ZfaTypeRegistry'),
        // Positional initializing formals: a named parameter cannot
        // start with `_`, and a plain named parameter assigned to a
        // private field in the initializer list is
        // `prefer_initializing_formals` (zuraffa_codegen#776).
        _positionalThis('_closeStorage'),
        _positionalThis('_closeStorageOverride'),
        _positionalThis('_closeSyncTransport'),
        _positionalThis('_startedModules'),
        if (kernelShipsBackgroundSchedulerPort(coreVersion))
          _positionalThis('_runContext'),
        // issue #2227: the split facade binds the owned store through a
        // positional initializing formal so no named parameter maps to a
        // private field (`prefer_initializing_formals` at the emitted
        // language floor). The single-file view keeps its byte-pinned named
        // parameter.
        if (positionalOwnedStore) _positionalThis('_ownedStore'),
      ])
      ..optionalParameters.addAll(
        [
          ...DiBootstrapCoreEmitters._runtimeFields,
          ..._useCaseFields(spec),
        ].map((f) => _namedThis(f.name)),
      )
      ..optionalParameters.addAll(<Parameter>[
        _namedThis('startupTaskRecoveryResults'),
        _namedThis('startupReport'),
        _namedThis('syncTransport'),
        _namedThis('cachePolicy'),
        _namedThis('drainTimeout'),
        // issue #2227: the store the bootstrap constructed itself, if
        // any. Single-file view only; the split view binds it
        // positionally above.
        if (!positionalOwnedStore)
          Parameter(
            (p) => p
              ..name = 'ownedStore'
              ..named = true
              ..required = false
              ..type = refer('ZfaStore?'),
          ),
        if (kernelShipsModuleContract(coreVersion))
          _namedThis('failureClassifier'),
        if (kernelShipsBackgroundSchedulerPort(coreVersion))
          _namedThis('backgroundScheduler'),
        if (kernelShipsBackgroundSchedulerPort(coreVersion))
          Parameter((p) {
            p
              ..name = 'backgroundShutdown'
              ..named = true
              ..type = refer('ZfaBackgroundShutdownPolicy')
              ..defaultTo = Code('ZfaBackgroundShutdownPolicy.cancelAll');
          }),
      ])
      ..initializers.addAll(<Code>[
        const Code('_container = container'),
        const Code('_registry = registry'),
        if (!positionalOwnedStore) const Code('_ownedStore = ownedStore'),
      ]);
    if (kernelShipsBackgroundSchedulerPort(coreVersion)) {
      // #2100: bind the public constructor parameter to the private
      // `_backgroundShutdownPolicy` field (a named parameter cannot be an
      // initializing formal for an underscore name, #776).
      c.initializers.add(
        Code('_backgroundShutdownPolicy = backgroundShutdown'),
      );
    }
  });

  /// The methods of [ZuraffaBootstrap] for the #1866 root facade, in emission
  /// order: the thin static `run` wrapper (the full body lives in the
  /// `lifecycle.dart` part as the top-level `_runBootstrap`), then the
  /// registry check, the instance methods, the private static helpers and
  /// dispose. The public API and the original order are preserved; only the
  /// `run` body moved to the part.
  List<Method> _bootstrapMethodOrder(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => <Method>[
    _runWrapperMethod(spec, coreVersion),
    _verifyTaskRegistryCompletenessMethod(spec),
    _containerGetter(),
    _superviseMethod(),
    _registerUseCaseMethod(),
    _cachePipelineMethod(),
    _startSyncWorkerMethod(),
    _disposeMethod(),
    _shutdownMethod(coreVersion),
  ];

  /// The root facade [ZuraffaBootstrap] of the #1866 root+part split: the
  /// static const field, the instance fields and the full constructor on the
  /// class, then every method in the original order — with the thin `run`
  /// wrapper, since the full body lives in the `lifecycle.dart` part. The
  /// emitted public API is identical to the single-file bootstrap the split
  /// replaces.
  Class _buildClass(DiBootstrapSpec spec, String coreVersion) => Class((b) {
    b
      ..name = spec.className
      ..modifier = ClassModifier.final$
      ..fields.addAll(<Field>[
        _expectedTaskNamesField(spec),
        ..._bootstrapInstanceFields(spec, coreVersion),
      ])
      ..constructors.add(
        _fullBootstrapCtor(spec, coreVersion, positionalOwnedStore: true),
      )
      ..methods.addAll(_bootstrapMethodOrder(spec, coreVersion));
  });

  /// The full `run` method of the single-file (pre-#1878) view: the
  /// composition body inlined with the short public doc, so [emitBootstrap]
  /// stays byte-identical to the pre-#1878 single file (zuraffa_codegen#1866).
  /// The root+part view uses the thin [_runWrapperMethod] instead.
  Method _runFullMethod(DiBootstrapSpec spec, String coreVersion) => Method((
    m,
  ) {
    m
      ..docs.add(
        '/// Composes the application root and resumes interrupted durable work.\n'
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
      ..modifier = MethodModifier.async
      ..returns = refer('Future<Result<${spec.className}, AppFailure>>')
      ..optionalParameters.addAll(_runParameters(spec, coreVersion))
      ..body = Code(_runBody(spec, coreVersion).join('\n'));
  });

  /// The #1866 root facade's method order with the full `run` body in place of
  /// the thin wrapper — the single-file view (zuraffa_codegen#1866).
  List<Method> _bootstrapMethodOrderSingle(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => <Method>[
    _runFullMethod(spec, coreVersion),
    _verifyTaskRegistryCompletenessMethod(spec),
    _containerGetter(),
    _superviseMethod(),
    _registerUseCaseMethod(),
    _cachePipelineMethod(),
    _startSyncWorkerMethod(),
    _sortModulesMethod(),
    _moduleFailureMethod(),
    _teardownModulesMethod(),
    _disposeMethod(),
    _shutdownMethod(coreVersion),
  ];

  /// The root class of the single-file view: the full `run` body inlined, no
  /// part (zuraffa_codegen#1866).
  Class _buildSingleClass(DiBootstrapSpec spec, String coreVersion) =>
      Class((b) {
        b
          ..name = spec.className
          ..modifier = ClassModifier.final$
          ..fields.addAll(<Field>[
            _expectedTaskNamesField(spec),
            ..._bootstrapInstanceFields(spec, coreVersion),
          ])
          ..constructors.add(_fullBootstrapCtor(spec, coreVersion))
          ..methods.addAll(_bootstrapMethodOrderSingle(spec, coreVersion));
      });

  /// The single-file bootstrap library (headerless, full `run` body, no part)
  /// — the app-composition view behind [emitBootstrap], byte-identical to the
  /// pre-#1878 single file (zuraffa_codegen#1866).
  Library _bootstrapSingleLibrary(DiBootstrapSpec spec, String coreVersion) =>
      Library((lib) {
        lib.directives.addAll(_imports(spec, coreVersion));
        lib.body.addAll(<Spec>[
          _buildSingleClass(spec, coreVersion),
          if (!kernelShipsModuleContract(coreVersion)) _moduleClass(),
          if (spec.includeContainer) _containerClass(),
          _startupReportClass(),
          if (kernelShipsBackgroundSchedulerPort(coreVersion))
            _backgroundShutdownPolicyEnum(),
        ]);
      });

  /// The thin static `run` entry point: the public composition root delegates
  /// to the top-level `_runBootstrap` in the `lifecycle.dart` part
  /// (zuraffa_codegen#1866), so the class body stays a facade and the emitted
  /// library splits into a root plus parts, each under the 600-LOC cap. The
  /// signature and the `Result<ZuraffaBootstrap, AppFailure>` contract are
  /// unchanged; only the body moved.
  Method _runWrapperMethod(DiBootstrapSpec spec, String coreVersion) => Method((
    m,
  ) {
    m
      ..docs.add(
        '/// Composes the application root and resumes interrupted durable '
        'work.\n'
        '///\n'
        '/// The implementation lives in the `lifecycle.dart` part '
        '(`_runBootstrap`); this wrapper keeps the static entry point and its '
        'public signature unchanged (zuraffa_codegen#1866).',
      )
      ..name = 'run'
      ..static = true
      ..returns = refer('Future<Result<${spec.className}, AppFailure>>')
      ..optionalParameters.addAll(_runParameters(spec, coreVersion))
      ..body = Code(_forwardRunCall('_runBootstrap', spec, coreVersion));
  });

  /// `return <fn>(<every parameter forwarded by name>);` — the wrapper and the
  /// top-level function share `_runParameters`, so the forwarding list cannot
  /// drift from the signature.
  String _forwardRunCall(String fn, DiBootstrapSpec spec, String coreVersion) {
    final args = _runParameters(
      spec,
      coreVersion,
    ).map((p) => '${p.name}: ${p.name}').join(', ');
    return 'return $fn($args);';
  }

  /// The emitted `ZfaContainer` class: the typed locator the bootstrap wires.
  Class _containerClass() => Class((b) {
    b
      ..docs.add('/// `ZfaContainer` DI & bootstrap artifact (ZCG-011).')
      ..name = 'ZfaContainer'
      ..modifier = ClassModifier.final$;
    _configureContainer(b);
  });

  /// The emitted `ZfaModule` lifecycle contract: a composition unit the
  /// bootstrap orders topologically, starts in two phases and stops in
  /// reverse.
  ///
  /// The shape mirrors the kernel's module contract (`zuraffa_core#291`). The
  /// kernel line this checkout resolves predates it, so the facade emits the
  /// contract it can compile against; when the resolved kernel exports it, the
  /// declaration is replaced by an import.
  Class _moduleClass() => Class((b) {
    b
      ..docs.add(
        '/// A composition unit of the durable substrate: descriptors and an\n'
        '/// ordered async lifecycle.\n'
        '///\n'
        '/// [registerDescriptors] runs before the store is built, [start] runs\n'
        '/// after store hydration and before recovery, and [stop] unwinds in\n'
        '/// reverse start order. [stop] is idempotent and never throws.',
      )
      ..name = 'ZfaModule'
      ..abstract = true
      ..constructors.add(Constructor((c) => c..constant = true))
      ..methods.addAll(<Method>[
        Method(
          (m) => m
            ..name = 'id'
            ..type = MethodType.getter
            ..returns = refer('String'),
        ),
        Method(
          (m) => m
            ..name = 'dependsOn'
            ..type = MethodType.getter
            ..returns = refer('Set<String>')
            ..body = const Code('return const <String>{};'),
        ),
        Method(
          (m) => m
            ..name = 'registerDescriptors'
            ..returns = refer('void')
            ..requiredParameters.add(_param('registry', 'ZfaTypeRegistry'))
            ..body = const Code(''),
        ),
        Method(
          (m) => m
            ..name = 'start'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..modifier = MethodModifier.async
            ..requiredParameters.add(_param('context', 'ZfaContext'))
            ..body = const Code('return const Ok<void, AppFailure>(null);'),
        ),
        Method(
          (m) => m
            ..name = 'stop'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..body = const Code(''),
        ),
      ]);
  });

  /// A static class method as a library-level function: the emitted `static`
  /// keyword is dropped so the root library can hold the shared private
  /// helpers, while docs, parameters, modifier and body stay identical.
  Method _asTopLevelFunction(Method m) => Method(
    (b) => b
      ..name = m.name
      ..returns = m.returns
      ..docs.addAll(m.docs)
      ..requiredParameters.addAll(m.requiredParameters)
      ..optionalParameters.addAll(m.optionalParameters)
      ..modifier = m.modifier
      ..body = m.body
      ..types.addAll(m.types)
      ..annotations.addAll(m.annotations),
  );
}
