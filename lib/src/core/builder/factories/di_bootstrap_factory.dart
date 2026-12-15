/// The consumer-app bootstrap-axis factory (action plan 1, #106).
///
/// [DiBootstrapFactory] emits `ZuraffaBootstrap` — the composition root a
/// durable application starts from — as pure `code_builder` output. It wires:
///
///  * single-owner durable storage (`JsonlDurableStorage` /
///    `SqliteDurableStorage`, or core's in-memory doubles) through an
///    exhaustive `switch` over the sealed `ZfaPersistenceDescriptor`
///    (#76 rows 6 and 8);
///  * `ZfaTaskRegistry` + `ZfaTaskRunner` with a startup completeness
///    verification and a `resumeAll` recovery sweep (#79);
///  * `ZfaIdempotencyStore.compactOlderThan(...)` TTL cleanup;
///  * `ZfaIntentRegistry` + `ZfaWalJournal` + `ZfaSupervisor.recover(...)`
///    crash-safe WAL replay.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and rejects an `*Impl` name with an [ArgumentError].
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart' hide Field;
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../version.dart';
import '../../transaction/file_operation.dart';
import '../code_builder_factory.dart';

// Prefixed: the spec's own `useCaseClassName` getter would shadow the
// same-named rule function inside this library.
import '../shared/kernel_barrels.dart';
import '../shared/naming.dart' as naming;
import 'durable_storage_factory.dart';

part 'di_bootstrap_factory.zorphy.dart';

/// The two DI & bootstrap artifacts the package emitter plans.
enum DiArtifact {
  /// Typed service locator container.
  zfaContainer,

  /// Application bootstrap & lifecycle supervisor.
  zuraffaBootstrap,
}

/// One durable use case the emitted bootstrap instantiates and registers.
@immutable
@ZorphyValue()
class $DurableUseCaseBindingSpec {
  /// Creates a binding for the use case named [useCaseName].
  const $DurableUseCaseBindingSpec({
    required this.useCaseName,
    required this.fieldName,
    required this.importUri,
    this.constructorArgs = const <String, String>{},
  });

  /// The durable task name the registry hydrates by.
  ///
  /// Either spelling is accepted: a name that already carries the `UseCase`
  /// suffix is passed through [taskName] unchanged, so both
  /// `UpdateProduct` and `UpdateProductUseCase` bind the same class, helper and
  /// task id.
  final String useCaseName;

  /// The field and `initialize` parameter name for the use case instance.
  final String fieldName;

  /// The library declaring the use case class and its register helper.
  final String importUri;

  /// Extra named arguments forwarded to the use case constructor, keyed by
  /// parameter name and valued as a Dart expression over `initialize`'s
  /// external dependencies.
  final Map<String, String> constructorArgs;
}

/// The derived names a [DurableUseCaseBindingSpec] carries.
extension DurableUseCaseBindingNames on DurableUseCaseBindingSpec {
  /// The emitted class name: [useCaseName] with exactly one `UseCase` suffix.
  ///
  /// Shares the `naming.dart` rule (`useCaseClassName`) with the plugin
  /// and the `code_builder` factory, so a binding built from either spelling
  /// names the class the use-case library declares (zuraffa_codegen#171).
  String get useCaseClassName => naming.useCaseClassName(useCaseName);

  /// `register<taskName>DurableTask`, the helper the emitter declares.
  String get registerFunctionName =>
      'register${naming.useCaseTaskName(useCaseName)}DurableTask';

  /// The durable task name the registry hydrates by: [useCaseName] without its
  /// `UseCase` suffix, matching the `taskName` the generated use case declares.
  String get taskName => naming.useCaseTaskName(useCaseName);
}

/// One supervised intent the emitted bootstrap binds to the supervisor.
@immutable
@ZorphyValue()
class $SupervisedIntentBindingSpec {
  /// Creates a binding of [useCaseType] under [intentName].
  const $SupervisedIntentBindingSpec({
    required this.intentName,
    required this.intentType,
    required this.outputType,
    required this.useCaseParamName,
    required this.useCaseType,
    this.importUris = const <String>[],
  });

  /// The journal intent name recovery rehydrates by.
  final String intentName;

  /// The Zorphy intent type decoded from the journal wire.
  final String intentType;

  /// The use case's output type.
  final String outputType;

  /// The `initialize` parameter supplying the use case instance.
  final String useCaseParamName;

  /// The use case's static type.
  final String useCaseType;

  /// The libraries declaring [intentType] and [outputType].
  final List<String> importUris;
}

/// One reaction the emitted bootstrap registers on its [ZfaReactionBus].
@immutable
@ZorphyValue()
class $ReactionBindingSpec {
  /// Creates a reaction binding.
  const $ReactionBindingSpec({
    required this.inputType,
    required this.outputType,
    required this.reactionId,
    required this.toIntent,
    required this.importUri,
    this.maxDepth,
    this.retryKey,
  });

  /// The consumed event or intent type (`I` in `onSuccess<I, O>`).
  final String inputType;

  /// The type the consumed hop produced (`O` in `onSuccess<I, O>`).
  final String outputType;

  /// The causal name of the hop.
  final String reactionId;

  /// The intent expression the reaction emits, over `event` and `outcome`.
  final String toIntent;

  /// The library declaring the reaction's types and intent.
  final String importUri;

  /// The reaction's own hop bound, or `null` for the bus default.
  final int? maxDepth;

  /// The expression making one attempt distinct, or `null` for intent identity.
  final String? retryKey;
}

/// Specification for the `ZuraffaBootstrap` this factory produces.
@immutable
final class DiBootstrapSpec {
  /// Creates a bootstrap spec.
  const DiBootstrapSpec({
    this.className = 'ZuraffaBootstrap',
    this.jsonlStorageImport = 'jsonl_durable_storage.dart',
    this.sqliteStorageImport = 'sqlite_durable_storage.dart',
    this.durableUseCases = const <DurableUseCaseBindingSpec>[],
    this.supervisedIntents = const <SupervisedIntentBindingSpec>[],
    this.reactions = const <ReactionBindingSpec>[],
    this.externalDependencies = const <String, String>{},
    this.extraImports = const <String>[],
    this.defaultIdempotencyTtl = const Duration(hours: 24),
    this.singletonPolicy = const ZfaSingletonPolicy.eager(),
    this.recoveryPolicy = const ZfaRecoveryPolicy.recoverOnStartup(),
    this.includeContainer = true,
    this.containerImport = 'zfa_container.dart',
    this.durableBackends = DurableStorageBackend.all,
  });

  /// The emitted class name; a PascalCase identifier without `Impl`.
  final String className;

  /// The import declaring `JsonlDurableStorage`.
  final String jsonlStorageImport;

  /// The import declaring `SqliteDurableStorage`.
  final String sqliteStorageImport;

  /// The durable storage backends this bootstrap ships (zuraffa_codegen#619).
  ///
  /// The exhaustive `switch (persistence)` over the kernel's sealed
  /// `ZfaPersistenceDescriptor` always names every leaf, but a backend outside
  /// this set has no emitted storage class: its arm throws a typed
  /// `AppFailure.storage` with an actionable `--> fix:` instead of naming a
  /// class the facade does not carry. Defaulting to every backend keeps the
  /// full-facade emission byte-identical.
  final Set<DurableStorageBackend> durableBackends;

  /// Whether the JSON-lines durable storage is part of this bootstrap.
  bool get emitsJsonlStorage =>
      durableBackends.contains(DurableStorageBackend.jsonl);

  /// Whether the sqlite durable storage is part of this bootstrap.
  bool get emitsSqliteStorage =>
      durableBackends.contains(DurableStorageBackend.sqlite);

  /// The durable use cases to instantiate, register and expose.
  final List<DurableUseCaseBindingSpec> durableUseCases;

  /// The supervised intents to bind to the supervisor.
  final List<SupervisedIntentBindingSpec> supervisedIntents;

  /// The reactions to register on the bootstrap's reaction bus.
  final List<ReactionBindingSpec> reactions;

  /// Required named `initialize` parameters, keyed by name and valued by
  /// the parameter's type. They are the external dependencies the use case
  /// constructor arguments and the app reference.
  final Map<String, String> externalDependencies;

  /// Extra URIs the emitted library imports.
  final List<String> extraImports;

  /// The default TTL committed idempotency records are compacted after.
  final Duration defaultIdempotencyTtl;

  /// The singleton policy the emitted `run` defaults to (ZFC-D1).
  ///
  /// A policy value, never a behavioural `bool`: the emitted `switch` over it
  /// is exhaustive, so a third policy cannot be added without revisiting the
  /// composition root.
  final ZfaSingletonPolicy singletonPolicy;

  /// The recovery policy the emitted `run` defaults to (ZFC-D1).
  final ZfaRecoveryPolicy recoveryPolicy;

  /// Whether the emitted bootstrap library declares [ZfaContainer] itself.
  ///
  /// The package emitter writes the container as its own artifact and imports
  /// it, so it sets this to `false`; an application receives one bootstrap
  /// library and points [containerImport] at the kernel barrel instead, so
  /// the bootstrap and its generated DI registrations share ONE
  /// [ZfaContainer] type.
  final bool includeContainer;

  /// The import declaring [ZfaContainer] when [includeContainer] is `false`.
  ///
  /// Defaults to the sibling `zfa_container.dart` artifact the package
  /// emitter writes. A consumer app points it at the kernel barrel
  /// (`package:zuraffa/zuraffa.dart`) so `bootstrap.container` is the same
  /// type a generated registration takes (arrrrny/zuraffa#2437).
  final String containerImport;

  /// This spec with the named fields replaced.
  ///
  /// It is the spec's ONE field-propagation site: every derived spec goes
  /// through it, so a field added to this class is added here once instead of
  /// in each derived-spec method that would otherwise silently drop it.
  DiBootstrapSpec copyWith({
    String? className,
    String? jsonlStorageImport,
    String? sqliteStorageImport,
    List<DurableUseCaseBindingSpec>? durableUseCases,
    List<SupervisedIntentBindingSpec>? supervisedIntents,
    List<ReactionBindingSpec>? reactions,
    Map<String, String>? externalDependencies,
    List<String>? extraImports,
    Duration? defaultIdempotencyTtl,
    ZfaSingletonPolicy? singletonPolicy,
    ZfaRecoveryPolicy? recoveryPolicy,
    bool? includeContainer,
    String? containerImport,
    Set<DurableStorageBackend>? durableBackends,
  }) => DiBootstrapSpec(
    className: className ?? this.className,
    jsonlStorageImport: jsonlStorageImport ?? this.jsonlStorageImport,
    sqliteStorageImport: sqliteStorageImport ?? this.sqliteStorageImport,
    durableBackends: durableBackends ?? this.durableBackends,
    durableUseCases: durableUseCases ?? this.durableUseCases,
    supervisedIntents: supervisedIntents ?? this.supervisedIntents,
    reactions: reactions ?? this.reactions,
    externalDependencies: externalDependencies ?? this.externalDependencies,
    extraImports: extraImports ?? this.extraImports,
    defaultIdempotencyTtl: defaultIdempotencyTtl ?? this.defaultIdempotencyTtl,
    singletonPolicy: singletonPolicy ?? this.singletonPolicy,
    recoveryPolicy: recoveryPolicy ?? this.recoveryPolicy,
    includeContainer: includeContainer ?? this.includeContainer,
    containerImport: containerImport ?? this.containerImport,
  );

  /// This spec with its policy defaults taken from a self-host contract.
  DiBootstrapSpec withContract(ZfaDiBootstrapDescriptor contract) => copyWith(
    singletonPolicy: contract.singletonPolicy,
    recoveryPolicy: contract.recoveryPolicy,
  );
}

/// AST-based generator emitting `ZuraffaBootstrap` (#106) via `code_builder`.
final class DiBootstrapFactory {
  /// Creates a factory that formats output with [formatter].
  const DiBootstrapFactory({DartFormatter? formatter}) : _formatter = formatter;

  final DartFormatter? _formatter;

  /// Emits formatted Dart source for [spec].
  ///
  /// [coreVersion] is the kernel this emission targets. It decides whether the
  /// bootstrap declares the module lifecycle contract or inherits the kernel's:
  /// `zuraffa_core` 8.0.0-dev.34 ships `ZfaModule` (zuraffa_core#291), and a
  /// generated second declaration of the same name makes any consumer that
  /// imports both the generated bootstrap and `zuraffa_core/durable.dart` fail
  /// to compile.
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
      _processOwnerClass(),
      _processOwnerIdFunction(),
      _cachedBootIdField(),
      _bootIdFunction(),
      _readBootIdFunction(),
      _startupReportClass(),
    ]);
  });

  /// Formats [source] with the configured formatter.
  String _format(String source) =>
      (_formatter ??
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
      jsonlStorageImport:
          '../infrastructure/durable/jsonl_durable_storage.dart',
      sqliteStorageImport:
          '../infrastructure/durable/sqlite_durable_storage.dart',
    ).withContract(spec.diContract).copyWith(durableBackends: durableBackends);
    final files = <String, String>{
      for (final artifact in artifacts)
        'lib/src/di/${_moduleStem(artifact)}.dart': _emitArtifact(
          bootstrapSpec,
          coreVersion,
          artifact,
        ),
    };
    if (artifacts.contains(DiArtifact.zuraffaBootstrap)) {
      final storage = const DurableStorageFactory();
      if (bootstrapSpec.emitsJsonlStorage) {
        files['$_durableDir/jsonl_durable_storage.dart'] = storage
            .emitJsonlDurableStorage(coreVersion: coreVersion);
      }
      if (bootstrapSpec.emitsSqliteStorage) {
        files['$_durableDir/sqlite_durable_storage.dart'] = storage
            .emitSqliteDurableStorage(coreVersion: coreVersion);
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
      shows[uri] = show ?? shows[uri];
    }

    add('dart:async');
    add('dart:io');
    add('package:zorphy_annotation/zorphy_annotation.dart');
    add('package:zuraffa_core/durable.dart');
    add('package:zuraffa_core/runtime.dart');
    if (spec.emitsJsonlStorage) add(spec.jsonlStorageImport);
    if (spec.emitsSqliteStorage) add(spec.sqliteStorageImport);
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

  Class _buildClass(DiBootstrapSpec spec, String coreVersion) => Class((b) {
    final useCaseFields = <({String name, String type})>[
      for (final useCase in spec.durableUseCases)
        (name: useCase.fieldName, type: useCase.useCaseClassName),
    ];
    final allFields = <({String name, String type})>[
      ..._runtimeFields,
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
      ..fields.add(
        _finalField('_closeSyncTransport', 'Future<void> Function()?'),
      )
      ..fields.add(_finalField('_storeAdapters', 'List<ZfaStoreAdapter>'))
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
      // Q26: recovery outcomes are retained for the application to inspect.
      ..fields.add(
        _finalField('startupTaskRecoveryResults', 'List<ZfaTaskResumeOutcome>'),
      )
      // #154/#233: the typed projection a UI reads instead of an untyped bag.
      ..fields.add(_finalField('startupReport', 'ZfaStartupReport'))
      ..fields.add(_finalField('syncTransport', 'ZfaSyncTransport?'))
      ..fields.add(_finalField('cachePolicy', 'CachePolicy?'))
      ..fields.addAll(<Field>[
        if (kernelShipsModuleContract(coreVersion))
          _finalField('failureClassifier', 'ZfaFailureClassifier<AppFailure>?'),
      ])
      ..constructors.add(
        Constructor((c) {
          c
            ..name = '_'
            ..requiredParameters.addAll(<Parameter>[
              _param('container', 'ZfaContainer'),
              _param('registry', 'ZfaTypeRegistry'),
            ])
            ..optionalParameters.addAll(
              allFields.map((f) => _namedThis(f.name)),
            )
            ..optionalParameters.addAll(<Parameter>[
              // A public-named parameter, not `this._closeStorage`: a
              // private-named parameter is a language experiment, so the
              // private field is assigned from the initializer list instead.
              Parameter((p) {
                p
                  ..name = 'closeStorage'
                  ..named = true
                  ..required = true
                  ..type = refer('Future<void> Function()');
              }),
              Parameter((p) {
                p
                  ..name = 'closeSyncTransport'
                  ..named = true
                  ..type = refer('Future<void> Function()?');
              }),
              Parameter((p) {
                p
                  ..name = 'storeAdapters'
                  ..named = true
                  ..required = true
                  ..type = refer('List<ZfaStoreAdapter>');
              }),
              _namedThis('startupTaskRecoveryResults'),
              _namedThis('startupReport'),
              _namedThis('syncTransport'),
              _namedThis('cachePolicy'),
              if (kernelShipsModuleContract(coreVersion))
                _namedThis('failureClassifier'),
              Parameter((p) {
                p
                  ..name = 'startedModules'
                  ..named = true
                  ..required = true
                  ..type = refer('List<ZfaModule>');
              }),
            ])
            ..initializers.addAll(const <Code>[
              Code('_container = container'),
              Code('_registry = registry'),
              Code('_closeStorage = closeStorage'),
              Code('_closeSyncTransport = closeSyncTransport'),
              Code('_storeAdapters = storeAdapters'),
              Code('_startedModules = startedModules'),
            ]);
        }),
      )
      ..methods.addAll(<Method>[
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
        _disposeMethod(),
      ]);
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
        ..type = refer('ZfaSyncTransport?');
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
    if (spec.emitsSqliteStorage)
      Parameter((p) {
        p
          ..name = 'sqliteDatabasePath'
          ..named = true
          ..type = refer('String')
          ..defaultTo = literalString('zuraffa_durable.db').code;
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
        "      final jsonlFile = File(directoryPath + '/zuraffa_durable.jsonl');",
        '      final jsonlStorage = await JsonlDurableStorage.open(jsonlFile);',
        '      taskStorage = jsonlStorage;',
        '      idempotencyStorage = jsonlStorage;',
        '      journalStorage = jsonlStorage;',
        '      outboxStorage = jsonlStorage;',
        '      closeStorage = jsonlStorage.close;',
      ] else ...<String>[
        '      throw AppFailure.storage(',
        "        message: 'FileWalPersistenceDescriptor does not support ' +",
        "            'single-owner durable storage in this facade ' +",
        "            '--> fix: select the file_wal persistence backend.',",
        "        code: 'storage.unsupported_backend',",
        '      );',
      ],
      '    case SqlitePersistenceDescriptor():',
      if (spec.emitsSqliteStorage) ...<String>[
        '      final dbFile = File(sqliteDatabasePath);',
        '      final sqliteStorage = await SqliteDurableStorage.open(dbFile);',
        '      taskStorage = sqliteStorage;',
        '      idempotencyStorage = sqliteStorage;',
        '      journalStorage = sqliteStorage;',
        '      outboxStorage = sqliteStorage;',
        '      closeStorage = sqliteStorage.close;',
      ] else ...<String>[
        '      throw AppFailure.storage(',
        "        message: 'SqlitePersistenceDescriptor does not support ' +",
        "            'single-owner durable storage in this facade ' +",
        "            '--> fix: select the sqlite persistence backend.',",
        "        code: 'storage.unsupported_backend',",
        '      );',
      ],
      '    case InMemoryPersistenceDescriptor():',
      '      taskStorage = InMemoryTaskStorage();',
      '      idempotencyStorage = InMemoryIdempotencyStorage();',
      '      journalStorage = InMemoryJournalStorage();',
      '      outboxStorage = InMemoryOutboxStorage();',
      '    case HiveCePersistenceDescriptor(:final boxName):',
      '      throw AppFailure.storage(',
      "        message: 'HiveCePersistenceDescriptor(\"' +",
      '            boxName +',
      "            '\") does not support single-owner durable storage ' +",
      "            '--> fix: configure FileWalPersistenceDescriptor or ' +",
      "            'SqlitePersistenceDescriptor.',",
      "        code: 'storage.unsupported_backend',",
      '      );',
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
      'try {',
      ..._runtimeWiringStatements(),
      ..._durableUseCaseStatements(spec),
      '  verifyTaskRegistryCompleteness(registeredTaskNames);',
      ..._supervisedIntentStatements(spec),
      '  registerUseCases?.call(supervisor);',
      // Hydration happens before the container's store is resolved, so a
      // consumer can never observe an exposed-but-empty store: the adapters load
      // first, then the container that holds them is constructed with the SAME
      // store they were hydrated into when the caller supplied one, and they are
      // registered onto it. A later `register<Entity>` reuses the adapter instead
      // of building a second handle over the same rows (zuraffa_codegen#393).
      '  var hydratedEntities = 0;',
      '  final hydratedAdapters = <ZfaStoreAdapter>[];',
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
      '      await _teardownModules(startedModules, closeStorage);',
      '      return Err<${spec.className}, AppFailure>(failure);',
      '    }',
      '  }',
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
      for (final field in _runtimeFields) '      ${field.name}: ${field.name},',
      for (final useCase in spec.durableUseCases)
        '      ${useCase.fieldName}: ${useCase.fieldName},',
      '      startedModules: startedModules,',
      '      startupTaskRecoveryResults: resumeOutcomes,',
      '      startupReport: startupReport,',
      '      syncTransport: sync,',
      '      cachePolicy: cache,',
      if (hasModuleContract) '      failureClassifier: failureClassifier,',
      '      closeStorage: closeStorage,',
      '      closeSyncTransport: closeSyncTransport,',
      '      storeAdapters: hydratedAdapters,',
      '    ),',
      '  );',
      '} on Object catch (error, stackTrace) {',
      '  await _teardownModules(startedModules, closeStorage);',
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
  /// `IdempotencyOwnerService.ownerId` from the same [_processOwnerClass]
  /// instance, so a host-supplied `ownerId` reaches them together and a
  /// diagnostic can correlate the two leases. Without one the owner derives
  /// `<host>-<pid>-<bootId>` (#493), so two processes never collide on a bare
  /// pid.
  List<String> _runtimeWiringStatements() => <String>[
    '  final owner = _ProcessOwner(ownerId ?? _processOwnerId());',
    '  final taskRegistry = ZfaTaskRegistry();',
    '  final taskRunner = ZfaTaskRunner(',
    '    storage: taskStorage,',
    '    registry: taskRegistry,',
    '    ownerId: owner.ownerId,',
    '  );',
    '  final idempotencyStore = ZfaIdempotencyStore(',
    '    storage: idempotencyStorage,',
    '    ownerId: owner.ownerId,',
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
      '    reactionId: ${_quote(reaction.reactionId)},',
      if (reaction.maxDepth != null) '    maxDepth: ${reaction.maxDepth},',
      if (reaction.retryKey != null)
        '    retryKey: (event, outcome) => ${reaction.retryKey},',
      '  );',
    ],
  ];

  /// [value] as a single-quoted Dart string literal.
  static String _quote(String value) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\n', r'\n');
    return "'$escaped'";
  }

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

  List<String> _verifyBody(DiBootstrapSpec spec) => <String>[
    'final missing = expectedDurableTaskNames',
    '    .where((name) => !registeredTaskNames.contains(name))',
    '    .toList(growable: false);',
    'if (missing.isNotEmpty) {',
    '  throw AppFailure.policyDenied(',
    "    message: 'Incomplete ZfaTaskRegistry registration; missing durable ' +",
    "        'task hydrators: ' +",
    "        missing.join(', ') +",
    "        ' --> fix: invoke register<Name>DurableTask(taskRegistry, ' +",
    "        'useCase) for every declared durable use case (bootstrap: ' +",
    "        '${spec.className}).',",
    "    code: 'bootstrap.task_registry_incomplete',",
    '  );',
    '}',
  ];

  /// `dispose` releases the single-owner storage lock at most once.
  ///
  /// Oracle Guardrail 3: `ZuraffaAppRunner` may call it before a retry and
  /// `State.dispose()` calls it again, so the second call must be a clean
  /// no-op rather than a double close.
  /// `dispose` unwinds the started modules in reverse order and releases the
  /// single-owner storage lock.
  ///
  /// Strictly idempotent: a second call is a clean no-op, so a runner may call
  /// it before a retry and again from `State.dispose()` without double-stopping
  /// a module or double-closing storage.
  Method _disposeMethod() => Method((m) {
    m
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        '_disposed = true;\n'
        'for (final module in _startedModules.reversed) {\n'
        '  try {\n'
        '    await module.stop();\n'
        '  } on Object {\n'
        '    // Isolated: one failing stop must not skip the rest.\n'
        '  }\n'
        '}\n'
        'final closeSyncTransport = _closeSyncTransport;\n'
        'if (closeSyncTransport != null) {\n'
        '  try {\n'
        '    await closeSyncTransport();\n'
        '  } on Object {\n'
        '    // Isolated: a transport that fails to close must not skip\n'
        '    // the container adapters or the storage lock.\n'
        '  }\n'
        '}\n'
        'for (final adapter in _storeAdapters) {\n'
        '  try {\n'
        '    await adapter.dispose();\n'
        '  } on Object {\n'
        '    // Isolated: one failing adapter must not skip the rest.\n'
        '  }\n'
        '}\n'
        'try {\n'
        '  // The adapters above are already disposed (idempotent); this\n'
        '  // drops the container\'s own references to them.\n'
        '  await _container.dispose();\n'
        '} on Object {\n'
        '  // Isolated: a container that fails to dispose must not skip\n'
        '  // the storage lock.\n'
        '}\n'
        'await _closeStorage();',
      );
  });

  /// Orders the declared modules topologically by `id` / `dependsOn`.
  Method _sortModulesMethod() => Method((m) {
    m
      ..docs.add(
        '/// Orders [modules] so every dependency starts before its dependents.\n'
        '///\n'
        '/// A duplicate id, a `dependsOn` naming no declared module, or a\n'
        '/// dependency cycle is a typed [AppFailure], never a raw throw.',
      )
      ..name = '_sortModules'
      ..static = true
      ..returns = refer('Result<List<ZfaModule>, AppFailure>')
      ..requiredParameters.add(_param('modules', 'List<ZfaModule>'))
      ..body = const Code(
        'final byId = <String, ZfaModule>{};\n'
        'for (final module in modules) {\n'
        '  if (byId.containsKey(module.id)) {\n'
        '    return Err<List<ZfaModule>, AppFailure>(\n'
        '      _moduleFailure(\n'
        '        \'Duplicate ZfaModule id "\' + module.id + \'"\',\n'
        '        \'bootstrap.module_duplicate_id\',\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '  byId[module.id] = module;\n'
        '}\n'
        'for (final module in modules) {\n'
        '  for (final dependency in module.dependsOn) {\n'
        '    if (!byId.containsKey(dependency)) {\n'
        '      return Err<List<ZfaModule>, AppFailure>(\n'
        '        _moduleFailure(\n'
        '          \'ZfaModule "\' +\n'
        '              module.id +\n'
        '              \'" depends on missing module "\' +\n'
        '              dependency +\n'
        '              \'"\',\n'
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
        '        \'ZfaModule dependency cycle through "\' + module.id + \'"\',\n'
        '        \'bootstrap.module_cycle\',\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '  for (final dependency in module.dependsOn) {\n'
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
        '  message: message +\n'
        '      \' --> fix: give every ZfaModule a unique id and declare \'\n'
        '      \'only existing ids in dependsOn.\',\n'
        '  code: code,\n'
        ');',
      );
  });

  /// Stops every module in [startedModules] in reverse start order, then
  /// releases the single-owner storage lock.
  ///
  /// ONE helper for both failure paths (a module start failure and a later
  /// wiring failure): the teardown cannot drift between the two catches, and
  /// the module whose `start()` failed is in the list, so its partial
  /// resources are released too (issue #597).
  Method _teardownModulesMethod() => Method((m) {
    m
      ..docs.add(
        '/// Stops every started module in reverse order, isolating a failing\n'
        '/// stop, then releases the single-owner storage lock.',
      )
      ..name = '_teardownModules'
      ..static = true
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(_param('startedModules', 'List<ZfaModule>'))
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

  /// The typed locator: a registry, a lazily-built store, the durable outbox
  /// storage handle, the reaction bus and the per-entity adapter/outbox maps.
  ///
  /// [ZfaSingletonPolicy] decides whether `store` is built up front (`eager`)
  /// or on first `requireStore` resolve (`lazy`); when lazy, it starts `null`
  /// and `requireStore` builds and caches it. A store the caller handed to
  /// `run(store:)` is used as-is under either policy (zuraffa_codegen#521).
  ///
  /// The two maps are the registration surface (zuraffa_codegen#393): an
  /// adapter is held ONCE per entity type, keyed by its descriptor's stable
  /// `typeName`, so a composition root that hydrates an adapter in
  /// `run(storeAdapters:)` and a `register<Entity>` unit that would resolve the
  /// same entity share one handle instead of opening a second over the rows.
  void _configureContainer(ClassBuilder b) {
    b
      ..fields.addAll(<Field>[
        _finalField('parent', 'ZfaContainer?'),
        _finalField('registry', 'ZfaTypeRegistry'),
        Field(
          (f) => f
            ..name = '_store'
            ..type = refer('ZfaStore?'),
        ),
        _finalField('outboxStorage', 'ZfaOutboxStorage'),
        _finalField('reactionBus', 'ZfaReactionBus'),
        Field(
          (f) => f
            ..name = '_services'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<Type, Object>')
            ..assignment = const Code('<Type, Object>{}'),
        ),
        Field(
          (f) => f
            ..name = '_storeAdapters'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Map<String, ZfaStoreAdapter<ZorphyEntityBase<Object?>>>',
            )
            ..assignment = const Code(
              '<String, ZfaStoreAdapter<ZorphyEntityBase<Object?>>>{}',
            ),
        ),
        Field(
          (f) => f
            ..name = '_syncOutboxes'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Map<String, ZfaSyncOutbox<ZorphyEntityBase<Object?>, Object?>>',
            )
            ..assignment = const Code(
              '<String, ZfaSyncOutbox<ZorphyEntityBase<Object?>, Object?>>{}',
            ),
        ),
        Field(
          (f) => f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll(<Parameter>[
              _namedParam('registry', 'ZfaTypeRegistry'),
              _namedParam('store', 'ZfaStore?'),
              _namedParam('outboxStorage', 'ZfaOutboxStorage'),
              _namedParam('reactionBus', 'ZfaReactionBus'),
              Parameter(
                (p) => p
                  ..name = 'parent'
                  ..named = true
                  ..type = refer('ZfaContainer?'),
              ),
            ])
            ..initializers.addAll(<Code>[
              refer('registry').assign(refer('registry')).code,
              refer('_store').assign(refer('store')).code,
              refer('outboxStorage').assign(refer('outboxStorage')).code,
              refer('reactionBus').assign(refer('reactionBus')).code,
              refer('parent').assign(refer('parent')).code,
            ]),
        ),
      )
      ..constructors.add(
        Constructor((c) {
          c
            ..name = 'child'
            ..factory = true
            ..docs.add(
              '/// A profile-scoped child: resolves everything [parent] holds\n'
              '/// and registers into its own overlay, so one profile\'s\n'
              '/// bindings never leak into the root or a sibling profile.',
            )
            ..requiredParameters.add(_param('parent', 'ZfaContainer'))
            ..body = const Code(
              'return ZfaContainer(\n'
              '  registry: parent.registry,\n'
              '  store: parent.store,\n'
              '  outboxStorage: parent.outboxStorage,\n'
              '  reactionBus: parent.reactionBus,\n'
              '  parent: parent,\n'
              ');',
            );
        }),
      )
      ..methods.addAll(<Method>[
        _storeGetterMethod(),
        _storeSetterMethod(),
        _requireStoreMethod(),
        _registerServiceMethod(),
        _resolveServiceMethod(),
        _requireServiceMethod(),
        _unregisterServiceMethod(),
        _registerStoreAdapterMethod(),
        _storeAdapterMethod(),
        _registerSyncOutboxMethod(),
        _syncOutboxMethod(),
        _disposeContainerMethod(),
      ]);
  }

  /// The effective store: this scope's own, else the nearest ancestor's.
  Method _storeGetterMethod() => Method(
    (m) => m
      ..name = 'store'
      ..type = MethodType.getter
      ..returns = refer('ZfaStore?')
      ..docs.add(
        '/// The store this scope resolves: its own, else the nearest\n'
        "/// ancestor's.",
      )
      ..body = const Code('return _store ?? parent?.store;'),
  );

  /// Rebinds this scope's own store handle.
  Method _storeSetterMethod() => Method(
    (m) => m
      ..name = 'store'
      ..type = MethodType.setter
      ..returns = refer('void')
      ..requiredParameters.add(_param('value', 'ZfaStore?'))
      ..body = const Code('_store = value;'),
  );

  /// The guarded `requireStore` accessor — throws [ZfaMisuseError] when the
  /// store is resolved before bootstrap, and builds the store on first resolve
  /// when bootstrap deferred it ([ZfaSingletonPolicy] is `lazy`).
  Method _requireStoreMethod() => Method(
    (m) => m
      ..name = 'requireStore'
      ..returns = refer('ZfaStore')
      ..body = Code(_requireStoreBody().join('\n')),
  );

  List<String> _requireStoreBody() => [
    'if (registry.typeNames.isEmpty) {',
    '  throw const ZfaMisuseError(',
    "    'ZfaContainer.store was resolved before bootstrap',",
    "    fixHint: 'Call ZuraffaBootstrap.run before resolving the store',",
    '  );',
    '}',
    'final existing = store;',
    'if (existing != null) {',
    '  return existing;',
    '}',
    'final parent = this.parent;',
    'if (parent != null) {',
    '  // A profile child never owns a store: the root store is the',
    '  // family one.',
    '  return parent.requireStore();',
    '}',
    'return _store = ZfaStore(registry: registry);',
  ];

  /// `register` binds any service under its static type (ZFA016's general DI
  /// seam): repositories, domain services, profile-scoped collaborators.
  Method _registerServiceMethod() => Method(
    (m) => m
      ..name = 'register'
      ..types.add(_objectTypeParameter())
      ..returns = refer('void')
      ..docs.add('/// Binds [service] under its static type [T] in this scope.')
      ..requiredParameters.add(_param('service', 'T'))
      ..body = const Code('_services[T] = service;'),
  );

  /// `resolve` reads this scope's binding, then walks to its ancestors.
  Method _resolveServiceMethod() => Method(
    (m) => m
      ..name = 'resolve'
      ..types.add(_objectTypeParameter())
      ..returns = refer('T?')
      ..docs.add(
        '/// The service bound under [T] in this scope or an ancestor,\n'
        '/// or `null` when none is.',
      )
      ..body = const Code(
        'final own = _services[T];\n'
        'if (own is T) {\n'
        '  return own;\n'
        '}\n'
        'return parent?.resolve<T>();',
      ),
  );

  /// `require` is [resolve] with a typed misuse error instead of `null`.
  Method _requireServiceMethod() => Method(
    (m) => m
      ..name = 'require'
      ..types.add(_objectTypeParameter())
      ..returns = refer('T')
      ..docs.add('/// The service bound under [T], or a [ZfaMisuseError].')
      ..body = const Code(
        'final service = resolve<T>();\n'
        'if (service == null) {\n'
        '  throw ZfaMisuseError(\n'
        "    'ZfaContainer has no \$T service registered',\n"
        "    fixHint: 'Register it with ZfaContainer.register before resolving',\n"
        '  );\n'
        '}\n'
        'return service;',
      ),
  );

  /// `unregister` drops this scope's binding only; an ancestor's stays.
  Method _unregisterServiceMethod() => Method(
    (m) => m
      ..name = 'unregister'
      ..types.add(_objectTypeParameter())
      ..returns = refer('void')
      ..docs.add(
        "/// Removes this scope's binding for [T]; an ancestor's stays\n"
        '/// visible.',
      )
      ..body = const Code('_services.remove(T);'),
  );

  /// `registerStoreAdapter` keeps ONE adapter per entity type on the container,
  /// keyed by the descriptor's stable `typeName` (AOT-safe: no `runtimeType`).
  Method _registerStoreAdapterMethod() => Method(
    (m) => m
      ..name = 'registerStoreAdapter'
      ..returns = refer('void')
      ..types.add(_entityTypeParameter())
      ..docs.add(
        '/// Registers [adapter] as the ONE adapter for its entity type.',
      )
      ..requiredParameters.add(_param('adapter', 'ZfaStoreAdapter<T>'))
      ..body = const Code(
        '_storeAdapters[adapter.descriptor.typeName] = adapter;',
      ),
  );

  /// The adapter registered for [descriptor]'s entity type, or `null`.
  Method _storeAdapterMethod() => Method(
    (m) => m
      ..name = 'storeAdapter'
      ..types.add(_entityTypeParameter())
      ..returns = refer('ZfaStoreAdapter<T>?')
      ..docs.add(
        "/// The adapter registered for [descriptor]'s entity type, or `null`\n"
        '/// when nothing registered one yet.',
      )
      ..requiredParameters.add(
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
      )
      ..body = const Code(
        'final adapter = _storeAdapters[descriptor.typeName];\n'
        'if (adapter is ZfaStoreAdapter<T>) {\n'
        '  return adapter;\n'
        '}\n'
        'return parent?.storeAdapter<T>(descriptor);',
      ),
  );

  /// `registerSyncOutbox` keeps ONE outbox per entity type on the container.
  Method _registerSyncOutboxMethod() => Method(
    (m) => m
      ..name = 'registerSyncOutbox'
      ..returns = refer('void')
      ..types.addAll(<TypeReference>[
        _entityTypeParameter(bound: 'ZorphyEntityBase<K>'),
        _keyTypeParameter(),
      ])
      ..docs.add(
        "/// Registers [outbox] as the ONE sync outbox for [descriptor]'s\n"
        '/// entity type.',
      )
      ..requiredParameters.addAll(<Parameter>[
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
        _param('outbox', 'ZfaSyncOutbox<T, K>'),
      ])
      ..body = const Code('_syncOutboxes[descriptor.typeName] = outbox;'),
  );

  /// The sync outbox registered for [descriptor]'s entity type, or `null`.
  Method _syncOutboxMethod() => Method(
    (m) => m
      ..name = 'syncOutbox'
      ..types.addAll(<TypeReference>[
        _entityTypeParameter(bound: 'ZorphyEntityBase<K>'),
        _keyTypeParameter(),
      ])
      ..returns = refer('ZfaSyncOutbox<T, K>?')
      ..docs.add(
        "/// The sync outbox registered for [descriptor]'s entity type, or\n"
        '/// `null` when nothing registered one yet.',
      )
      ..requiredParameters.add(
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
      )
      ..body = const Code(
        'final outbox = _syncOutboxes[descriptor.typeName];\n'
        'if (outbox is ZfaSyncOutbox<T, K>) {\n'
        '  return outbox;\n'
        '}\n'
        'return parent?.syncOutbox<T, K>(descriptor);',
      ),
  );

  /// Releases this scope's registered adapters and bindings.
  ///
  /// Idempotent and never throwing: an adapter that fails to dispose does not
  /// skip the rest. An ancestor scope is untouched, so a profile child is
  /// disposed before the root it resolves through.
  Method _disposeContainerMethod() => Method(
    (m) => m
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Releases the resources this scope registered, then clears it.\n'
        '///\n'
        '/// Idempotent, and one failing adapter does not skip the rest. An\n'
        '/// ancestor scope is untouched.',
      )
      ..body = const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        '_disposed = true;\n'
        'for (final adapter in _storeAdapters.values) {\n'
        '  try {\n'
        '    await adapter.dispose();\n'
        '  } on Object {\n'
        '    // Isolated: one failing adapter must not skip the rest.\n'
        '  }\n'
        '}\n'
        '_storeAdapters.clear();\n'
        '_syncOutboxes.clear();\n'
        '_services.clear();',
      ),
  );

  /// The `T` type parameter of the general service registry.
  TypeReference _objectTypeParameter() => TypeReference(
    (t) => t
      ..symbol = 'T'
      ..bound = refer('Object'),
  );

  /// The `T` type parameter every container registration/resolve method
  /// carries, bounded by [bound].
  TypeReference _entityTypeParameter({String bound = 'ZorphyEntityBase'}) =>
      TypeReference(
        (t) => t
          ..symbol = 'T'
          ..bound = refer(bound),
      );

  /// The principal-key type parameter `K` of the sync-outbox methods.
  TypeReference _keyTypeParameter() => TypeReference((t) => t..symbol = 'K');

  /// A required positional parameter of [type].
  Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  /// A required named parameter of [type].
  Parameter _namedParam(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type),
  );
}

// ---------------------------------------------------------------------------
// Bootstrap AST emission.
//
// Folded in from lib/src/emitters/bootstrap_ast_emitter.dart: the pure
// code_builder AST emitter for the generated DI bootstrap. `DiBootstrapFactory`
// owns the artifact/binding plan; `BootstrapAstEmitter` turns a `BootstrapSpec`
// into the bootstrap source it emits.
// ---------------------------------------------------------------------------
/// The storage backend an [AppBootstrap] opens.
enum BootstrapStorageBackend {
  /// Table-partitioned single-file store (`SqliteDurableStorage`).
  sqlite,

  /// Append-only JSON-lines log (`JsonlDurableStorage`).
  jsonl,

  /// Core's volatile `InMemoryTaskStorage` — no file, no persistence.
  inMemory;

  /// The bootstrap backend that embeds the same source [backend] emits.
  static BootstrapStorageBackend fromDurable(DurableStorageBackend backend) =>
      switch (backend) {
        DurableStorageBackend.sqlite => BootstrapStorageBackend.sqlite,
        DurableStorageBackend.jsonl => BootstrapStorageBackend.jsonl,
      };
}

/// One durable task an [AppBootstrap] registers.
@immutable
final class BootstrapTaskRegistrationSpec {
  /// Creates a registration of [useCaseType] under [taskName].
  const BootstrapTaskRegistrationSpec({
    required this.taskName,
    required this.useCaseType,
    this.registerFunction,
    this.parameterName,
  });

  /// The task name the registry hydrates by (the use case's task name).
  final String taskName;

  /// The durable use case type whose `buildTask` the registry calls.
  final String useCaseType;

  /// The `register<Task>DurableTask` helper to call; defaults to
  /// `register<TaskName>DurableTask`, matching [UseCaseAstEmitter].
  final String? registerFunction;

  /// The constructor parameter receiving the use case; defaults to the
  /// lowerCamelCase of [useCaseType].
  final String? parameterName;

  /// The resolved helper name.
  String get resolvedRegisterFunction =>
      registerFunction?.trim() ?? 'register${_pascal(taskName)}DurableTask';

  /// The resolved parameter name.
  String get resolvedParameterName =>
      parameterName?.trim() ?? _camel(useCaseType);

  /// The `open()` parameter receiving this task's use-case FACTORY, which
  /// takes the bootstrap's own runner and builds the use case on it.
  String get factoryParameterName => 'create${_pascal(resolvedParameterName)}';

  static String _pascal(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  static String _camel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    // `OrderCheckoutUseCase` -> `orderCheckoutUseCase`; an acronym-leading
    // type keeps its run of capitals (`HTTPClient` -> `httpClient`).
    var index = 1;
    while (index < trimmed.length &&
        trimmed[index].toUpperCase() == trimmed[index]) {
      index++;
    }
    if (index == 1) {
      return '${trimmed[0].toLowerCase()}${trimmed.substring(1)}';
    }
    final head = trimmed.substring(0, index - 1).toLowerCase();
    return '$head${trimmed.substring(index - 1)}';
  }
}

/// Specification for the `AppBootstrap` this emitter produces.
@immutable
final class BootstrapSpec {
  /// Creates a bootstrap spec.
  const BootstrapSpec({
    this.className = 'AppBootstrap',
    this.backend = BootstrapStorageBackend.sqlite,
    this.storageClassName,
    this.embedStorage = false,
    this.tasks = const <BootstrapTaskRegistrationSpec>[],
    this.imports = const <String>[],
  });

  /// The emitted class name; a PascalCase identifier without `Impl`.
  final String className;

  /// Which durable storage backend to open.
  final BootstrapStorageBackend backend;

  /// Overrides the default storage class for [backend].
  ///
  /// The override must itself expose `static Future<T> open(File file)`; the
  /// bootstrap calls that seam regardless of which class is named.
  final String? storageClassName;

  /// Prepends the backend's own emitted source ([DurableStorageFactory]) to
  /// the bootstrap library so the file is self-contained. Ignored for
  /// [BootstrapStorageBackend.inMemory] (core's class is never re-emitted).
  final bool embedStorage;

  /// The durable tasks to register.
  final List<BootstrapTaskRegistrationSpec> tasks;

  /// Extra URIs the emitted library imports (the durable use-case modules).
  final List<String> imports;

  /// The class [open] calls; an explicit [storageClassName] wins.
  String get resolvedStorageClassName {
    final explicit = storageClassName?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return switch (backend) {
      BootstrapStorageBackend.sqlite => const DurableStorageFactory().className(
        DurableStorageBackend.sqlite,
      ),
      BootstrapStorageBackend.jsonl => const DurableStorageFactory().className(
        DurableStorageBackend.jsonl,
      ),
      BootstrapStorageBackend.inMemory => 'InMemoryTaskStorage',
    };
  }

  /// The [DurableStorageBackend] whose source [embedStorage] prepends, or
  /// `null` when nothing is embedded (not requested, or an in-memory backend).
  DurableStorageBackend? get embeddedBackend {
    if (!embedStorage) return null;
    return switch (backend) {
      BootstrapStorageBackend.sqlite => DurableStorageBackend.sqlite,
      BootstrapStorageBackend.jsonl => DurableStorageBackend.jsonl,
      BootstrapStorageBackend.inMemory => null,
    };
  }
}

/// Pure `code_builder` AST emitter for an `AppBootstrap` composition root.
final class BootstrapAstEmitter {
  /// A PascalCase type identifier.
  static final RegExp _pascalIdentifierPattern = RegExp(
    r'^[A-Z][a-zA-Z0-9_]*$',
  );

  /// A lowerCamelCase member identifier.
  static final RegExp _camelIdentifierPattern = RegExp(
    r'^[a-z_$][a-zA-Z0-9_$]*$',
  );

  final DartFormatter? _formatter;

  /// Creates an emitter that formats output with [formatter].
  const BootstrapAstEmitter({DartFormatter? formatter})
    : _formatter = formatter;

  /// Emits formatted Dart source for [spec].
  ///
  /// Throws [ArgumentError] when [spec] is structurally unusable: an empty or
  /// non-PascalCase [BootstrapSpec.className], an `*Impl` name anywhere, a
  /// malformed task registration, or a duplicate task name.
  String emit(BootstrapSpec spec) {
    final library = buildLibrary(spec);
    final emitter = DartEmitter.scoped(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return (_formatter ??
            DartFormatter(languageVersion: DartFormatter.latestLanguageVersion))
        .format('${library.accept(emitter)}');
  }

  /// Validates [spec] and constructs the pure `code_builder` [Library].
  ///
  /// With `embedStorage` the backend's storage class is merged into the SAME
  /// library (its directives unioned ahead of every declaration), never
  /// concatenated as a second formatted library: Dart requires all directives
  /// before any declaration.
  Library buildLibrary(BootstrapSpec spec) {
    final className = _validateClassName(spec.className);
    final storageClassName = _validateStorageClassName(
      spec.resolvedStorageClassName,
    );
    final tasks = _validateTasks(spec.tasks);
    final embedded = spec.embeddedBackend;

    // `dart:io` is named by `open(File)` and by the runner's process owner id;
    // an in-memory bootstrap still names `pid`, so the import is never unused.

    // One import per URI: the embedded backend shares `dart:io` and
    // `durable.dart` with the bootstrap, and a duplicate is a warning under
    // `--fatal-infos`. A linked set keeps first-seen emission order.
    final importUris = <String>{
      if (embedded != null) ...DurableStorageFactory.importUrisFor(embedded),
      'dart:io',
      // `resumeAll` names `ZfaTaskRecoveryOutcome` and the runner takes a
      // `ZfaContext`, which only the runtime kernel exports; `durable.dart`
      // stays isolated from it by contract, so the bootstrap imports both.
      'package:zuraffa_core/durable.dart',
      'package:zuraffa_core/runtime.dart',
      ...spec.imports,
    };

    return Library((lib) {
      lib.directives.addAll(importUris.map(Directive.import));
      lib.body.addAll([
        if (embedded != null) ..._embeddedStorageClasses(embedded),
        _buildClass(className, storageClassName, spec.backend, tasks),
        _processOwnerClass(),
      ]);
    });
  }

  /// The storage backend's own declarations, merged in ahead of the bootstrap.
  List<Spec> _embeddedStorageClasses(DurableStorageBackend backend) =>
      const DurableStorageFactory().buildLibrary(backend).body.toList();

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  String _validateClassName(String className) {
    final name = className.trim();
    if (name.isEmpty || !_pascalIdentifierPattern.hasMatch(name)) {
      throw ArgumentError.value(
        className,
        'className',
        'Bootstrap className "$className" must be a PascalCase identifier '
            '--> fix: use a name such as `AppBootstrap`.',
      );
    }
    _rejectImpl(name, 'className');
    return name;
  }

  String _validateStorageClassName(String storageClassName) {
    final name = storageClassName.trim();
    if (name.isEmpty || !_pascalIdentifierPattern.hasMatch(name)) {
      throw ArgumentError.value(
        storageClassName,
        'storageClassName',
        'Storage className "$storageClassName" must be a PascalCase '
            'identifier --> fix: use `SqliteDurableStorage`, '
            '`JsonlDurableStorage` or a class exposing '
            '`static Future<T> open(File file)`.',
      );
    }
    _rejectImpl(name, 'storageClassName');
    return name;
  }

  void _rejectImpl(String name, String field) {
    if (name.endsWith('Impl')) {
      throw ArgumentError.value(
        name,
        field,
        '$field "$name" must not end with Impl (ZFA002) '
        '--> fix: name the class after its infrastructure or strategy.',
      );
    }
  }

  List<
    ({
      String taskName,
      String useCaseType,
      String helper,
      String param,
      String factory,
    })
  >
  _validateTasks(List<BootstrapTaskRegistrationSpec> tasks) {
    final seen = <String>{};
    final validated =
        <
          ({
            String taskName,
            String useCaseType,
            String helper,
            String param,
            String factory,
          })
        >[];
    for (final task in tasks) {
      final taskName = task.taskName.trim();
      final useCaseType = task.useCaseType.trim();
      final helper = task.resolvedRegisterFunction;
      final param = task.resolvedParameterName;
      if (taskName.isEmpty || !_pascalIdentifierPattern.hasMatch(taskName)) {
        throw ArgumentError.value(
          task.taskName,
          'taskName',
          'Durable task name "${task.taskName}" must be a PascalCase '
              'identifier.',
        );
      }
      if (useCaseType.isEmpty ||
          !_pascalIdentifierPattern.hasMatch(useCaseType)) {
        throw ArgumentError.value(
          task.useCaseType,
          'useCaseType',
          'Durable use case type "${task.useCaseType}" must be a PascalCase '
              'identifier.',
        );
      }
      _rejectImpl(useCaseType, 'useCaseType');
      if (!_camelIdentifierPattern.hasMatch(helper)) {
        throw ArgumentError.value(
          task.registerFunction,
          'registerFunction',
          'Register helper "$helper" must be a valid Dart function name.',
        );
      }
      if (!_camelIdentifierPattern.hasMatch(param)) {
        throw ArgumentError.value(
          task.parameterName,
          'parameterName',
          'Parameter name "$param" must be a valid lowerCamelCase identifier.',
        );
      }
      if (!seen.add(taskName)) {
        throw ArgumentError.value(
          task.taskName,
          'tasks',
          'Durable task "$taskName" is registered more than once.',
        );
      }
      final factory = task.factoryParameterName;
      if (!_camelIdentifierPattern.hasMatch(factory)) {
        throw ArgumentError.value(
          task.parameterName,
          'parameterName',
          'Factory parameter name "$factory" must be a valid lowerCamelCase '
              'identifier.',
        );
      }
      validated.add((
        taskName: taskName,
        useCaseType: useCaseType,
        helper: helper,
        param: param,
        factory: factory,
      ));
    }
    return validated;
  }

  // ---------------------------------------------------------------------------
  // Class
  // ---------------------------------------------------------------------------

  Class _buildClass(
    String className,
    String storageClassName,
    BootstrapStorageBackend backend,
    List<
      ({
        String taskName,
        String useCaseType,
        String helper,
        String param,
        String factory,
      })
    >
    tasks,
  ) {
    final takesFile = backend != BootstrapStorageBackend.inMemory;
    final registrations = <Code>[
      for (final task in tasks)
        refer(task.helper)
            .call([refer('registry'), refer(task.param)])
            .statement,
    ];
    return Class((b) {
      b
        ..name = className
        ..modifier = ClassModifier.final$
        ..fields.addAll([
          Field((f) {
            f
              ..name = 'registry'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaTaskRegistry');
          }),
          Field((f) {
            f
              ..name = 'runner'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaTaskRunner');
          }),
          for (final task in tasks)
            Field((f) {
              f
                ..name = task.param
                ..modifier = FieldModifier.final$
                ..type = refer(task.useCaseType);
            }),
        ])
        ..fields.add(
          Field((f) {
            f
              ..name = 'storage'
              ..modifier = FieldModifier.final$
              ..type = refer(storageClassName);
          }),
        )
        ..constructors.add(
          Constructor((c) {
            c
              ..name = '_'
              // One positional parameter per registered task's use case:
              // `open` has already BUILT each one on this bootstrap's runner,
              // so the constructor only stores them.
              ..requiredParameters.addAll([
                Parameter((p) {
                  p
                    ..name = 'storage'
                    ..toThis = true;
                }),
                Parameter((p) {
                  p
                    ..name = 'registry'
                    ..toThis = true;
                }),
                // `open` mints the runner the use cases were built on and
                // hands it in, so this bootstrap, its use cases and the
                // recovery sweep all share ONE runner.
                Parameter((p) {
                  p
                    ..name = 'runner'
                    ..toThis = true;
                }),
                for (final task in tasks)
                  Parameter((p) {
                    p
                      ..name = task.param
                      ..type = refer(task.useCaseType)
                      ..toThis = true;
                  }),
              ])
              ..optionalParameters.addAll([
                Parameter((p) {
                  p
                    ..name = 'registerTasks'
                    ..type = refer('bool')
                    ..named = true
                    ..defaultTo = const Code('true');
                }),
              ])
              ..body = Block((body) {
                body.statements.addAll([
                  if (registrations.isNotEmpty)
                    const Code('if (registerTasks) {'),
                  ...registrations,
                  if (registrations.isNotEmpty) const Code('}'),
                ]);
              });
          }),
        )
        ..methods.add(
          _openMethod(className, storageClassName, takesFile, tasks),
        )
        ..methods.add(_resumeAllMethod())
        ..methods.add(_resumeDueMethod())
        ..methods.add(_closeMethod(takesFile));
    });
  }

  /// `static Future<T> open(...)`: the one way a bootstrap is built.
  ///
  /// Mirrors the storage backends' own `open` seam. A file-backed backend
  /// requires the `File` it persists to; the in-memory backend opens nothing.
  ///
  /// [ownerId] is the identity the bootstrap's durable seams lease under,
  /// read through the kernel's `IdempotencyOwnerService`. The host supplies
  /// it when a stable replica identity matters (a crashed process's successor
  /// resumes inside the old lease only when it presents the same owner); it
  /// defaults to this process's `pid`, never to a per-operation trace id.
  ///
  /// Every registered task is a required FACTORY `UseCase Function(ZfaTaskRunner
  /// runner)`. The bootstrap mints the runner first and builds each use case on
  /// it, so a direct call and the crash-recovery sweep share one storage; a use
  /// case bound to some other runner could not be expressed here.
  Method _openMethod(
    String className,
    String storageClassName,
    bool takesFile,
    List<
      ({
        String taskName,
        String useCaseType,
        String helper,
        String param,
        String factory,
      })
    >
    tasks,
  ) => Method((m) {
    m
      ..name = 'open'
      ..static = true
      ..returns = refer('Future<$className>')
      ..modifier = MethodModifier.async;
    if (takesFile) {
      m.requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'file'
            ..type = refer('File');
        }),
      );
    }
    m.optionalParameters.addAll([
      Parameter((p) {
        p
          ..name = 'ownerId'
          ..type = refer('String?')
          ..named = true;
      }),
      for (final task in tasks)
        Parameter((p) {
          p
            ..name = task.factory
            ..type = FunctionType(
              (f) => f
                ..returnType = refer(task.useCaseType)
                ..requiredParameters.add(refer('ZfaTaskRunner')),
            )
            ..named = true
            ..required = true;
        }),
      Parameter((p) {
        p
          ..name = 'registerTasks'
          ..type = refer('bool')
          ..named = true
          ..defaultTo = const Code('true');
      }),
    ]);
    final storageExpression = takesFile
        ? refer(storageClassName).property('open').call([refer('file')])
        : refer(storageClassName).call(const <Expression>[]);
    m.body = Block((body) {
      body.statements.addAll([
        declareFinal('storage').assign(storageExpression.awaited).statement,
        // ONE owner identity for the process (#347), read through the
        // kernel's owner port: the runner leases tasks under it, and any
        // other lease-holding seam of this bootstrap reads the same value.
        declareFinal('owner')
            .assign(
              refer('_ProcessOwner').call(<Expression>[
                refer('ownerId').ifNullThen(
                  refer('pid').property('toString').call(const <Expression>[]),
                ),
              ]),
            )
            .statement,
        // The registry and the runner are minted here, once, so every use
        // case is built on — and every registration lands on — this pair.
        declareFinal('registry')
            .assign(refer('ZfaTaskRegistry').call(const <Expression>[]))
            .statement,
        declareFinal('runner')
            .assign(
              refer('ZfaTaskRunner')
                  .call(const <Expression>[], <String, Expression>{
                    'storage': refer('storage'),
                    'registry': refer('registry'),
                    'ownerId': refer('owner').property('ownerId'),
                  }),
            )
            .statement,
        // Each use case is constructed ON the bootstrap's runner, so a direct
        // call and the recovery sweep write to and read from one storage.
        for (final task in tasks)
          declareFinal(task.param)
              .assign(refer(task.factory).call([refer('runner')]))
              .statement,
        refer(className)
            .property('_')
            .call(
              <Expression>[
                refer('storage'),
                refer('registry'),
                refer('runner'),
                for (final task in tasks) refer(task.param),
              ],
              <String, Expression>{'registerTasks': refer('registerTasks')},
            )
            .returned
            .statement,
      ]);
    });
  });

  /// `resumeAll(ZfaContext)`: crash recovery, one [ZfaTaskResumeOutcome] per
  /// interrupted task.
  ///
  /// Takes the caller's [ZfaContext] rather than minting a root one, so the
  /// recovery sweep is cancelled, traced and clocked like any other dispatch
  /// (Q26: a single aborted task never aborts startup).
  Method _resumeAllMethod() => Method((m) {
    m
      ..name = 'resumeAll'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..body = refer('runner')
          .property('resumeAll')
          .call(<Expression>[refer('context')])
          .returned
          .statement;
  });

  /// `resumeDue(ZfaContext, {ZfaPool? pool})`: the scheduled half of recovery,
  /// beside [resumeAll].
  ///
  /// A waiting task resumes only when its retry is due, and [pool] bounds how
  /// many resume at once: the same pool the application already sweeps with,
  /// so a retry storm cannot outgrow the concurrency budget.
  Method _resumeDueMethod() => Method((m) {
    m
      ..name = 'resumeDue'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'pool'
            ..named = true
            ..type = refer('ZfaPool?');
        }),
      )
      ..body = refer('runner')
          .property('resumeDue')
          .call(
            <Expression>[refer('context')],
            <String, Expression>{'pool': refer('pool')},
          )
          .returned
          .statement;
  });

  /// `close()`: releases the storage handle. The in-memory backend holds
  /// nothing, so it closes to a no-op.
  Method _closeMethod(bool takesFile) => Method((m) {
    m
      ..name = 'close'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async;
    if (!takesFile) {
      m.body = const Code('');
      return;
    }
    m.body = refer('storage')
        .property('close')
        .call(const <Expression>[])
        .returned
        .statement;
  });

  /// The process-scoped owner the bootstrap's durable seams lease under
  /// (#347).
  ///
  /// One kernel port, one instance, one `ownerId`: the host supplies the
  /// identity through `open`; without one the process id stands in, so two
  /// processes never share an owner and a crashed process's successor can
  /// resume inside the old lease by presenting the same id.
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
}
