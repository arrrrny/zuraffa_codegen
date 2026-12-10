import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/emitters/usecase_ast_emitter.dart';
import 'package:zuraffa_codegen/src/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/factories/durable_storage_factory.dart';

/// Compiles-clean gate for [DiBootstrapFactory] (AGENTS.md rule 4, #106).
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
///    supervised dispatch that never reaches its use case).
///
/// The input/output/dependency types are hand-written here on the wire
/// surface a generated `@ZorphyEntity` exposes (`toWire()` and `static
/// fromWire(wire, mode:)` answering a `ZorphyBoundaryResult`), the same
/// stand-in `zuraffa_core`'s own durable tests use. What is measured is the
/// EMITTED code, never the codegen toolchain.
void main() {
  final coreRoot = _zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the compiles-clean gate needs the resolved zuraffa_core dependency',
    );
    return;
  }

  /// The hand-written types the emitted code names: the durable use case's
  /// input and output on the generated wire surface, the supervised intent,
  /// its use case, and the injected dependency.
  const fixtureSupport = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

/// A hand-written value intent standing in for a generated `@ZorphyIntent`,
/// the same stand-in `zuraffa_core`'s durable tests use: a durable use
/// case's input is an intent by contract
/// (`ZfaDurableUseCase<I extends ZorphyIntentBase, O>`).
final class CheckoutInput implements ZorphyIntentBase {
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

  Map<String, Object?> toWire() => <String, Object?>{
    'orderId': orderId,
    'cents': cents,
  };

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
final class SyncCatalogIntent implements ZorphyIntentBase {
  const SyncCatalogIntent({required this.region});

  final String region;

  Map<String, Object?> toWire() => <String, Object?>{'region': region};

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

/// Probes the kernel's owner port by name: the emitted bootstrap reads its
/// process identity from this seam, so the gate pins the type and its getter
/// against the real kernel (#347).
String probeIdempotencyOwner(IdempotencyOwnerService service) =>
    service.ownerId;

final class ProbeOwner implements IdempotencyOwnerService {
  const ProbeOwner(this.ownerId);

  @override
  final String ownerId;
}
''';

  /// The durable use case the bootstrap wires: one checkpointed phase.
  final useCase = UseCaseAstEmitter().emit(
    const UseCaseSpec(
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
  /// `zuraffa_core`, resolves it, and runs the real analyzer. The package
  /// directory is handed back so a test can go on to execute the emitted
  /// code; it is removed when that test ends.
  Future<Directory> analyzeEmitted(Map<String, String> files) async {
    final temp = await Directory.systemTemp.createTemp('zcg_di_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_di_compiles_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ^3.0.3\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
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

  /// The bootstrap under test: one durable use case with an injected
  /// dependency, one supervised intent, in-memory persistence.
  final bootstrap = const DiBootstrapFactory().emitBootstrap(
    const DiBootstrapSpec(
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
    ),
  );

  /// The emitted artifacts a real application receives beside its bootstrap:
  /// the durable use case and both file-backed storage backends.
  Map<String, String> emittedPackageFiles() => <String, String>{
    'lib/support.dart': fixtureSupport,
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
    'lib/bootstrap.g.dart': bootstrap,
  };

  test(
    'the emitted bootstrap analyzes clean against real zuraffa_core',
    () async {
      await analyzeEmitted(emittedPackageFiles());
    },
  );

  test('the emitted bootstrap initializes, runs a durable task, dispatches a supervised intent and disposes', () async {
    final temp = await analyzeEmitted(emittedPackageFiles());

    // The driver is what an application's composition root writes. In-memory
    // storage keeps the run hermetic; Q26 is observed directly — recovery on
    // a fresh store answers an empty map rather than aborting startup.
    File(p.join(temp.path, 'bin', 'main.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
import 'dart:io';

import 'package:zcg_di_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_di_compiles_fixture/support.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final inventory = RecordingInventoryService();
  final syncCatalog = CountingSyncCatalogUseCase();
  final bootstrap = await ZuraffaBootstrap.initialize(
    persistence: ZfaPersistenceDescriptor.inMemory(),
    ownerId: 'host-owner-7',
    inventory: inventory,
    syncCatalogUseCase: syncCatalog,
  );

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
  if (probeIdempotencyOwner(const ProbeOwner('probe')) != 'probe') {
    stderr.writeln('the kernel owner port did not answer its ownerId');
    exitCode = 1;
    return;
  }

  if (bootstrap.startupTaskRecoveryResults.isNotEmpty) {
    stderr.writeln('recovery on a fresh store must answer nothing');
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
''');
    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'run',
      p.join(temp.path, 'bin', 'main.dart'),
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason: 'emitted code failed to run:\n${run.stderr}',
    );
    expect(run.stdout, contains('BOOTSTRAP_OK'));
  });
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _zuraffaCorePackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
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
