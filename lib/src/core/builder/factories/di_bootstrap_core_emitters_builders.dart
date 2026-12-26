part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreBuilders on DiBootstrapFactory {
  ///
  /// Hoisted out of [_buildClass] so the #1878 split can place them on the
  /// private state base of the root+part emission while the single-file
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
      // Oracle Guardrail 3: dispose is idempotent, so a retry and a widget's
      // `State.dispose()` can both call it without double-closing storage.
      Field((f) {
        f
          ..name = '_disposed'
          ..type = refer('bool')
          ..assignment = literalFalse.code;
      }),
      // In-flight guard: an overlapping dispose returns instead of stopping
      // the modules and closing the transport a second time. Reset when the
      // call ends, so a failed container drain stays retryable.
      Field((f) {
        f
          ..name = '_disposing'
          ..type = refer('bool')
          ..assignment = literalFalse.code;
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
  /// binding every instance field. Used by the single-file emission and by
  /// the state base of the split emission; the root class of the split uses
  /// [_forwardingBootstrapCtor] instead and delegates to it.
  Constructor _fullBootstrapCtor(DiBootstrapSpec spec, String coreVersion) =>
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
            if (kernelShipsModuleContract(coreVersion))
              _namedThis('failureClassifier'),
            if (kernelShipsBackgroundSchedulerPort(coreVersion))
              _namedThis('backgroundScheduler'),
          ])
          ..initializers.addAll(const <Code>[
            Code('_container = container'),
            Code('_registry = registry'),
          ]);
      });

  /// The root class's constructor of the split emission: the same parameters
  /// as [_fullBootstrapCtor], but plain (no `this.` formals — the fields live
  /// on [_BootstrapState]) and forwarding every one of them to the base. Built
  /// by copying the full constructor's parameters, so the single-file and
  /// split emissions cannot drift on the parameter set.
  Constructor _forwardingBootstrapCtor(
    DiBootstrapSpec spec,
    String coreVersion,
  ) {
    final full = _fullBootstrapCtor(spec, coreVersion);
    final positionalNames = full.requiredParameters
        .map((p) => p.name)
        .join(', ');
    final namedArgs = full.optionalParameters
        .map((p) => '${p.name}: ${p.name}')
        .join(', ');
    return Constructor((c) {
      c
        ..name = '_'
        ..requiredParameters.addAll(
          full.requiredParameters.map(
            (p) => Parameter(
              (pr) => pr
                ..name = p.name
                ..type = p.type,
            ),
          ),
        )
        ..optionalParameters.addAll(
          full.optionalParameters.map(
            (p) => Parameter(
              (pr) => pr
                ..name = p.name
                ..type = p.type
                ..named = true
                ..required = p.required
                ..defaultTo = p.defaultTo,
            ),
          ),
        )
        ..initializers.addAll(<Code>[
          Code('super._($positionalNames, $namedArgs)'),
        ]);
    });
  }

  /// The methods of [ZuraffaBootstrap] in the ORIGINAL single-file emission
  /// order: the static `run` and registry check, then the instance methods,
  /// then the private static helpers, then dispose. Preserved verbatim so
  /// [_buildClass] stays byte-identical to the pre-#1878 single file; the
  /// split emission regroups them into [_staticBootstrapMethods] and
  /// [_instanceBootstrapMethods] for the root class and the mixin.
  List<Method> _bootstrapMethodOrder(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => <Method>[
    _runMethod(spec, coreVersion),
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
  ];

  /// The static methods of [ZuraffaBootstrap] for the split root class:
  /// the static `run` factory, the registry-completeness check and the three
  /// private control-flow helpers. Statics cannot live in a mixin (the #1871
  /// precedent), so they stay on the root class.
  List<Method> _staticBootstrapMethods(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => <Method>[
    _runMethod(spec, coreVersion),
    _verifyTaskRegistryCompletenessMethod(spec),
    _sortModulesMethod(),
    _moduleFailureMethod(),
    _teardownModulesMethod(),
  ];

  /// The instance methods of [ZuraffaBootstrap] for the split lifecycle
  /// mixin: the container getter, supervision, use-case registration, the
  /// cache pipeline, the sync worker and the idempotent dispose.
  List<Method> _instanceBootstrapMethods(String coreVersion) => <Method>[
    _containerGetter(),
    _superviseMethod(),
    _registerUseCaseMethod(),
    _cachePipelineMethod(),
    _startSyncWorkerMethod(),
    _disposeMethod(coreVersion),
  ];

  /// The single-file [ZuraffaBootstrap] class: the same library emission as
  /// before the #1878 split — the static const field, the instance fields and
  /// the full constructor on the class, then every method in the original
  /// order. Kept as the `emitBootstrap` / app-composition view so its output
  /// stays byte-identical.
  Class _buildClass(DiBootstrapSpec spec, String coreVersion) => Class((b) {
    b
      ..name = spec.className
      ..modifier = ClassModifier.final$
      ..fields.addAll(<Field>[
        _expectedTaskNamesField(spec),
        ..._bootstrapInstanceFields(spec, coreVersion),
      ])
      ..constructors.add(_fullBootstrapCtor(spec, coreVersion))
      ..methods.addAll(_bootstrapMethodOrder(spec, coreVersion));
  });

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
