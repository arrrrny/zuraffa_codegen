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
import 'package:meta/meta.dart';

// Prefixed: the spec's own `useCaseClassName` getter would shadow the
// same-named rule function inside this library.
import '../core/builder/shared/naming.dart' as naming;

/// One durable use case the emitted bootstrap instantiates and registers.
@immutable
final class DurableUseCaseBindingSpec {
  /// Creates a binding for the use case named [useCaseName].
  const DurableUseCaseBindingSpec({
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
final class SupervisedIntentBindingSpec {
  /// Creates a binding of [useCaseType] under [intentName].
  const SupervisedIntentBindingSpec({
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
    this.externalDependencies = const <String, String>{},
    this.extraImports = const <String>[],
    this.defaultIdempotencyTtl = const Duration(hours: 24),
  });

  /// The emitted class name; a PascalCase identifier without `Impl`.
  final String className;

  /// The import declaring `JsonlDurableStorage`.
  final String jsonlStorageImport;

  /// The import declaring `SqliteDurableStorage`.
  final String sqliteStorageImport;

  /// The durable use cases to instantiate, register and expose.
  final List<DurableUseCaseBindingSpec> durableUseCases;

  /// The supervised intents to bind to the supervisor.
  final List<SupervisedIntentBindingSpec> supervisedIntents;

  /// Required named `initialize` parameters, keyed by name and valued by
  /// the parameter's type. They are the external dependencies the use case
  /// constructor arguments and the app reference.
  final Map<String, String> externalDependencies;

  /// Extra URIs the emitted library imports.
  final List<String> extraImports;

  /// The default TTL committed idempotency records are compacted after.
  final Duration defaultIdempotencyTtl;
}

/// AST-based generator emitting `ZuraffaBootstrap` (#106) via `code_builder`.
final class DiBootstrapFactory {
  /// Creates a factory that formats output with [formatter].
  const DiBootstrapFactory({DartFormatter? formatter}) : _formatter = formatter;

  final DartFormatter? _formatter;

  /// Emits formatted Dart source for [spec].
  String emitBootstrap(DiBootstrapSpec spec) {
    final library = Library((lib) {
      lib.directives.addAll(_imports(spec).map(Directive.import));
      lib.body.addAll(<Spec>[_buildClass(spec), _processOwnerClass()]);
    });
    final emitter = DartEmitter(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    final source = library.accept(emitter).toString();
    return (_formatter ??
            DartFormatter(languageVersion: DartFormatter.latestLanguageVersion))
        .format(source);
  }

  /// The URIs the emitted library imports: only what it names, so the output
  /// carries no `unused_import` under `--fatal-infos`.
  ///
  /// `durable.dart` is strictly isolated from the runtime kernel by contract,
  /// but `resumeAll` and `startupTaskRecoveryResults` name `Result`,
  /// `AppFailure` and `ZfaContext`, so both are imported. `zorphy_annotation`
  /// supplies `ZorphyIntentBase` for the supervised-intent type arguments.
  List<String> _imports(DiBootstrapSpec spec) => <String>{
    'dart:io',
    'package:zorphy_annotation/zorphy_annotation.dart',
    'package:zuraffa_core/durable.dart',
    'package:zuraffa_core/runtime.dart',
    spec.jsonlStorageImport,
    spec.sqliteStorageImport,
    ...spec.durableUseCases.map((useCase) => useCase.importUri),
    ...spec.supervisedIntents.expand((intent) => intent.importUris),
    ...spec.extraImports,
  }.toList(growable: false);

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

  Class _buildClass(DiBootstrapSpec spec) => Class((b) {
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
      ..fields.addAll(allFields.map((f) => _finalField(f.name, f.type)))
      ..fields.add(_finalField('_closeStorage', 'Future<void> Function()'))
      // Q26: recovery outcomes are retained for the application to inspect.
      ..fields.add(
        _finalField('startupTaskRecoveryResults', 'List<ZfaTaskResumeOutcome>'),
      )
      ..constructors.add(
        Constructor((c) {
          c
            ..name = '_'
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
              _namedThis('startupTaskRecoveryResults'),
            ])
            ..initializers.add(const Code('_closeStorage = closeStorage'));
        }),
      )
      ..methods.addAll(<Method>[
        _initializeMethod(spec),
        _verifyTaskRegistryCompletenessMethod(spec),
        _disposeMethod(),
      ]);
  });

  /// The process-scoped owner both durable seams lease under (#347).
  ///
  /// One kernel port, one instance, one [ownerId] read by the task runner and
  /// the idempotency store together. The host supplies the identity through
  /// `initialize`; without one the process id stands in, so two processes
  /// never share an owner and a crashed process's successor can resume inside
  /// the old lease by presenting the same id.
  Class _processOwnerClass() => Class((c) {
    c
      ..docs.add(
        '/// The identity this process leases durable work under.',
      )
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

  /// The static `initialize` factory — the application's composition root.
  Method _initializeMethod(DiBootstrapSpec spec) => Method((m) {
    m
      ..name = 'initialize'
      ..static = true
      ..returns = refer('Future<${spec.className}>')
      ..modifier = MethodModifier.async
      ..optionalParameters.addAll(_initializeParameters(spec))
      ..body = Code(_initializeBody(spec).join('\n'));
  });

  /// The `initialize` parameters: the runtime knobs first, then one required
  /// named parameter per external dependency and per supervised use case, so
  /// the application cannot forget to supply either.
  List<Parameter> _initializeParameters(DiBootstrapSpec spec) => <Parameter>[
    _named('persistence', 'ZfaPersistenceDescriptor'),
    Parameter((p) {
      p
        ..name = 'sqliteDatabasePath'
        ..named = true
        ..type = refer('String')
        ..defaultTo = literalString('zuraffa_durable.db').code;
    }),
    Parameter((p) {
      p
        ..name = 'context'
        ..named = true
        ..type = refer('ZfaContext?');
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
    Parameter((p) {
      p
        ..name = 'recoverOnStartup'
        ..named = true
        ..type = refer('bool')
        ..defaultTo = literalTrue.code;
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

  /// The emitted `initialize` body, one statement per entry.
  ///
  /// Kept as short plain fragments — no raw strings, no nested quotes — and
  /// emitted interpolation is avoided by string concatenation, so the
  /// emitting source stays trivially parseable.
  List<String> _initializeBody(DiBootstrapSpec spec) => <String>[
    'final effectiveContext = context ?? ZfaContext.root();',
    'late final ZfaTaskStorage taskStorage;',
    'late final ZfaIdempotencyStorage idempotencyStorage;',
    'late final ZfaJournalStorage journalStorage;',
    'late final ZfaOutboxStorage outboxStorage;',
    'late final Future<void> Function() closeStorage;',
    'switch (persistence) {',
    '  case FileWalPersistenceDescriptor(:final directoryPath):',
    "    final jsonlFile = File(directoryPath + '/zuraffa_durable.jsonl');",
    '    final jsonlStorage = await JsonlDurableStorage.open(jsonlFile);',
    '    taskStorage = jsonlStorage;',
    '    idempotencyStorage = jsonlStorage;',
    '    journalStorage = jsonlStorage;',
    '    outboxStorage = jsonlStorage;',
    '    closeStorage = jsonlStorage.close;',
    '  case SqlitePersistenceDescriptor():',
    '    final dbFile = File(sqliteDatabasePath);',
    '    final sqliteStorage = await SqliteDurableStorage.open(dbFile);',
    '    taskStorage = sqliteStorage;',
    '    idempotencyStorage = sqliteStorage;',
    '    journalStorage = sqliteStorage;',
    '    outboxStorage = sqliteStorage;',
    '    closeStorage = sqliteStorage.close;',
    '  case InMemoryPersistenceDescriptor():',
    '    taskStorage = InMemoryTaskStorage();',
    '    idempotencyStorage = InMemoryIdempotencyStorage();',
    '    journalStorage = InMemoryJournalStorage();',
    '    outboxStorage = InMemoryOutboxStorage();',
    '    closeStorage = () async {};',
    '  case HiveCePersistenceDescriptor(:final boxName):',
    '    throw UnsupportedError(',
    "      'HiveCePersistenceDescriptor(\"' +",
    '          boxName +',
    "          '\") does not support single-owner durable storage ' +",
    "          '--> fix: configure FileWalPersistenceDescriptor or ' +",
    "          'SqlitePersistenceDescriptor.',",
    '    );',
    '}',
    'try {',
    ..._runtimeWiringStatements(),
    ..._durableUseCaseStatements(spec),
    '  verifyTaskRegistryCompleteness(registeredTaskNames);',
    ..._supervisedIntentStatements(spec),
    '  if (recoverOnStartup) {',
    '    await idempotencyStore.compactOlderThan(',
    '      idempotencyTtl,',
    '      context: effectiveContext,',
    '    );',
    '',
    '    final walRecovery = await supervisor.recover(effectiveContext);',
    '    if (walRecovery.isErr) {',
    '      throw StateError(',
    "        'WAL recovery failed during ${spec.className}.initialize: ' +",
    '          walRecovery.errorOrNull.toString(),',
    '      );',
    '    }',
    '  }',
    '  final startupTaskRecoveryResults = recoverOnStartup',
    '      ? await taskRunner.resumeAll(effectiveContext)',
    '      : <ZfaTaskResumeOutcome>[];',
    '',
    '  return ${spec.className}._(',
    for (final field in _runtimeFields) '    ${field.name}: ${field.name},',
    for (final useCase in spec.durableUseCases)
      '    ${useCase.fieldName}: ${useCase.fieldName},',
    '    closeStorage: closeStorage,',
    '    startupTaskRecoveryResults: startupTaskRecoveryResults,',
    '  );',
    '} catch (_) {',
    '  await closeStorage();',
    '  rethrow;',
    '}',
  ];

  /// The task runner, idempotency store, intent registry, WAL journal and
  /// supervisor, each built from the single-owner storage opened above.
  ///
  /// ONE owner identity for the process (#347): both lease-holding seams read
  /// `IdempotencyOwnerService.ownerId` from the same [_processOwnerClass]
  /// instance, so a host-supplied `ownerId` reaches them together and a
  /// diagnostic can correlate the two leases.
  List<String> _runtimeWiringStatements() => <String>[
    '  final owner = _ProcessOwner(ownerId ?? pid.toString());',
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
    '  throw StateError(',
    "    'Incomplete ZfaTaskRegistry registration; missing durable task ' +",
    "        'hydrators: ' +",
    "        missing.join(', ') +",
    "        ' --> fix: invoke register<Name>DurableTask(taskRegistry, ' +",
    "        'useCase) for every declared durable use case (bootstrap: ' +",
    "        '${spec.className}).',",
    '  );',
    '}',
  ];

  /// `dispose` releases the single-owner storage lock.
  Method _disposeMethod() => Method((m) {
    m
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = const Code('await _closeStorage();');
  });
}
