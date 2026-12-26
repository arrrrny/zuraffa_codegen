part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreEmitters on DiBootstrapFactory {
  String emitBootstrap(DiBootstrapSpec spec, {String? coreVersion}) =>
      _format(_emitLibrary(_bootstrapLibrary(spec, coreVersion ?? layerLine)));

  /// Renders [library] to unformatted Dart source.
  String _emitLibrary(Library library) => library
      .accept(DartEmitter(orderDirectives: true, useNullSafetySyntax: true))
      .toString();

  /// The one bootstrap library both emission paths share.
  ///
  /// The package emitter writes the container as its own artifact and imports
  /// it ([DiBootstrapSpec.includeContainer] is `false` there); an application
  /// receives one library, so the container class is declared beside the
  /// bootstrap.
  Library _bootstrapLibrary(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => Library((lib) {
    lib.directives.addAll(_imports(spec));
    lib.body.addAll(<Spec>[
      _buildClass(spec, coreVersion),
      // The kernel owns this contract from 8.0.0-dev.34 on (zuraffa_core#291);
      // declaring it beside the kernel's is a name collision at every import
      // site that names both libraries, not a harmless local shadow.
      if (!kernelShipsModuleContract(coreVersion)) _moduleClass(),
      if (spec.includeContainer) _containerClass(),
      _startupReportClass(),
    ]);
  });

  /// Formats [source] with the configured formatter.
  String _format(String source) =>
      (formatter ??
              DartFormatter(
                languageVersion: DartFormatter.latestLanguageVersion,
              ))
          .format(source);

  /// Where the durable runtime backends ship relative to the package root:
  /// beside the entity CRUD `*_store_datasource.dart` files, never merged with
  /// them (issue #76 row 8).
  static const String _durableDir = 'lib/src/infrastructure/durable';

  static const String _coreUrl = 'package:zuraffa_core/zuraffa_core.dart';

  /// Plans the `package:zuraffa` DI & bootstrap files in sorted path order.
  ///
  /// The bootstrap's exhaustive `switch (persistence)` always names every
  /// sealed descriptor leaf, but only the backends in [durableBackends] ship a
  /// storage class beside it: an omitted backend's arm throws a typed
  /// `AppFailure.storage` with an actionable `--> fix:` (zuraffa_codegen#619).
  List<FileOperation> emit({
    required ZfaLayerSpec spec,
    required String coreVersion,
    List<DiArtifact> artifacts = DiArtifact.values,
    Set<DurableStorageBackend> durableBackends = DurableStorageBackend.all,
  }) {
    final bootstrapSpec = const DiBootstrapSpec(
      includeContainer: false,
      processOwnerImport:
          '../data/providers/process_idempotency_owner_provider.dart',
      jsonlStorageImport:
          '../infrastructure/durable/jsonl_durable_storage.dart',
      sqliteStorageImport:
          '../infrastructure/durable/sqlite_durable_storage.dart',
    ).withContract(spec.diContract).copyWith(durableBackends: durableBackends);
    final files = <String, String>{};
    for (final artifact in artifacts) {
      if (artifact == DiArtifact.zuraffaBootstrap) {
        // The split root + part emission (#1878) on the package/self-host
        // path; the single-file view stays behind `emitBootstrap`.
        files.addAll(emitBootstrapFiles(bootstrapSpec, coreVersion));
      } else {
        files['lib/src/di/${_moduleStem(artifact)}.dart'] = _emitArtifact(
          bootstrapSpec,
          coreVersion,
          artifact,
        );
      }
    }
    if (artifacts.contains(DiArtifact.zuraffaBootstrap)) {
      final storage = const DurableStorageFactory();
      if (bootstrapSpec.emitsJsonlStorage) {
        // The jsonl backend emits as a root + part files (#1871); spread the
        // split under the durable directory so the parts sit in their own
        // subdirectory and their `part of` resolves.
        files.addAll(
          storage
              .emitJsonlDurableStorageFiles(coreVersion: coreVersion)
              .map((key, value) => MapEntry('$_durableDir/$key', value)),
        );
      }
      if (bootstrapSpec.emitsSqliteStorage) {
        // The sqlite backend emits as a root + part files (#1864/#1868);
        // spread the split under the durable directory so the parts sit in
        // their own subdirectory and their `part of` resolves.
        files.addAll(
          storage
              .emitSqliteDurableStorageFiles(coreVersion: coreVersion)
              .map((key, value) => MapEntry('$_durableDir/$key', value)),
        );
      }
    }
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  String _moduleStem(DiArtifact artifact) => switch (artifact) {
    DiArtifact.zfaContainer => 'zfa_container',
    DiArtifact.zuraffaBootstrap => 'zuraffa_bootstrap',
  };

  /// Emits one DI artifact library with the `proof.v2` provenance header.
  String _emitArtifact(
    DiBootstrapSpec spec,
    String coreVersion,
    DiArtifact artifact,
  ) {
    final library = switch (artifact) {
      DiArtifact.zfaContainer => Library((lib) {
        lib.directives.addAll(<Directive>[
          Directive.import(_coreUrl),
          // The adapter/outbox maps are bounded by `ZorphyEntityBase`, which
          // the kernel does not re-export.
          Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
        ]);
        lib.body.add(_containerClass());
      }),
      DiArtifact.zuraffaBootstrap => _bootstrapLibrary(spec, coreVersion),
    };
    final header =
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
        '// proof.v2 | package:zuraffa | layer:3 | '
        'source:zuraffa_core@$coreVersion';
    return '$header\n\n${CodeBuilderFactory.emit(library)}';
  }

  /// The directives the emitted library imports: only what it names, so the
  /// output carries no `unused_import` under `--fatal-infos`.
  ///
  /// `durable.dart` is strictly isolated from the runtime kernel by contract,
  /// but the resume sweep and startup report name `Result`, `AppFailure`,
  /// `ZfaTaskRecoveryOutcome` and `ZfaContext`, so both are imported.
  /// `zorphy_annotation` supplies `ZorphyIntentBase` for the
  /// supervised-intent type arguments.
  ///
  /// One import per URI: a library imported twice is a finding, and the
  /// container's `show` combinator must not be shadowed by a later plain
  /// entry for the same URI.
  List<Directive> _imports(DiBootstrapSpec spec) {
    final shows = <String, List<String>?>{};
    void add(String uri, {List<String>? show}) {
      if (show == null) {
        shows.putIfAbsent(uri, () => null);
        return;
      }
      // ONE import per URI: a later `show` unions with the earlier one instead
      // of shadowing it, so two types from the same library both stay in scope.
      shows[uri] = <String>{...?shows[uri], ...show}.toList();
    }

    add('dart:async');
    // `dart:io` is read only by the file-backed storage wiring (`File(...)`),
    // so an in-memory-only emission must not import it: `dart analyze
    // --fatal-infos` reports an unused import otherwise.
    if (spec.emitsJsonlStorage || spec.emitsSqliteStorage) add('dart:io');
    add('package:zorphy_annotation/zorphy_annotation.dart');
    add('package:zuraffa_core/durable.dart');
    add('package:zuraffa_core/runtime.dart');
    add(
      spec.processOwnerImport,
      show: <String>['ProcessIdempotencyOwnerProvider'],
    );
    if (spec.emitsJsonlStorage) add(spec.jsonlStorageImport);
    if (spec.emitsSqliteStorage) add(spec.sqliteStorageImport);
    // The host's ONE connection is passed through as a `Database`, so the
    // bootstrap names the driver type the storage already imports (#782).
    if (spec.emitsSqliteStorage) add('package:sqlite3/sqlite3.dart');
    for (final useCase in spec.durableUseCases) {
      add(useCase.importUri);
    }
    for (final intent in spec.supervisedIntents) {
      intent.importUris.forEach(add);
    }
    for (final reaction in spec.reactions) {
      add(reaction.importUri);
    }
    spec.extraImports.forEach(add);
    if (!spec.includeContainer) {
      // `show`: the container's library (the sibling artifact, or the kernel
      // barrel an app names) exports far more than the one type the bootstrap
      // consumes, and a name it shares with `zuraffa_core` would make every
      // bare use ambiguous.
      add(spec.containerImport, show: <String>['ZfaContainer']);
    }
    return <Directive>[
      for (final entry in shows.entries)
        Directive.import(entry.key, show: entry.value ?? const <String>[]),
    ];
  }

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

  /// The runtime members every bootstrap exposes, in declaration order.
  ///
  /// The private name is the constructor parameter; the public name is what
  /// the application reads. `_closeStorage` has no public getter — it is only
  /// ever invoked by [DiBootstrapFactory]'s emitted `dispose`.
  static const List<({String name, String type})> _runtimeFields =
      <({String name, String type})>[
        (name: 'taskStorage', type: 'ZfaTaskStorage'),
        (name: 'idempotencyStorage', type: 'ZfaIdempotencyStorage'),
        (name: 'journalStorage', type: 'ZfaJournalStorage'),
        (name: 'outboxStorage', type: 'ZfaOutboxStorage'),
        (name: 'taskRegistry', type: 'ZfaTaskRegistry'),
        (name: 'taskRunner', type: 'ZfaTaskRunner'),
        (name: 'idempotencyStore', type: 'ZfaIdempotencyStore'),
        (name: 'intentRegistry', type: 'ZfaIntentRegistry'),
        (name: 'walJournal', type: 'ZfaWalJournal'),
        (name: 'supervisor', type: 'ZfaSupervisor'),
      ];

  /// The instance fields of [ZuraffaBootstrap], in declaration order.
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
      ..._runtimeFields,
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
              ..._runtimeFields,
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

  /// The path of the part file the split zuraffa_bootstrap root emits (#1878).
  static const String _bootstrapPartPath =
      'lib/src/di/zuraffa_bootstrap/lifecycle.dart';

  /// The private state base of the split emission: every instance field of
  /// [ZuraffaBootstrap] plus the full constructor that binds them. The
  /// lifecycle mixin constrains on this base and reads its fields unqualified
  /// (same library), and the root class stays a thin shell around its statics.
  Class _buildStateBase(DiBootstrapSpec spec, String coreVersion) => Class((b) {
    b
      ..name = '_BootstrapState'
      ..docs.add(
        '/// The shared state of [ZuraffaBootstrap], hoisted out of the '
        'facade so the emission splits into a root plus part files '
        '(#1878). The lifecycle mixin constrains on this base and reads '
        'its fields unqualified.',
      )
      ..fields.addAll(_bootstrapInstanceFields(spec, coreVersion))
      ..constructors.add(_fullBootstrapCtor(spec, coreVersion));
  });

  /// The root class of the split emission: the public statics, the static
  /// `expectedDurableTaskNames` const and a constructor that forwards to
  /// [_BootstrapState]. The instance methods live in [_BootstrapLifecyclePart]
  /// (a part), not here; statics cannot move into a mixin (#1871), so they
  /// stay on the root class and the public API is unchanged.
  Class _buildBootstrapClass(DiBootstrapSpec spec, String coreVersion) =>
      Class((b) {
        b
          ..name = spec.className
          ..modifier = ClassModifier.final$
          ..extend = refer('_BootstrapState')
          ..mixins.add(refer('_BootstrapLifecyclePart'))
          ..fields.addAll(<Field>[_expectedTaskNamesField(spec)])
          ..constructors.add(_forwardingBootstrapCtor(spec, coreVersion))
          ..methods.addAll(_staticBootstrapMethods(spec, coreVersion));
      });

  /// The lifecycle mixin of the split emission: the six instance methods of
  /// [ZuraffaBootstrap], constrained on the state base so they read its
  /// private fields unqualified. None of them overrides a base member, so no
  /// `override` annotation is needed (the #1871 storage mixins strip one
  /// because they implement interfaces; these do not).
  Mixin _buildLifecycleMixin(String coreVersion) => Mixin(
    (m) => m
      ..name = '_BootstrapLifecyclePart'
      ..on = refer('_BootstrapState')
      ..docs.add(
        '/// The instance members of [ZuraffaBootstrap] that are not '
        'static: the container getter, supervision, use-case '
        'registration, the cache pipeline, the sync worker and the '
        'idempotent dispose (#1878).',
      )
      ..methods.addAll(_instanceBootstrapMethods(coreVersion)),
  );

  /// The two libraries of the split zuraffa_bootstrap emission: the root
  /// (`lib/src/di/zuraffa_bootstrap.dart`) and the part
  /// (`lib/src/di/zuraffa_bootstrap/lifecycle.dart`). The kernel module
  /// contract and the startup report travel in the part; the container, when
  /// the spec includes one, stays in the root beside the facade class.
  ({Library root, Library part}) _bootstrapSplitLibraries(
    DiBootstrapSpec spec,
    String coreVersion,
  ) {
    final root = Library((lib) {
      lib.directives.addAll(_imports(spec));
      lib.directives.add(Directive.part('zuraffa_bootstrap/lifecycle.dart'));
      lib.body.addAll(<Spec>[
        _buildBootstrapClass(spec, coreVersion),
        if (spec.includeContainer) _containerClass(),
      ]);
    });
    final part = Library((lib) {
      lib.directives.add(Directive.partOf('../zuraffa_bootstrap.dart'));
      lib.body.addAll(<Spec>[
        _buildStateBase(spec, coreVersion),
        _buildLifecycleMixin(coreVersion),
        if (!kernelShipsModuleContract(coreVersion)) _moduleClass(),
        _startupReportClass(),
      ]);
    });
    return (root: root, part: part);
  }

  /// Emits the split zuraffa_bootstrap as root + part files, each carrying
  /// the proof.v2 header (#1878). This replaces the single-file emission on
  /// the `emit` (package/self-host) path — the path `arrrrny/zuraffa` re-emits
  /// and the self-host verify byte-locks. `emitBootstrap` keeps the merged
  /// single file for app composition and the existing unit tests; the split
  /// is the canonical package emission and the two are the pure move of each
  /// other.
  Map<String, String> emitBootstrapFiles(
    DiBootstrapSpec spec,
    String coreVersion,
  ) {
    final libs = _bootstrapSplitLibraries(spec, coreVersion);
    final formatter = DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
    );
    String render(Library lib) =>
        formatter.format(CodeBuilderFactory.emit(lib));
    final header =
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
        '// proof.v2 | package:zuraffa | layer:3 | '
        'source:zuraffa_core@$coreVersion';
    return <String, String>{
      'lib/src/di/zuraffa_bootstrap.dart': '$header\n\n${render(libs.root)}',
      _bootstrapPartPath: '$header\n\n${render(libs.part)}',
    };
  }
}
