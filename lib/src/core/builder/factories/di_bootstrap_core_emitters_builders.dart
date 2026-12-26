part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreBuilders on DiBootstrapFactory {
  /// The `expectedDurableTaskNames` constant: one entry per durable use case.
  Field _expectedTaskNamesField(DiBootstrapSpec spec) => Field((f) {
    f
      ..name = 'expectedDurableTaskNames'
      ..static = true
      ..modifier = FieldModifier.constant
      ..type = refer('List<String>')
      ..assignment = literalConstList(<Object?>[
        for (final useCase in spec.durableUseCases) useCase.taskName,
      ], refer('String')).code;
  });

  /// A final field of [type] named [name].
  Field _finalField(String name, String type) => Field((f) {
    f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type);
  });

  /// A required named `this.` parameter initializing field [name].
  Parameter _namedThis(String name) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..required = true
      ..toThis = true;
  });

  /// A positional `this.` parameter initializing field [name].
  ///
  /// The private-field form: a named parameter may not start with `_`.
  Parameter _positionalThis(String name) => Parameter(
    (p) => p
      ..name = name
      ..toThis = true,
  );

  Class _buildClass(DiBootstrapSpec spec, String coreVersion) => Class((b) {
    final useCaseFields = <({String name, String type})>[
      for (final useCase in spec.durableUseCases)
        (name: useCase.fieldName, type: useCase.useCaseClassName),
    ];
    final allFields = <({String name, String type})>[
      ...DiBootstrapCoreEmitters._runtimeFields,
      ...useCaseFields,
    ];
    b
      ..name = spec.className
      ..modifier = ClassModifier.final$
      ..fields.add(_expectedTaskNamesField(spec))
      ..fields.add(_finalField('_container', 'ZfaContainer'))
      ..fields.add(_finalField('_registry', 'ZfaTypeRegistry'))
      ..fields.add(_finalField('_startedModules', 'List<ZfaModule>'))
      ..fields.addAll(allFields.map((f) => _finalField(f.name, f.type)))
      ..fields.add(_finalField('_closeStorage', 'Future<void> Function()'))
      // The injected storage-close failure (#1325): awaited AFTER the real
      // close, so the single-owner lock is always released before it runs.
      ..fields.add(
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
      )
      // Mutable: dispose nulls it after the one close, so a retry after an
      // incomplete container drain cannot close the transport twice.
      ..fields.add(
        Field(
          (f) => f
            ..name = '_closeSyncTransport'
            ..type = refer('Future<void> Function()?'),
        ),
      )
      // Oracle Guardrail 3: dispose is idempotent, so a retry and a widget's
      // `State.dispose()` can both call it without double-closing storage.
      ..fields.add(
        Field((f) {
          f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = literalFalse.code;
        }),
      )
      // In-flight guard: an overlapping dispose returns instead of stopping
      // the modules and closing the transport a second time. Reset when the
      // call ends, so a failed container drain stays retryable.
      ..fields.add(
        Field((f) {
          f
            ..name = '_disposing'
            ..type = refer('bool')
            ..assignment = literalFalse.code;
        }),
      )
      // The bounded-shutdown verdict (#1364): set when the drain budget
      // expired with durable work still in flight. The storage close proceeds
      // unless the container drain fails, so a host reads this to tell a clean
      // shutdown from a bounded one.
      ..fields.add(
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
      )
      // Q26: recovery outcomes are retained for the application to inspect.
      ..fields.add(
        _finalField('startupTaskRecoveryResults', 'List<ZfaTaskResumeOutcome>'),
      )
      // #154/#233: the typed projection a UI reads instead of an untyped bag.
      ..fields.add(_finalField('startupReport', 'ZfaStartupReport'))
      // Spelled out: `strict-raw-types` rejects the bare
      // `ZfaSyncTransport`, and this is the instantiation the raw type means.
      // `Object?`, not `dynamic`: the pair is the top of the type hierarchy
      // either way, and `Object?` keeps the public API honest about what it
      // accepts (issue #2515).
      ..fields.add(
        _finalField(
          'syncTransport',
          'ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>?',
        ),
      )
      ..fields.add(_finalField('cachePolicy', 'CachePolicy?'))
      // The bounded shutdown budget (#1364): dispose() cancels the module
      // schedules, then drains the reaction bus, the supervisor and the task
      // runner within this ONE shared deadline before closing storage.
      ..fields.add(_finalField('drainTimeout', 'Duration'))
      ..fields.addAll(<Field>[
        if (kernelShipsModuleContract(coreVersion))
          _finalField('failureClassifier', 'ZfaFailureClassifier<AppFailure>?'),
        // The OS-tier wakeup seam (#1166, zuraffa_core#412): the host supplies
        // it to `run`, and the composed root exposes it so a durable use case
        // or a background runner can reach the same instance.
        if (kernelShipsBackgroundSchedulerPort(coreVersion))
          _finalField('backgroundScheduler', 'ZfaBackgroundSchedulerPort?'),
        // Retained so dispose() can cancel the module schedules registered on
        // that scheduler: the port's cancelAll takes the ambient context.
        if (kernelShipsBackgroundSchedulerPort(coreVersion))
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
      ])
      ..constructors.add(
        Constructor((c) {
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
            ])
            ..optionalParameters.addAll(
              allFields.map((f) => _namedThis(f.name)),
            )
            ..optionalParameters.addAll(<Parameter>[
              _namedThis('startupTaskRecoveryResults'),
              _namedThis('startupReport'),
              _namedThis('syncTransport'),
              _namedThis('cachePolicy'),
              _namedThis('drainTimeout'),
              if (kernelShipsModuleContract(coreVersion))
                _namedThis('failureClassifier'),
              if (kernelShipsBackgroundSchedulerPort(coreVersion))
                _namedThis('backgroundScheduler'),
            ])
            ..initializers.addAll(const <Code>[
              Code('_container = container'),
              Code('_registry = registry'),
            ]);
        }),
      )
      ..methods.addAll(<Method>[
        // The composition root (`run`) body lives in the `lifecycle.dart` part
        // as the top-level `_runBootstrap` (zuraffa_codegen#1866); the class
        // body keeps a thin `run` wrapper, the three small private statics it
        // shares with `dispose`, and the public facade, so the emitted library
        // splits into a root plus parts, each under the 600-LOC cap, with the
        // public API unchanged.
        _runWrapperMethod(spec, coreVersion),
        _verifyTaskRegistryCompletenessMethod(spec),
        _containerGetter(),
        _superviseMethod(),
        _registerUseCaseMethod(),
        _cachePipelineMethod(),
        _startSyncWorkerMethod(),
        _sortModulesMethod(),
        _moduleFailureMethod(),
        _teardownModulesMethod(),
        _disposeMethod(coreVersion),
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
}
