import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';

import 'locked_zorphy_annotation.dart';

/// Compiles-clean gate for [DiBootstrapFactory] (AGENTS.md rule 4, #106/#233).
///
/// `di_bootstrap_factory_test` asserts shape and parse-validity: syntax,
/// never semantics. This gate writes the factory's REAL output into a temp
/// package that depends on the resolved `zuraffa_core`, runs the real
/// analyzer over it, and then executes it.
///
/// The two halves catch different defects:
///
///  * the analyzer half catches what a parse-only suite cannot: a core
///    constructor parameter that does not exist (`ZfaIdempotencyStore` takes
///    `ownerId:`, not `clock:`), a boundary getter with the wrong name
///    (`getOrThrow`, not `valueOrThrow`), or a local assigned before it is
///    declared;
///  * the execution half catches a contract the analyzer accepts: wiring that
///    type-checks but whose behaviour is wrong (a task that never runs, a
///    supervised dispatch that never reaches its use case, a corrupt WAL that
///    is silently half-replayed).
///
/// The input/output/dependency types are hand-written here on the wire
/// surface a generated `@ZorphyEntity` exposes (`toWire()` and `static
/// fromWire(wire, mode:)` answering a `ZorphyBoundaryResult`), the same
/// stand-in `zuraffa_core`'s own durable tests use. What is measured is the
/// EMITTED code, never the codegen toolchain.
/// The split bootstrap emission (zuraffa_codegen#1866) as root + part, keyed
/// by path; a compiled scratch package needs both files as one library.
Map<String, String> bootstrapSplit(
  DiBootstrapSpec spec, {
  String? coreVersion,
  String rootPath = 'lib/bootstrap.g.dart',
}) => const DiBootstrapFactory().emitBootstrapFiles(
  spec,
  coreVersion: coreVersion,
  rootPath: rootPath,
);

void main() {
  final coreRoot = _packageRoot('zuraffa_core');
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the compiles-clean gate needs the resolved runtime dependency',
    );
    return;
  }

  /// The hand-written types the emitted code names: the durable use case's
  /// input and output on the generated wire surface, the supervised intent,
  /// its use case, and the injected dependency.
  ///
  /// The probe functions at the end name the kernel seams the issue pins by
  /// name (`ZfaSingletonPolicy.eager`, `ZfaRecoveryPolicy.recoverOnStartup`,
  /// `ZfaTaskRunner.resumeOne`, `ZfaStoreAdapter.load`): the analyzer is what
  /// proves each name still resolves against the real kernel, so a kernel
  /// rename breaks this gate instead of the generated code.
  const fixtureSupport = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// A hand-written value intent standing in for a generated `@ZorphyIntent`,
/// the same stand-in `zuraffa_core`'s durable tests use: a durable use
/// case's input is an intent by contract
/// (`ZfaDurableUseCase<I extends ZorphyIntentBase, O>`).
final class CheckoutInput implements ZorphyIntentBase, ZorphyIntentDigestible {
  const CheckoutInput({required this.orderId, required this.cents});

  final String orderId;
  final int cents;

  @override
  bool operator ==(Object other) =>
      other is CheckoutInput &&
      other.orderId == orderId &&
      other.cents == cents;

  @override
  int get hashCode => Object.hash(orderId, cents);

  // `zorphy_annotation` 3.7.0 declares the wire encoder on the archetype base
  // with the recursion policy a generic hop forwards, and gives every intent a
  // canonical digest over its own name and payload.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'orderId': orderId, 'cents': cents};

  String intentDigest() =>
      ZorphyIntentDigest.compute('CheckoutInput', toWire());

  static ZorphyBoundaryResult<CheckoutInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final orderId = wire['orderId'];
    final cents = wire['cents'];
    if (orderId is! String || cents is! int) {
      return BoundaryErr<CheckoutInput>(
        targetType: 'CheckoutInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<CheckoutInput>(
      CheckoutInput(orderId: orderId, cents: cents),
    );
  }
}

final class Receipt {
  const Receipt({required this.receiptId});

  final String receiptId;

  Map<String, Object?> toWire() => <String, Object?>{'receiptId': receiptId};

  static ZorphyBoundaryResult<Receipt> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final receiptId = wire['receiptId'];
    if (receiptId is! String) {
      return BoundaryErr<Receipt>(
        targetType: 'Receipt',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Receipt>(Receipt(receiptId: receiptId));
  }
}

/// The supervised intent: journaled by `ZfaSupervisor.dispatch` and decoded
/// through the `fromWire` boundary the emitted bootstrap binds.
final class SyncCatalogIntent implements ZorphyIntentBase, ZorphyIntentDigestible {
  const SyncCatalogIntent({required this.region});

  final String region;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'region': region};

  String intentDigest() =>
      ZorphyIntentDigest.compute('SyncCatalogIntent', toWire());

  static ZorphyBoundaryResult<SyncCatalogIntent> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final region = wire['region'];
    if (region is! String) {
      return BoundaryErr<SyncCatalogIntent>(
        targetType: 'SyncCatalogIntent',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<SyncCatalogIntent>(
      SyncCatalogIntent(region: region),
    );
  }
}

abstract interface class InventoryService {
  Future<Result<Receipt, AppFailure>> reserve(
    CheckoutInput input,
    ZfaContext context,
  );
}

final class RecordingInventoryService implements InventoryService {
  final List<CheckoutInput> reserved = <CheckoutInput>[];

  @override
  Future<Result<Receipt, AppFailure>> reserve(
    CheckoutInput input,
    ZfaContext context,
  ) async {
    reserved.add(input);
    return Result<Receipt, AppFailure>.ok(
      Receipt(receiptId: 'rcpt-${input.orderId}'),
    );
  }
}

/// A plain `ZfaUseCase` the emitted bootstrap registers as a supervised
/// intent: counts its executions so the gate can prove `dispatch` reached it
/// through the generated `decodeIntent` binding.
final class CountingSyncCatalogUseCase extends ZfaUseCase<SyncCatalogIntent, int> {
  CountingSyncCatalogUseCase();

  int executions = 0;

  @override
  Future<int> execute(SyncCatalogIntent intent, ZfaContext ctx) async {
    executions++;
    return intent.region.length;
  }
}

/// A minimal entity carrying just the identity and one payload field, the
/// stand-in for a generated `@ZorphyEntity` the adapter-registration gate
/// hydrates (zuraffa_codegen#393).
final class Widget implements ZorphyEntityBase<String> {
  const Widget({required this.id, required this.name});

  final String id;

  final String name;

  // The archetype base's wire encoder (3.7.0), writing this entity's payload.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id, 'name': name};
}

Object? _idOf(Widget widget) => widget.id;

Object? _nameOf(Widget widget) => widget.name;

/// The descriptor the container keys an adapter by: the generated
/// `<Entity>descriptor` seam, minimal but real.
final class WidgetDescriptor implements ZorphyEntityDescriptor<Widget> {
  const WidgetDescriptor();

  @override
  String get typeName => 'Widget';

  @override
  int get schemaVersion => 1;

  @override
  Map<String, Object?> Function(Map<String, Object?>, int)? get migrateWire =>
      null;

  @override
  List<Field<Widget, Object?>> get fields => const <Field<Widget, Object?>>[
    Field<Widget, Object?>('id', _idOf),
    Field<Widget, Object?>('name', _nameOf),
  ];

  @override
  List<Field<Widget, Object?>> get principalKeyFields =>
      <Field<Widget, Object?>>[fields.first];

  @override
  ZorphyPatch<Widget> diff(Widget previous, Widget next) => const WidgetPatch();

  @override
  Widget applyPatch(Widget entity, ZorphyPatch<Widget> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(Widget entity) =>
      <String, Object?>{'id': entity.id, 'name': entity.name};

  @override
  ZorphyBoundaryResult<Widget> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) => BoundaryOk<Widget>(
    Widget(id: raw['id']! as String, name: raw['name']! as String),
  );

  @override
  Field<Widget, Object?>? fieldByPath(String jsonPointer) => null;

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => const <String>{};

  @override
  ZorphyPatch<Widget> composePatches(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => a.compose(b);

  @override
  Map<String, Object?> encodeKey(Widget entity) => <String, Object?>{
    'id': entity.id,
  };

  @override
  ZorphyBoundaryResult<void> validateKey(Widget entity) =>
      const BoundaryOk<void>(null);

  @override
  String keyDigest(Widget entity) {
    final String text = '${entity.id}';
    return '2:id^@=${text.length}:$text|';
  }

  @override
  Object? keyComponent(Widget entity, String field) =>
      field == 'id' ? entity.id : null;

  // zorphy_annotation 3.5.0 added the declared-index seam and the encoded-key
  // decoder to `ZorphyEntityDescriptor`; a double that answers neither fails to
  // compile against the resolved annotation, which would fail this gate before
  // the emitted wiring ran at all.
  @override
  List<ZorphyIndex<Widget>> get indexes => const <ZorphyIndex<Widget>>[];

  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final id = key['id'];
    if (id is String) return BoundaryOk<Object?>(id);
    return BoundaryErr<Object?>(
      targetType: 'Widget',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'String',
          actual: id == null ? 'null' : id.runtimeType.toString(),
          code: id == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      ],
    );
  }
}

/// An empty patch: it applies to whatever it is given.
final class WidgetPatch implements ZorphyPatch<Widget> {
  const WidgetPatch();

  @override
  bool get isEmpty => true;

  @override
  bool get isNotEmpty => !isEmpty;

  @override
  Widget apply(Widget target) => target;

  @override
  ZorphyPatch<Widget> compose(ZorphyPatch<Widget> next) => this;

  @override
  ZorphyPatch<Widget> invert(Widget before) => this;

  @override
  Map<String, Object?> toWire() => <String, Object?>{};

  @override
  Set<String> get changedPaths => toWire().keys.map((key) => '/$key').toSet();
}

/// Probes the kernel's owner port by name: the emitted bootstrap reads its
/// process identity from this seam, so the gate pins the type and its getter
/// against the real kernel (#347).
String probeIdempotencyOwner(IdempotencyOwnerService service) =>
    service.ownerId;

/// #233 probe: the policy vocabulary the emitted `run` takes instead of bools.
ZfaSingletonPolicy probeSingletonPolicy() =>
    const ZfaSingletonPolicy.eager();

/// #233 probe: the recovery vocabulary the emitted `run` takes instead of a
/// bool.
ZfaRecoveryPolicy probeRecoveryPolicy() =>
    const ZfaRecoveryPolicy.recoverOnStartup();

/// #233 probe: the per-task resume entry the bounded sweep drives.
Future<ZfaTaskResumeOutcome> probeResumeOne(
  ZfaTaskRunner runner,
  ZfaTaskRecord record,
  ZfaContext context,
) => runner.resumeOne(record, context);

/// #233 probe: the hydration entry every bound store adapter is loaded
/// through.
Future<Result<List<T>, AppFailure>> probeHydrate<T extends ZorphyEntityBase>(
  ZfaStoreAdapter<T> adapter,
) => adapter.load();
''';

  /// The durable use case the bootstrap wires: one checkpointed phase.
  final useCase = UseCaseAstEmitter().emit(
    const UseCaseEmissionSpec(
      name: 'OrderCheckout',
      inputType: 'CheckoutInput',
      outputType: 'Receipt',
      isDurable: true,
      imports: <String>['support.dart'],
      identityFields: <String>['orderId'],
      dependencies: <UseCaseDependencySpec>[
        UseCaseDependencySpec(
          type: 'InventoryService',
          name: 'inventoryService',
        ),
      ],
      phases: <DurablePhaseSpec>[
        DurablePhaseSpec(
          name: 'reserve',
          inputType: 'CheckoutInput',
          outputType: 'Receipt',
          executeExpression:
              'inventoryService.reserve(phaseInput, runtime.context)',
        ),
      ],
    ),
  );

  /// Writes [files] into a fresh package that depends on the resolved
  /// `zuraffa_core` (or [kernelRoot] when a test needs a patched copy of it),
  /// resolves it, and runs the real analyzer. The package directory is handed
  /// back so a test can go on to execute the emitted code; it is removed when
  /// that test ends.
  Future<Directory> analyzeEmitted(
    Map<String, String> files, {
    Directory? kernelRoot,
  }) async {
    final temp = await Directory.systemTemp.createTemp('zcg_di_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_di_compiles_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  sqlite3: ^3.0.0\n'
      // The repo's own lock is the pin: a newer zorphy_annotation patch
      // declares extensions that clash with zuraffa_core's for the same
      // members, and the code compiles under analysis but not under the VM.
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core: any\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${(kernelRoot ?? coreRoot).path}\n'
      '  sqlite3: ^3.0.0\n',
    );
    for (final entry in files.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not analyze clean:\n${analyze.stdout}',
    );
    return temp;
  }

  /// Writes [driver] as the package's `bin/main.dart`, runs it, and asserts
  /// it exited 0 printing [marker].
  Future<void> runDriver(
    Directory temp,
    String driver, {
    required String marker,
  }) async {
    File(p.join(temp.path, 'bin', 'main.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(driver);
    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'run',
      p.join(temp.path, 'bin', 'main.dart'),
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason: 'emitted code failed to run:\n${run.stdout}\n${run.stderr}',
    );
    expect(run.stdout, contains(marker));
  }

  /// A copy of the resolved kernel carrying zuraffa_core#496's module
  /// registrations, for the acceptance test that must read
  /// `ZfaBootstrapBuilder.taskRegistrars` before a kernel release ships it.
  ///
  /// The resolved kernel predates that release, so the emitted wiring cannot
  /// be compiled against it as-is. The members below are the merged upstream
  /// shape, copied from `zuraffa_core` master's
  /// `lib/src/durable/module/zfa_module.dart`; a kernel that already declares
  /// them is used directly instead.
  Future<Directory> kernelWithModuleRegistrations() async {
    final temp = await Directory.systemTemp.createTemp('zcg_kernel_496_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final copy = Directory(p.join(temp.path, 'zuraffa_core'))..createSync();
    for (final entry in <String>['pubspec.yaml', 'lib']) {
      final copied = await Process.run('cp', <String>[
        '-R',
        p.join(coreRoot.path, entry),
        copy.path,
      ]);
      expect(
        copied.exitCode,
        0,
        reason: 'kernel copy failed: ${copied.stderr}',
      );
    }
    final module = File(
      p.join(copy.path, 'lib/src/durable/module/zfa_module.dart'),
    );
    final source = module.readAsStringSync();
    // The resolved kernel already carries the merged shape when
    // zuraffa_core#496 has shipped: patching it again declares
    // `_taskRegistrars` twice and the emitted code stops compiling.
    if (source.contains('get taskRegistrars')) return copy;
    final patched = source
        .replaceFirst(
          "import '../../runtime/pipeline/zfa_reaction_bus.dart';",
          "import '../../runtime/pipeline/zfa_reaction_bus.dart';\n"
              "import '../background/zfa_background_schedule.dart';\n"
              "import '../task/zfa_task_runner.dart';",
        )
        .replaceFirst(RegExp(r'\}\s*$'), '''
  final List<void Function(ZfaTaskRegistry registry, ZfaTaskRunner runner)>
      _taskRegistrars =
      <void Function(ZfaTaskRegistry registry, ZfaTaskRunner runner)>[];
  final List<ZfaBackgroundSchedule> _backgroundSchedules =
      <ZfaBackgroundSchedule>[];

  void registerTaskRegistrar(
    void Function(ZfaTaskRegistry registry, ZfaTaskRunner runner) registrar,
  ) {
    _taskRegistrars.add(registrar);
  }

  void registerBackgroundSchedule(ZfaBackgroundSchedule schedule) {
    _backgroundSchedules.add(schedule);
  }

  List<void Function(ZfaTaskRegistry registry, ZfaTaskRunner runner)>
      get taskRegistrars =>
          List<
            void Function(ZfaTaskRegistry registry, ZfaTaskRunner runner)
          >.unmodifiable(_taskRegistrars);

  List<ZfaBackgroundSchedule> get backgroundSchedules =>
      List<ZfaBackgroundSchedule>.unmodifiable(_backgroundSchedules);
}
''');
    module.writeAsStringSync(patched);
    expect(
      patched,
      contains('get taskRegistrars'),
      reason: 'the kernel patch did not apply to ${module.path}',
    );
    return copy;
  }

  /// The bootstrap under test: one durable use case with an injected
  /// dependency and one supervised intent.
  const bootstrapSpec = DiBootstrapSpec(
    processOwnerImport: 'process_idempotency_owner_provider.dart',
    durableUseCases: <DurableUseCaseBindingSpec>[
      DurableUseCaseBindingSpec(
        useCaseName: 'OrderCheckout',
        fieldName: 'orderCheckout',
        importUri: 'checkout_usecase.g.dart',
        constructorArgs: <String, String>{'inventoryService': 'inventory'},
      ),
    ],
    supervisedIntents: <SupervisedIntentBindingSpec>[
      SupervisedIntentBindingSpec(
        intentName: 'SyncCatalogIntent',
        intentType: 'SyncCatalogIntent',
        outputType: 'int',
        useCaseParamName: 'syncCatalogUseCase',
        useCaseType: 'ZfaUseCase<SyncCatalogIntent, int>',
        importUris: <String>['support.dart'],
      ),
    ],
    externalDependencies: <String, String>{'inventory': 'InventoryService'},
    extraImports: <String>['support.dart'],
  );
  final processOwnerProvider = const CapabilityFactory()
      .emit(
        coreVersion: _packageVersion(coreRoot),
        providers: <CapabilityProvider>[
          CapabilityProvider.processIdempotencyOwner,
        ],
      )
      .single
      .content!;

  /// The emitted artifacts a real application receives beside its bootstrap:
  /// the durable use case and both file-backed storage backends.
  Map<String, String> emittedPackageFiles({String? coreVersion}) =>
      <String, String>{
        'lib/support.dart': fixtureSupport,
        'lib/process_idempotency_owner_provider.dart': processOwnerProvider,
        'lib/checkout_usecase.g.dart': useCase,
        // The bootstrap opens both file-backed backends by relative import,
        // exactly as a real app receives them from DurableStorageFactory.
        'lib/jsonl_durable_storage.dart': const DurableStorageFactory().emit(
          DurableStorageBackend.jsonl,
          coreVersion: 'unversioned',
        ),
        'lib/sqlite_durable_storage.dart': const DurableStorageFactory().emit(
          DurableStorageBackend.sqlite,
          coreVersion: 'unversioned',
        ),
        // The split bootstrap (zuraffa_codegen#1866): root + part, both in the
        // scratch package so it compiles as one library.
        ...bootstrapSplit(bootstrapSpec, coreVersion: coreVersion),
      };

  test(
    'the emitted bootstrap analyzes clean against real zuraffa_core',
    () async {
      await analyzeEmitted(emittedPackageFiles());
    },
  );

  test('the bootstrap targeting the resolved kernel analyzes clean and wires '
      'the background scheduler port (#1175)', () async {
    // The kernel pin is what this proves: `ZfaBackgroundSchedulerPort`
    // exists only from 8.0.0-dev.52 (zuraffa_core#412), and the package
    // override below makes the analyzer read the kernel this package
    // resolves. The default emission stays on `layerLine` (the hosted
    // facade line), which predates the port, so the pinned-kernel shape is
    // unchanged.
    final kernelVersion = _packageVersion(coreRoot);
    final files = emittedPackageFiles(coreVersion: kernelVersion);
    // #2020: the ZuraffaBootstrap class — and its background-scheduler port
    // field — lives in the facade part, not the root; the facade part is part
    // of the composed root library, so the port is still exposed there.
    final facade =
        files[files.keys.firstWhere((k) => k.endsWith('facade.dart'))]!;
    expect(
      facade,
      contains('ZfaBackgroundSchedulerPort? backgroundScheduler'),
      reason: 'the run parameter must be emitted for $kernelVersion',
    );
    expect(
      facade,
      contains('final ZfaBackgroundSchedulerPort? backgroundScheduler;'),
      reason:
          'the composed root library must expose the port for '
          '$kernelVersion',
    );

    final temp = await analyzeEmitted(files);
    await runDriver(temp, r'''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class _NullScheduler implements ZfaBackgroundSchedulerPort {
  @override
  Future<Result<void, AppFailure>> schedulePeriodic(
    ZfaBackgroundSchedule schedule,
    ZfaContext context,
  ) async => const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> scheduleOneOff(
    ZfaBackgroundSchedule schedule,
    ZfaContext context,
  ) async => const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> cancel(
    String taskId,
    ZfaContext context,
  ) async => const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> cancelAll(ZfaContext context) async =>
      const Ok<void, AppFailure>(null);

  @override
  Future<Result<List<ZfaBackgroundSchedule>, AppFailure>> listScheduled(
    ZfaContext context,
  ) async => const Ok<List<ZfaBackgroundSchedule>, AppFailure>(
    <ZfaBackgroundSchedule>[],
  );
}

Future<void> main() async {
  final scheduler = _NullScheduler();
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    inventory: RecordingInventoryService(),
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
    backgroundScheduler: scheduler,
  );
  if (result.isErr) {
    stderr.writeln('run failed: ${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  if (!identical(bootstrap.backgroundScheduler, scheduler)) {
    stderr.writeln('the host scheduler did not reach the composed root');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  stdout.writeln('BACKGROUND_SCHEDULER_OK');
}
''', marker: 'BACKGROUND_SCHEDULER_OK');
  });

  test(
    'run(leaseDuration:) configures the task runner lease (#1364)',
    () async {
      final temp = await analyzeEmitted(emittedPackageFiles());

      await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    inventory: RecordingInventoryService(),
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
    leaseDuration: const Duration(minutes: 3),
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  if (bootstrap.taskRunner.leaseDuration != const Duration(minutes: 3)) {
    stderr.writeln(
      'the runner lease was \${bootstrap.taskRunner.leaseDuration}, not 3m',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  stdout.writeln('LEASE_DURATION_OK');
}
''', marker: 'LEASE_DURATION_OK');
    },
  );

  test('dispose() drains an in-flight durable phase before closing storage '
      '(#1364)', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    // The phase blocks inside the inventory call; dispose() is started while
    // it is in flight, and the phase is released only afterwards. The
    // storage-close seam records when the real close ran, so the event order
    // is the proof: a dispose without the drain closes storage first.
    await runDriver(temp, '''
import 'dart:async';
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

final class _BlockingInventory implements InventoryService {
  _BlockingInventory(this.events);

  final List<String> events;
  final Completer<void> started = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<Result<Receipt, AppFailure>> reserve(
    CheckoutInput input,
    ZfaContext context,
  ) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    events.add('phase-finished');
    return Result<Receipt, AppFailure>.ok(
      Receipt(receiptId: 'rcpt-\${input.orderId}'),
    );
  }
}

Future<void> main() async {
  final events = <String>[];
  final inventory = _BlockingInventory(events);
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    inventory: inventory,
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
    closeStorageOverride: () async {
      events.add('storage-closed');
    },
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  final running = bootstrap.orderCheckout.call(
    const CheckoutInput(orderId: 'ord-drain', cents: 100),
    ZfaContext.root(),
  );
  await inventory.started.future;
  final disposing = bootstrap.dispose();
  // Let dispose reach its drains, then let the phase finish.
  await Future<void>.delayed(const Duration(milliseconds: 50));
  // The drain is the property under test: dispose must still be waiting on
  // the blocked phase, so a close that already ran would make the final
  // ordering assertion pass without proving anything.
  if (events.contains('storage-closed')) {
    stderr.writeln('dispose closed storage while the phase was blocked');
    exitCode = 1;
    return;
  }
  inventory.release.complete();
  await disposing;
  final outcome = await running;
  if (outcome.isErr) {
    stderr.writeln('the drained task failed: \${outcome.errorOrNull}');
    exitCode = 1;
    return;
  }
  final phase = events.indexOf('phase-finished');
  final closed = events.indexOf('storage-closed');
  if (phase < 0 || closed < 0 || phase > closed) {
    stderr.writeln(
      'the in-flight phase did not finish before storage closed: \$events',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln('DRAIN_BEFORE_CLOSE_OK');
}
''', marker: 'DRAIN_BEFORE_CLOSE_OK');
  });

  test('dispose() flips drainTimedOut when the shared budget expires under a '
      'still-running phase (#1364)', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    await runDriver(temp, '''
import 'dart:async';
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

final class _BlockingInventory implements InventoryService {
  final Completer<void> started = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<Result<Receipt, AppFailure>> reserve(
    CheckoutInput input,
    ZfaContext context,
  ) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    return Result<Receipt, AppFailure>.ok(
      Receipt(receiptId: 'rcpt-\${input.orderId}'),
    );
  }
}

Future<void> main() async {
  final inventory = _BlockingInventory();
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    inventory: inventory,
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
    drainTimeout: const Duration(milliseconds: 20),
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  final running = bootstrap.orderCheckout.call(
    const CheckoutInput(orderId: 'ord-timeout', cents: 100),
    ZfaContext.root(),
  );
  await inventory.started.future;
  await bootstrap.dispose();
  if (!bootstrap.drainTimedOut) {
    stderr.writeln('a blocked phase with a 20ms budget did not time out');
    exitCode = 1;
  }
  // A timed-out drain never tears the phase down mid-flight: let it settle.
  inventory.release.complete();
  await running;
  stdout.writeln('DRAIN_TIMEOUT_RECORDED');
}
''', marker: 'DRAIN_TIMEOUT_RECORDED');
  });

  test(
    'an in-memory-only emission analyzes clean: no unused dart:io',
    () async {
      // `durableBackends: {}` is the emission of an in-memory-only selection
      // (`persistenceMechanisms: [PersistenceMechanism.inMemory]`, or an
      // in-memory-only `zfa self-host`): no file-backed storage wiring, so the
      // bootstrap must not import `dart:io` (an unused import fails the
      // analyzer at --fatal-infos).
      final split = bootstrapSplit(
        bootstrapSpec.copyWith(
          durableBackends: const <DurableStorageBackend>{},
        ),
      );
      expect(
        split['lib/bootstrap.g.dart'],
        isNot(contains("import 'dart:io'")),
      );
      await analyzeEmitted(<String, String>{
        'lib/support.dart': fixtureSupport,
        'lib/process_idempotency_owner_provider.dart': processOwnerProvider,
        'lib/checkout_usecase.g.dart': useCase,
        ...split,
      });
    },
  );

  test('the emitted bootstrap runs a durable task, dispatches a supervised '
      'intent and disposes', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    // The driver is what an application's composition root writes. In-memory
    // storage keeps the run hermetic; the startup report is observed directly
    // — recovery on a fresh store answers nothing rather than aborting.
    await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final inventory = RecordingInventoryService();
  final syncCatalog = CountingSyncCatalogUseCase();
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    ownerId: 'host-owner-7',
    inventory: inventory,
    syncCatalogUseCase: syncCatalog,
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;

  // ONE process owner reaches BOTH lease-holding seams (#347).
  if (bootstrap.taskRunner.ownerId != 'host-owner-7') {
    stderr.writeln('task runner did not take the host owner');
    exitCode = 1;
    return;
  }
  if (bootstrap.idempotencyStore.ownerId != 'host-owner-7') {
    stderr.writeln('idempotency store did not take the host owner');
    exitCode = 1;
    return;
  }
  if (probeIdempotencyOwner(const _ProbeOwner('probe')) != 'probe') {
    stderr.writeln('the kernel owner port did not answer its ownerId');
    exitCode = 1;
    return;
  }

  if (bootstrap.startupTaskRecoveryResults.isNotEmpty) {
    stderr.writeln('recovery on a fresh store must answer nothing');
    exitCode = 1;
    return;
  }
  if (bootstrap.startupReport.recoveredTasks != 0) {
    stderr.writeln('a fresh store must recover no task');
    exitCode = 1;
    return;
  }

  final outcome = await bootstrap.orderCheckout.call(
    const CheckoutInput(orderId: 'ord-7', cents: 2500),
    ZfaContext.root(),
  );
  if (outcome.valueOrNull?.receiptId != 'rcpt-ord-7') {
    stderr.writeln('task did not complete: \${outcome.errorOrNull?.message}');
    exitCode = 1;
    return;
  }
  if (inventory.reserved.length != 1) {
    stderr.writeln('phase ran \${inventory.reserved.length} time(s), not once');
    exitCode = 1;
    return;
  }

  final dispatched = await bootstrap.supervisor.dispatch(
    'SyncCatalogIntent',
    <String, Object?>{'region': 'eu-west-1'},
    ZfaContext.root(),
  );
  if (dispatched.valueOrNull != 'eu-west-1'.length) {
    stderr.writeln('supervised dispatch did not reach the use case');
    exitCode = 1;
    return;
  }
  if (syncCatalog.executions != 1) {
    stderr.writeln('supervised use case ran \${syncCatalog.executions} time(s)');
    exitCode = 1;
    return;
  }

  await bootstrap.dispose();
  stdout.writeln('BOOTSTRAP_OK');
}

final class _ProbeOwner implements IdempotencyOwnerService {
  const _ProbeOwner(this.ownerId);

  @override
  final String ownerId;
}
''', marker: 'BOOTSTRAP_OK');
  });

  test(
    'run(storeAdapters:) hydrates each adapter and keeps it on the container',
    () async {
      final temp = await analyzeEmitted(emittedPackageFiles());

      // The acceptance gate of zuraffa_codegen#393: the adapter handed to
      // `run(storeAdapters:)` is the SAME instance the container resolves for
      // the entity afterwards, so a later `register<Entity>` unit reuses it
      // instead of opening a second handle over the rows.
      await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  const descriptor = WidgetDescriptor();
  final store = ZfaStore(
    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
  );
  final adapter = InMemoryZfaStore<Widget>(
    store: store,
    descriptor: descriptor,
  );
  final result = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    inventory: RecordingInventoryService(),
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
    store: store,
    storeAdapters: <ZfaStoreAdapter>[adapter],
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  // The acceptance gate of zuraffa_codegen#521: the container resolves the
  // SAME store the adapters were hydrated into, never a second one.
  if (!identical(bootstrap.container.requireStore(), store)) {
    stderr.writeln('the container resolved a different store');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  final resolved = bootstrap.container.storeAdapter<Widget>(descriptor);
  if (!identical(resolved, adapter)) {
    stderr.writeln('the container did not keep the hydrated adapter');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.container.syncOutbox<Widget, Object>(descriptor) != null) {
    stderr.writeln('an unregistered outbox answered a resolve');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  stdout.writeln('STORE_ADAPTER_OK');
}
''', marker: 'STORE_ADAPTER_OK');
    },
  );

  test('a clean file WAL with two pending tasks boots Ok and reports '
      'recoveredTasks == 2', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/jsonl_durable_storage.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final directory = Directory.systemTemp.createTempSync('zcg_clean_wal_');
  final file = File('\${directory.path}/zuraffa_durable.jsonl');
  final storage = await JsonlDurableStorage.open(file);
  for (final orderId in <String>['ord-1', 'ord-2']) {
    final input = CheckoutInput(orderId: orderId, cents: 100);
    await storage.upsertTask(
      ZfaTaskRecord.fromTrusted(
        taskId:
            'OrderCheckout@v1#' +
            zfaCanonicalJson(<String, Object?>{'orderId': orderId}),
        taskName: 'OrderCheckout',
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: input.toWire(),
        ownerId: '',
        leaseExpiresAtMillis: 0,
        attemptCount: 0,
        createdAtMillis: 0,
        updatedAtMillis: 0,
      ),
    );
  }
  await storage.close();

  final inventory = RecordingInventoryService();
  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(
      directoryPath: directory.path,
    ),
    inventory: inventory,
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
  );
  if (result.isErr) {
    stderr.writeln('run failed: \${result.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = result.valueOrNull!;
  if (bootstrap.startupReport.recoveredTasks != 2) {
    stderr.writeln(
      'recoveredTasks was \${bootstrap.startupReport.recoveredTasks}, not 2',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.startupReport.failedRecoveries.isNotEmpty) {
    stderr.writeln('unexpected failed recoveries');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (inventory.reserved.length != 2) {
    stderr.writeln('the sweep ran \${inventory.reserved.length} phase(s), not 2');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  directory.deleteSync(recursive: true);
  stdout.writeln('CLEAN_WAL_OK');
}
''', marker: 'CLEAN_WAL_OK');
  });

  test('a crashed durable task is resumed by recovery only after '
      'registerTasks registered its hydrator (#782)', () async {
    final temp = await analyzeEmitted(<String, String>{
      ...emittedPackageFiles(),
      // A bootstrap that knows NOTHING about the durable use case: only the
      // host's registerTasks hook can put its hydrator on the registry. The
      // use case itself is still emitted beside it.
      ...bootstrapSplit(
        const DiBootstrapSpec(
          processOwnerImport: 'process_idempotency_owner_provider.dart',
        ),
        rootPath: 'lib/bootstrap_hook.g.dart',
      ),
    });

    await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap_hook.g.dart';
import 'package:zcg_di_compiles_fixture/checkout_usecase.g.dart';
import 'package:zcg_di_compiles_fixture/jsonl_durable_storage.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class _RecordingTelemetry implements TelemetryInstrumentation {
  final List<TelemetryRecord> records = <TelemetryRecord>[];

  @override
  void record(TelemetryRecord record) => records.add(record);
}

Future<String> seedCrashedTask(Directory directory, String name) async {
  final file = File('\${directory.path}/\$name.jsonl');
  final storage = await JsonlDurableStorage.open(file);
  final input = CheckoutInput(orderId: 'ord-9', cents: 100);
  await storage.upsertTask(
    ZfaTaskRecord.fromTrusted(
      taskId:
          'OrderCheckout@v1#' +
          zfaCanonicalJson(<String, Object?>{'orderId': 'ord-9'}),
      taskName: 'OrderCheckout',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: input.toWire(),
      ownerId: '',
      leaseExpiresAtMillis: 0,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    ),
  );
  await storage.close();
  return file.path;
}

Future<void> main() async {
  final directory = Directory.systemTemp.createTempSync('zcg_register_hook_');
  await seedCrashedTask(directory, 'without_hook');
  await seedCrashedTask(directory, 'with_hook');

  // Control: no hook, so the hydrator is absent when recovery runs and the
  // crashed task cannot be resumed.
  final controlDir = Directory('\${directory.path}/without_hook')..createSync();
  File('\${directory.path}/without_hook.jsonl')
      .copySync('\${controlDir.path}/zuraffa_durable.jsonl');
  final controlInventory = RecordingInventoryService();
  final control = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(
      directoryPath: controlDir.path,
    ),
  );
  if (control.isErr) {
    stderr.writeln('control run failed: \${control.errorOrNull}');
    exitCode = 1;
    return;
  }
  final controlBootstrap = control.valueOrNull!;
  if (controlBootstrap.startupReport.recoveredTasks != 0) {
    stderr.writeln('an unregistered task must not be resumed');
    exitCode = 1;
    await controlBootstrap.dispose();
    return;
  }
  if (controlBootstrap.startupReport.failedRecoveries.isEmpty) {
    stderr.writeln('the unregistered task must surface as a failed recovery');
    exitCode = 1;
    await controlBootstrap.dispose();
    return;
  }
  if (controlInventory.reserved.isNotEmpty) {
    stderr.writeln('the unregistered task ran its phase anyway');
    exitCode = 1;
    await controlBootstrap.dispose();
    return;
  }
  await controlBootstrap.dispose();

  // The hook: registered INSIDE run, before recovery, so the same crashed
  // record resumes in this boot.
  final hookDir = Directory('\${directory.path}/with_hook')..createSync();
  File('\${directory.path}/with_hook.jsonl')
      .copySync('\${hookDir.path}/zuraffa_durable.jsonl');
  final inventory = RecordingInventoryService();
  final events = <String>[];
  final telemetry = _RecordingTelemetry();
  final hooked = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(directoryPath: hookDir.path),
    connectivity: ZfaConnectivityService(),
    telemetry: telemetry,
    retryPolicy: const ZfaTaskRetryPolicy.noRetry(),
    registerTasks: (container, registry, runner, registeredTaskNames) {
      events.add('registered');
      registerOrderCheckoutDurableTask(
        registry,
        OrderCheckoutUseCase(runner, inventoryService: inventory),
      );
      registeredTaskNames.add('OrderCheckout');
    },
  );
  if (hooked.isErr) {
    stderr.writeln('hooked run failed: \${hooked.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = hooked.valueOrNull!;
  if (events.length != 1) {
    stderr.writeln('the hook ran \${events.length} time(s), not once');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.startupReport.recoveredTasks != 1) {
    stderr.writeln(
      'recoveredTasks was \${bootstrap.startupReport.recoveredTasks}, not 1',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.startupReport.failedRecoveries.isNotEmpty) {
    stderr.writeln('unexpected failed recoveries');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (inventory.reserved.length != 1) {
    stderr.writeln(
      'the resumed task ran \${inventory.reserved.length} phase(s), not 1',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (telemetry.records.isEmpty) {
    stderr.writeln('the runner emitted no telemetry');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  directory.deleteSync(recursive: true);
  stdout.writeln('REGISTER_BEFORE_RECOVERY_OK');
}
''', marker: 'REGISTER_BEFORE_RECOVERY_OK');
  });

  test('a module registering a durable task via registerTaskRegistrar is '
      'hydrated automatically on run() (#1364)', () async {
    // The resolved kernel predates the release carrying zuraffa_core#496, so
    // the emitted wiring is compiled against a copy carrying the merged API.
    final kernelRoot = await kernelWithModuleRegistrations();
    final temp = await analyzeEmitted(<String, String>{
      ...emittedPackageFiles(),
      // A bootstrap that knows NOTHING about the durable use case: only the
      // module's task registrar can put its hydrator on the registry.
      ...bootstrapSplit(
        const DiBootstrapSpec(
          processOwnerImport: 'process_idempotency_owner_provider.dart',
        ),
        coreVersion: '8.0.0-dev.61',
        rootPath: 'lib/bootstrap_module.g.dart',
      ),
    }, kernelRoot: kernelRoot);

    await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap_module.g.dart';
import 'package:zcg_di_compiles_fixture/checkout_usecase.g.dart';
import 'package:zcg_di_compiles_fixture/jsonl_durable_storage.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class _CheckoutModule extends ZfaModule {
  _CheckoutModule(this.inventory);

  final InventoryService inventory;
  int registrarCalls = 0;
  bool registrarRanBeforeStart = false;

  @override
  String get id => 'checkout_module';

  @override
  void configure(ZfaBootstrapBuilder builder) {
    builder.registerTaskRegistrar((registry, runner) {
      registrarCalls++;
      registerOrderCheckoutDurableTask(
        registry,
        OrderCheckoutUseCase(runner, inventoryService: inventory),
      );
    });
    builder.registerBackgroundSchedule(
      const ZfaBackgroundSchedule(
        id: 'checkout-sync',
        taskName: 'OrderCheckout',
        interval: Duration(minutes: 15),
      ),
    );
    builder.registerBackgroundSchedule(
      const ZfaBackgroundSchedule(
        id: 'checkout-retry',
        taskName: 'OrderCheckout',
        interval: Duration(minutes: 30),
      ),
    );
  }

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    // The registrar must already have run: a module that submits one of its
    // own durable tasks from start() needs its hydrator to exist.
    registrarRanBeforeStart = registrarCalls > 0;
    return const Ok<void, AppFailure>(null);
  }
}

final class _RecordingScheduler implements ZfaBackgroundSchedulerPort {
  final List<ZfaBackgroundSchedule> scheduled = <ZfaBackgroundSchedule>[];
  int cancelAllCalls = 0;

  @override
  Future<Result<void, AppFailure>> schedulePeriodic(
    ZfaBackgroundSchedule schedule,
    ZfaContext context,
  ) async {
    scheduled.add(schedule);
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<Result<void, AppFailure>> scheduleOneOff(
    ZfaBackgroundSchedule schedule,
    ZfaContext context,
  ) async => const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> cancel(
    String taskId,
    ZfaContext context,
  ) async => const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> cancelAll(ZfaContext context) async {
    cancelAllCalls++;
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<Result<List<ZfaBackgroundSchedule>, AppFailure>> listScheduled(
    ZfaContext context,
  ) async => const Ok<List<ZfaBackgroundSchedule>, AppFailure>(
    <ZfaBackgroundSchedule>[],
  );
}

Future<String> seedCrashedTask(Directory directory, String name) async {
  final file = File('\${directory.path}/\$name.jsonl');
  final storage = await JsonlDurableStorage.open(file);
  final input = CheckoutInput(orderId: 'ord-11', cents: 100);
  await storage.upsertTask(
    ZfaTaskRecord.fromTrusted(
      taskId:
          'OrderCheckout@v1#' +
          zfaCanonicalJson(<String, Object?>{'orderId': 'ord-11'}),
      taskName: 'OrderCheckout',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: input.toWire(),
      ownerId: '',
      leaseExpiresAtMillis: 0,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    ),
  );
  await storage.close();
  return file.path;
}

Future<void> main() async {
  final directory = Directory.systemTemp.createTempSync('zcg_module_registrar_');
  await seedCrashedTask(directory, 'with_module');

  // Control: no module, so the hydrator is absent when recovery runs and the
  // crashed task cannot be resumed.
  final controlDir = Directory('\${directory.path}/without_module')..createSync();
  File('\${directory.path}/with_module.jsonl')
      .copySync('\${controlDir.path}/zuraffa_durable.jsonl');
  final control = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(
      directoryPath: controlDir.path,
    ),
  );
  if (control.isErr) {
    stderr.writeln('control run failed: \${control.errorOrNull}');
    exitCode = 1;
    return;
  }
  final controlBootstrap = control.valueOrNull!;
  if (controlBootstrap.startupReport.recoveredTasks != 0) {
    stderr.writeln('an unregistered task must not be resumed');
    exitCode = 1;
    await controlBootstrap.dispose();
    return;
  }
  if (controlBootstrap.startupReport.failedRecoveries.isEmpty) {
    stderr.writeln('the unregistered task must surface as a failed recovery');
    exitCode = 1;
    await controlBootstrap.dispose();
    return;
  }
  await controlBootstrap.dispose();

  // The module: its registrar runs inside run, before recovery, so the same
  // crashed record is hydrated and resumed in this boot.
  final moduleDir = Directory('\${directory.path}/with_module')..createSync();
  File('\${directory.path}/with_module.jsonl')
      .copySync('\${moduleDir.path}/zuraffa_durable.jsonl');
  final inventory = RecordingInventoryService();
  final module = _CheckoutModule(inventory);
  final scheduler = _RecordingScheduler();
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(directoryPath: moduleDir.path),
    modules: <ZfaModule>[module],
    backgroundScheduler: scheduler,
  );
  if (booted.isErr) {
    stderr.writeln('module run failed: \${booted.errorOrNull}');
    exitCode = 1;
    return;
  }
  final bootstrap = booted.valueOrNull!;
  if (module.registrarCalls != 1) {
    stderr.writeln(
      'the module registrar ran \${module.registrarCalls} time(s), not once',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (!module.registrarRanBeforeStart) {
    stderr.writeln('the module registrar ran after the module started');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.startupReport.recoveredTasks != 1) {
    stderr.writeln(
      'recoveredTasks was \${bootstrap.startupReport.recoveredTasks}, not 1',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (bootstrap.startupReport.failedRecoveries.isNotEmpty) {
    stderr.writeln('unexpected failed recoveries');
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (inventory.reserved.length != 1) {
    stderr.writeln(
      'the resumed task ran \${inventory.reserved.length} phase(s), not 1',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  if (scheduler.scheduled.length != 2 ||
      scheduler.scheduled.first.id != 'checkout-sync' ||
      scheduler.scheduled.last.id != 'checkout-retry') {
    stderr.writeln(
      'the module schedules did not reach the scheduler: \${scheduler.scheduled}',
    );
    exitCode = 1;
    await bootstrap.dispose();
    return;
  }
  await bootstrap.dispose();
  if (scheduler.cancelAllCalls != 1) {
    stderr.writeln(
      'dispose cancelled the schedules \${scheduler.cancelAllCalls} time(s), not once',
    );
    exitCode = 1;
    return;
  }

  // Without a scheduler the module schedules are skipped, not fatal.
  final bareModule = _CheckoutModule(RecordingInventoryService());
  final bare = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    modules: <ZfaModule>[bareModule],
  );
  if (bare.isErr) {
    stderr.writeln(
      'a module schedule without a scheduler failed: \${bare.errorOrNull}',
    );
    exitCode = 1;
    return;
  }
  await bare.valueOrNull!.dispose();
  directory.deleteSync(recursive: true);
  stdout.writeln('MODULE_TASK_REGISTRAR_OK');
}
''', marker: 'MODULE_TASK_REGISTRAR_OK');
  });

  test('a file WAL with one corrupt record boots Err(AppFailure.storage) '
      'naming it, releases the lock and produces no report', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    await runDriver(temp, '''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/jsonl_durable_storage.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final directory = Directory.systemTemp.createTempSync('zcg_corrupt_wal_');
  final file = File('\${directory.path}/zuraffa_durable.jsonl');
  final storage = await JsonlDurableStorage.open(file);
  final input = CheckoutInput(orderId: 'ord-1', cents: 100);
  await storage.upsertTask(
    ZfaTaskRecord.fromTrusted(
      taskId:
          'OrderCheckout@v1#' +
          zfaCanonicalJson(<String, Object?>{'orderId': 'ord-1'}),
      taskName: 'OrderCheckout',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: input.toWire(),
      ownerId: '',
      leaseExpiresAtMillis: 0,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    ),
  );
  await storage.close();
  await file.writeAsString(
    '{"kind":"task","op":"upsert","id":"corrupt-task-7",'
    '"wire":{"not":"a task record"}}\\n',
    mode: FileMode.writeOnlyAppend,
    flush: true,
  );

  final result = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: ZfaPersistenceDescriptor.fileWal(
      directoryPath: directory.path,
    ),
    inventory: RecordingInventoryService(),
    syncCatalogUseCase: CountingSyncCatalogUseCase(),
  );
  if (result.isOk) {
    stderr.writeln('a corrupt WAL must not boot');
    exitCode = 1;
    return;
  }
  if (result.valueOrNull != null) {
    stderr.writeln('a refused boot must not produce a report');
    exitCode = 1;
    return;
  }
  final failure = result.errorOrNull!;
  if (failure is! StorageFailure) {
    stderr.writeln('failure was \${failure.runtimeType}, not StorageFailure');
    exitCode = 1;
    return;
  }
  if (!failure.message.contains('corrupt-task-7')) {
    stderr.writeln('failure does not name the record: \${failure.message}');
    exitCode = 1;
    return;
  }
  // The lock is an OS advisory lock on an open handle, not the lock file's
  // existence: a second open must not answer storage.lock_held. It still
  // fails on the corrupt record, which is the expected replay error.
  try {
    final reopened = await JsonlDurableStorage.open(file);
    await reopened.close();
  } on AppFailure catch (error) {
    if (error.code == 'storage.lock_held') {
      stderr.writeln('the single-owner lock was not released');
      exitCode = 1;
      return;
    }
  }
  directory.deleteSync(recursive: true);
  stdout.writeln('CORRUPT_WAL_OK');
}
''', marker: 'CORRUPT_WAL_OK');
  });

  test('modules start in topological order, roll back LIFO isolating stop '
      'errors, and dispose in reverse order exactly once', () async {
    final temp = await analyzeEmitted(<String, String>{
      ...emittedPackageFiles(),
      ...bootstrapSplit(
        const DiBootstrapSpec(
          processOwnerImport: 'process_idempotency_owner_provider.dart',
        ),
        rootPath: 'lib/modules_bootstrap.g.dart',
      ),
    });

    await runDriver(temp, r'''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/modules_bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final events = <String>[];

enum _ProbeClassifier {
  format('probe_fmt'),
  state('probe_state'),
  fileSystem('probe_fs');

  const _ProbeClassifier(this.vendorCode);

  final String vendorCode;
}

final class _ProbeModule extends ZfaModule {
  _ProbeModule(
    this.id, {
    this.dependsOn = const <String>{},
    this.startFails = false,
    this.startThrows,
    this.stopThrows = false,
    this.registerAdapter = false,
    this.registerReaction = false,
    this.classifier,
  });

  @override
  final String id;

  @override
  final Set<String> dependsOn;

  final bool startFails;
  final Object? startThrows;
  final bool stopThrows;
  final bool registerAdapter;
  final bool registerReaction;
  final _ProbeClassifier? classifier;

  @override
  void registerDescriptors(ZfaTypeRegistry registry) {
    events.add('register:' + id);
  }

  /// The kernel's phase 2 (zuraffa_core#291): adapters, classifiers and
  /// reactions are collected BEFORE the store is constructed.
  @override
  void configure(ZfaBootstrapBuilder builder) {
    events.add('configure:' + id);
    if (registerAdapter) {
      final descriptor = const WidgetDescriptor();
      builder.registerStoreAdapter(
        InMemoryZfaStore<Widget>(
          store: ZfaStore(
            registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
          ),
          descriptor: descriptor,
        ),
      );
    }
    if (registerReaction) {
      builder.registerReaction((bus) => events.add('reaction:' + id));
    }
    if (classifier != null) {
      final kind = classifier!;
      builder.registerFailureClassifier((error, stackTrace) {
        final matches = switch (kind) {
          _ProbeClassifier.format => error is FormatException,
          _ProbeClassifier.state => error is StateError,
          _ProbeClassifier.fileSystem => error is FileSystemException,
        };
        if (!matches) return null;
        return AppFailure.network(
          message: 'classified:' +
              (error is FormatException ? error.message : error.toString()),
          reason: NetworkFailureReason.protocol,
          vendorCode: kind.vendorCode,
        );
      });
    }
  }

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    events.add('start:' + id);
    if (startThrows != null) {
      throw startThrows!;
    }
    if (startFails) {
      return Err<void, AppFailure>(
        AppFailure.policyDenied(message: 'boom', code: 'test.boom'),
      );
    }
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async {
    events.add('stop:' + id);
    if (stopThrows) {
      throw StateError('stop failed: ' + id);
    }
  }
}

void check(bool condition, String message) {
  if (!condition) {
    throw StateError(message);
  }
}

Future<Result<ZuraffaBootstrap, AppFailure>> boot(
  List<ZfaModule> modules, {
  ZfaPersistenceDescriptor persistence =
      const ZfaPersistenceDescriptor.inMemory(),
}) {
  return ZuraffaBootstrap.run(
    descriptors: const [],
    modules: modules,
    persistence: persistence,
  );
}

Future<void> main() async {
  var result = await boot([_ProbeModule('a'), _ProbeModule('a')]);
  check(
    result.errorOrNull?.code == 'bootstrap.module_duplicate_id',
    'a duplicate module id was not refused',
  );

  result = await boot([
    _ProbeModule('a', dependsOn: const <String>{'ghost'}),
  ]);
  check(
    result.errorOrNull?.code == 'bootstrap.module_missing_dependency',
    'a missing dependsOn id was not refused',
  );

  result = await boot([
    _ProbeModule('a', dependsOn: const <String>{'b'}),
    _ProbeModule('b', dependsOn: const <String>{'a'}),
  ]);
  check(
    result.errorOrNull?.code == 'bootstrap.module_cycle',
    'a dependency cycle was not refused',
  );

  events.clear();
  final ordered = await boot([
    _ProbeModule('a', dependsOn: const <String>{'b'}),
    _ProbeModule('b', dependsOn: const <String>{'c'}),
    _ProbeModule('c'),
  ]);
  check(ordered.isOk, 'an ordered boot failed: ' + ordered.errorOrNull.toString());
  check(
    events.join(',') ==
        'register:c,register:b,register:a,'
            'configure:c,configure:b,configure:a,'
            'start:c,start:b,start:a',
    'unexpected phase order: ' + events.join(','),
  );

  events.clear();
  result = await boot([
    _ProbeModule('a'),
    _ProbeModule('b', stopThrows: true),
    _ProbeModule('c', startFails: true),
  ]);
  check(result.isErr, 'a failing module start must fail the boot');
  check(
    events.join(',') ==
        'register:a,register:b,register:c,'
            'configure:a,configure:b,configure:c,'
            'start:a,start:b,start:c,stop:c,stop:b,stop:a',
    'rollback was not LIFO, the module whose start failed was not stopped, '
        'or a stop error aborted it: ' +
        events.join(','),
  );

  final booted = await boot([
    _ProbeModule('a', dependsOn: const <String>{'b'}),
    _ProbeModule('b'),
  ]);
  check(booted.isOk, 'the dispose boot failed');
  final bootstrap = booted.valueOrNull!;
  events.clear();
  await bootstrap.dispose();
  check(
    events.join(',') == 'stop:a,stop:b',
    'dispose was not reverse start order: ' + events.join(','),
  );
  await bootstrap.dispose();
  check(
    events.join(',') == 'stop:a,stop:b',
    'a second dispose was not a no-op: ' + events.join(','),
  );

  events.clear();
  final configured = await boot([
    _ProbeModule('a', registerAdapter: true, registerReaction: true),
  ]);
  check(
    configured.isOk,
    'a boot with a configured module failed: ' +
        configured.errorOrNull.toString(),
  );
  final configuredBootstrap = configured.valueOrNull!;
  check(
    configuredBootstrap.container.storeAdapter<Widget>(const WidgetDescriptor())
        is InMemoryZfaStore<Widget>,
    'the adapter a module registered in phase 2 did not reach the container',
  );
  check(
    events.contains('reaction:a'),
    'the reaction registrar a module registered never saw the bus: ' +
        events.join(','),
  );
  await configuredBootstrap.dispose();

  events.clear();
  final classifiedBoot = await boot([
    _ProbeModule('a', classifier: _ProbeClassifier.format),
  ]);
  check(
    classifiedBoot.isOk,
    'a module registering a failure classifier failed to boot: ' +
        classifiedBoot.errorOrNull.toString(),
  );
  final classifiedBootstrap = classifiedBoot.valueOrNull!;
  check(
    classifiedBootstrap.failureClassifier != null,
    'the composed module failureClassifier was not exposed on bootstrap',
  );
  final classifiedError = AppFailure.from(
    const FormatException('wire-bad'),
    StackTrace.current,
    classifiedBootstrap.failureClassifier,
  );
  check(
    classifiedError is NetworkFailure &&
        classifiedError.vendorCode == 'probe_fmt' &&
        classifiedError.message == 'classified:wire-bad',
    'the exposed failureClassifier did not classify FormatException: ' +
        classifiedError.toString(),
  );
  await classifiedBootstrap.dispose();

  events.clear();
  final classifiedStartFailure = await boot([
    _ProbeModule(
      'a',
      classifier: _ProbeClassifier.format,
      startThrows: const FormatException('raw-start-boom'),
    ),
  ]);
  check(
    classifiedStartFailure.isErr &&
        classifiedStartFailure.errorOrNull is NetworkFailure &&
        (classifiedStartFailure.errorOrNull! as NetworkFailure).vendorCode ==
            'probe_fmt',
    'a raw error thrown during module.start did not route through the '
        'module failureClassifier: ' +
        classifiedStartFailure.errorOrNull.toString(),
  );

  final probeDir = Directory.systemTemp.createTempSync('zcg-issue-593');
  try {
    final regularFile = File('${probeDir.path}/not_a_directory')
      ..createSync();
    final storageOpenFailure = await boot(
      [_ProbeModule('a', classifier: _ProbeClassifier.fileSystem)],
      persistence: FileWalPersistenceDescriptor(
        directoryPath: regularFile.path,
      ),
    );
    check(
      storageOpenFailure.isErr &&
          storageOpenFailure.errorOrNull is NetworkFailure &&
          (storageOpenFailure.errorOrNull! as NetworkFailure).vendorCode ==
              'probe_fs',
      'a storage-open error did not route through the module '
          'failureClassifier: ' +
          storageOpenFailure.errorOrNull.toString(),
    );
  } finally {
    probeDir.deleteSync(recursive: true);
  }

  final secondClassifierFailure = await boot([
    _ProbeModule('a', classifier: _ProbeClassifier.format),
    _ProbeModule('b', classifier: _ProbeClassifier.state),
    _ProbeModule('c', startThrows: StateError('state-boom')),
  ]);
  check(
    secondClassifierFailure.isErr &&
        secondClassifierFailure.errorOrNull is NetworkFailure &&
        (secondClassifierFailure.errorOrNull! as NetworkFailure).vendorCode ==
            'probe_state',
    'the classifier chain did not continue past a null first match: ' +
        secondClassifierFailure.errorOrNull.toString(),
  );

  final unclassifiedFailure = await boot([
    _ProbeModule('a', classifier: _ProbeClassifier.format),
    _ProbeModule('b', classifier: _ProbeClassifier.state),
    _ProbeModule('c', startThrows: ArgumentError('unmatched-boom')),
  ]);
  check(
    unclassifiedFailure.isErr &&
        unclassifiedFailure.errorOrNull is! NetworkFailure &&
        unclassifiedFailure.errorOrNull
            .toString()
            .contains('unmatched-boom'),
    'a null classifier chain did not fall through to the kernel default: ' +
        unclassifiedFailure.errorOrNull.toString(),
  );

  stdout.writeln('MODULES_OK');
}
''', marker: 'MODULES_OK');
  }, timeout: const Timeout(Duration(minutes: 5)));

  // #2205: the dev.68+ bootstrap declares its own ZfaStartupReport and imports
  // the dev.68+ umbrella; with the barrel copy hidden the emitted bootstrap is
  // still a clean, self-contained library. Regression for the #2205 fix.
  test('the dev.68+ bootstrap that declares ZfaStartupReport analyzes clean (#2205)', () async {
    final kernelVersion = _packageVersion(coreRoot);
    await analyzeEmitted(emittedPackageFiles(coreVersion: kernelVersion));
  });

  // #2205 negative control: a consumer that imports ONLY the generated bootstrap
  // still sees its ZfaStartupReport — the fix did not break callers or the
  // bootstrap's own surface.
  test('a consumer importing only the generated bootstrap still uses ZfaStartupReport (#2205)', () async {
    final kernelVersion = _packageVersion(coreRoot);
    await analyzeEmitted(<String, String>{
      ...emittedPackageFiles(coreVersion: kernelVersion),
      'lib/consumer.dart': '''
import 'bootstrap.g.dart';

ZfaStartupReport? peek() => null;
''',
    });
  });

  // #2205 negative control: pre-dev.68 kernels have no umbrella import, so the
  // #2205 hide must not leak into their emission — still clean, and no umbrella
  // import hides ZfaStartupReport (that hide is dev.68+ only).
  test('a pre-dev.68 bootstrap is unaffected by the #2205 hide (#2205)', () async {
    const preKernel = '8.0.0-dev.67';
    final files = emittedPackageFiles(coreVersion: preKernel);
    await analyzeEmitted(files);
    final root = files['lib/bootstrap.g.dart']!;
    expect(
      RegExp(
        r"package:zuraffa_core/zuraffa_core\.dart'\s*hide[^;]*ZfaStartupReport",
      ).hasMatch(root),
      isFalse,
      reason:
          'the #2205 umbrella hide is dev.68+ only and must not appear on '
          'a pre-dev.68 bootstrap',
    );
  });
}

/// The `version:` the package rooted at [root] declares.
String _packageVersion(Directory root) {
  final doc = loadYaml(
    File(p.join(root.path, 'pubspec.yaml')).readAsStringSync(),
  ) as YamlMap;
  return doc['version'] as String;
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
/// The resolved package root for [name] from this package's package_config.
Directory? _packageRoot(String name) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == name) {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      var path = uri;
      if (path.startsWith('file://')) path = path.substring('file://'.length);
      final dir = Directory(path);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}
