import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

import '../../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the durable emitters (AGENTS.md rule 4, #79).
///
/// `bootstrap_ast_emitter_test` and `usecase_ast_emitter_test` assert shape
/// and parse-validity: syntax, never semantics. This gate writes the emitters'
/// REAL output into a temp package that depends on the resolved
/// `zuraffa_core`, runs the real analyzer over it, and then executes it.
///
/// Both halves have caught what a parse-only suite cannot:
///
///  * the analyzer half caught a `ZfaTaskRegistry` type literal standing
///    where an instance belonged, a dropped `return`, final fields left
///    uninitialized by shadowing locals, and a missing `runtime.dart`
///    import for `Result` / `AppFailure` / `ZfaContext`;
///  * the execution half catches a contract the analyzer accepts: a
///    constructor whose arguments are wired but whose behaviour is wrong.
///
/// The input/output/dependency types are hand-written here on the wire
/// surface a generated `@ZorphyEntity` exposes (`toWire()` and
/// `static fromWire(wire, mode:)` answering a `ZorphyBoundaryResult`), the
/// same stand-in `zuraffa_core`'s own durable tests use. What is measured is
/// the EMITTED code, never the codegen toolchain.
void main() {
  final coreRoot = _zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the compiles-clean gate needs the resolved zuraffa_core dependency',
    );
    return;
  }
  // The annotation is a caret too, so a fresh resolve picks the newest one
  // even when it is newer than the kernel's descriptor API. Pin the version
  // this checkout resolved.
  final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (zorphyAnnotationRoot == null) {
    markTestSkipped(
      'zorphy_annotation package root not resolvable from '
      'package_config.json: the compiles-clean gate needs it',
    );
    return;
  }

  /// The hand-written types the emitted use case names: the input and output
  /// models on the generated wire surface, and the injected dependency.
  const fixtureSupport = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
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

  @override
  String toString() => 'CheckoutInput($orderId, $cents)';

  // 3.7.0: the archetype base declares the wire encoder with the recursion
  // policy a generic hop forwards, and every intent carries a canonical digest.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'orderId': orderId, 'cents': cents};

  String intentDigest() => ZorphyIntentDigest.compute('CheckoutInput', toWire());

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

final class Capture {
  const Capture({required this.captureId});

  final String captureId;

  Map<String, Object?> toWire() => <String, Object?>{'captureId': captureId};

  static ZorphyBoundaryResult<Capture> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final captureId = wire['captureId'];
    if (captureId is! String) {
      return BoundaryErr<Capture>(
        targetType: 'Capture',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Capture>(Capture(captureId: captureId));
  }
}

abstract interface class PaymentService {
  Future<Result<Capture, AppFailure>> capture(
    Receipt receipt,
    ZfaContext context,
  );
}

final class RecordingPaymentService implements PaymentService {
  RecordingPaymentService({this.onCapture});

  /// Runs inside `capture`, BEFORE its checkpoint: the crash driver
  /// terminates the process from here, with phase 1 committed and phase 2
  /// pending — the mid-task state crash recovery exists for.
  final void Function(Receipt receipt)? onCapture;

  final List<Receipt> captured = <Receipt>[];

  @override
  Future<Result<Capture, AppFailure>> capture(
    Receipt receipt,
    ZfaContext context,
  ) async {
    captured.add(receipt);
    onCapture?.call(receipt);
    return Result<Capture, AppFailure>.ok(
      Capture(captureId: 'cap-${receipt.receiptId}'),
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
  RecordingInventoryService({this.onReserve});

  /// Runs inside `reserve`, before the result is returned: the crash driver
  /// terminates the process from here, after the reservation checkpoint is
  /// written and before any later phase can run.
  final void Function(CheckoutInput input)? onReserve;

  final List<CheckoutInput> reserved = <CheckoutInput>[];

  @override
  Future<Result<Receipt, AppFailure>> reserve(
    CheckoutInput input,
    ZfaContext context,
  ) async {
    reserved.add(input);
    onReserve?.call(input);
    return Result<Receipt, AppFailure>.ok(
      Receipt(receiptId: 'rcpt-${input.orderId}'),
    );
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

  final useCase = UseCaseAstEmitter().emit(
    const UseCaseEmissionSpec(
      name: 'OrderCheckout',
      inputType: 'CheckoutInput',
      outputType: 'Receipt',
      isDurable: true,
      // The emitted library must see the types it names, exactly as a real
      // consumer's spec passes its own model imports.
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

  /// A TWO-phase durable task (`reserve` then `capture`), so a crash inside
  /// the second phase leaves the first phase's checkpoint committed: the
  /// exact mid-task state crash recovery exists for.
  final twoPhaseUseCase = UseCaseAstEmitter().emit(
    const UseCaseEmissionSpec(
      name: 'OrderCheckout',
      inputType: 'CheckoutInput',
      outputType: 'Capture',
      isDurable: true,
      imports: <String>['support.dart'],
      identityFields: <String>['orderId'],
      dependencies: <UseCaseDependencySpec>[
        UseCaseDependencySpec(
          type: 'InventoryService',
          name: 'inventoryService',
        ),
        UseCaseDependencySpec(type: 'PaymentService', name: 'paymentService'),
      ],
      phases: <DurablePhaseSpec>[
        DurablePhaseSpec(
          name: 'reserve',
          inputType: 'CheckoutInput',
          outputType: 'Receipt',
          executeExpression:
              'inventoryService.reserve(phaseInput, runtime.context)',
        ),
        DurablePhaseSpec(
          name: 'capture',
          inputType: 'Receipt',
          outputType: 'Capture',
          executeExpression:
              'paymentService.capture(phaseInput, runtime.context)',
        ),
      ],
    ),
  );

  /// Writes [files] into a fresh package that depends on the resolved
  /// `zuraffa_core`, resolves it, and runs the real analyzer. The package
  /// directory is handed back so a test can go on to execute the emitted
  /// code; it is removed when that test ends.
  Future<Directory> analyzeEmitted(Map<String, String> files) async {
    final temp = await Directory.systemTemp.createTemp('zcg_durable_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_durable_compiles_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  sqlite3: ^3.0.0\n'
      '  zorphy_annotation: ^3.0.3\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dependency_overrides:\n'
      '  zorphy_annotation:\n'
      '    path: ${zorphyAnnotationRoot.path}\n',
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

  test('an AppBootstrap and its durable use case analyze clean', () async {
    final bootstrap = const BootstrapAstEmitter().emit(
      const BootstrapSpec(
        backend: BootstrapStorageBackend.inMemory,
        tasks: <BootstrapTaskRegistrationSpec>[
          BootstrapTaskRegistrationSpec(
            taskName: 'OrderCheckout',
            useCaseType: 'OrderCheckoutUseCase',
          ),
        ],
        imports: <String>['checkout_usecase.g.dart'],
      ),
    );
    await analyzeEmitted(<String, String>{
      'lib/support.dart': fixtureSupport,
      'lib/checkout_usecase.g.dart': useCase,
      'lib/bootstrap.g.dart': bootstrap,
    });
  });

  test('the emitted bootstrap runs a durable task end to end', () async {
    final bootstrap = const BootstrapAstEmitter().emit(
      const BootstrapSpec(
        backend: BootstrapStorageBackend.inMemory,
        tasks: <BootstrapTaskRegistrationSpec>[
          BootstrapTaskRegistrationSpec(
            taskName: 'OrderCheckout',
            useCaseType: 'OrderCheckoutUseCase',
          ),
        ],
        imports: <String>['checkout_usecase.g.dart'],
      ),
    );
    final temp = await analyzeEmitted(<String, String>{
      'lib/support.dart': fixtureSupport,
      'lib/checkout_usecase.g.dart': useCase,
      'lib/bootstrap.g.dart': bootstrap,
    });

    // The driver is what an application's composition root writes: open the
    // bootstrap with its registered use cases, then recover and run.
    File(p.join(temp.path, 'bin', 'main.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
import 'dart:io';

import 'package:zcg_durable_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_durable_compiles_fixture/checkout_usecase.g.dart';
import 'package:zcg_durable_compiles_fixture/support.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final inventory = RecordingInventoryService();
  // The composition root builds each durable use case with its own
  // dependencies and hands it to the bootstrap, which registers it.
  // The bootstrap owns the runner; each use case is BUILT on it through a
  // factory, so it can never be bound to a foreign runner.
  final bootstrap = await AppBootstrap.open(
    createOrderCheckoutUseCase: (runner) =>
        OrderCheckoutUseCase(runner, inventoryService: inventory),
  );

  final recovered = await bootstrap.resumeAll(ZfaContext.root());
  if (recovered.isNotEmpty) {
    stderr.writeln('resumeAll on a fresh store must answer nothing');
    exitCode = 1;
    return;
  }

  final outcome = await bootstrap.orderCheckoutUseCase(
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
  await bootstrap.close();
  stdout.writeln('DURABLE_OK');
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
    expect(run.stdout, contains('DURABLE_OK'));
  });

  test(
    'a task that crashes mid-phase is recovered by a NEW process through the '
    'emitted bootstrap, without re-running the committed phase',
    () async {
      // A FILE-backed bootstrap: the crash is a real process exit, so the
      // recovery process must find the task on disk.
      final bootstrap = const BootstrapAstEmitter().emit(
        const BootstrapSpec(
          backend: BootstrapStorageBackend.jsonl,
          // The bootstrap names the storage class, so the class must be in
          // the library: embed the backend's own emitted source.
          embedStorage: true,
          tasks: <BootstrapTaskRegistrationSpec>[
            BootstrapTaskRegistrationSpec(
              taskName: 'OrderCheckout',
              useCaseType: 'OrderCheckoutUseCase',
            ),
          ],
          imports: <String>['checkout_usecase.g.dart'],
        ),
      );
      final temp = await analyzeEmitted(<String, String>{
        'lib/support.dart': fixtureSupport,
        'lib/checkout_usecase.g.dart': twoPhaseUseCase,
        'lib/bootstrap.g.dart': bootstrap,
      });

      // One driver, two modes. `crash` runs the task and dies inside phase 2
      // via exit(); `recover` reopens the SAME file in a fresh process.
      // The side-effect ledger is a separate append-only file, so it
      // survives the crash and is readable by the recovering process.
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'dart:io';

import 'package:zcg_durable_compiles_fixture/bootstrap.g.dart';
import 'package:zcg_durable_compiles_fixture/checkout_usecase.g.dart';
import 'package:zcg_durable_compiles_fixture/support.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// Runs [body]; if it raises a failure, records `FAIL:<message>` and exits 1.
Future<void> guard(String ledgerPath, Future<void> Function() body) async {
  try {
    await body();
  } on Object catch (error) {
    File(ledgerPath).writeAsStringSync('FAIL:$error\n', mode: FileMode.append);
    exit(1);
  }
}

Future<void> main(List<String> args) async {
  final mode = args[0];
  final storeFile = File(args[1]);
  final ledgerPath = args[2];
  final ledger = File(ledgerPath);

  if (mode == 'crash') {
    await guard(ledgerPath, () async {
      final bootstrap = await AppBootstrap.open(
        storeFile,
        ownerId: 'crash-recovery-fixture',
        createOrderCheckoutUseCase: (runner) => OrderCheckoutUseCase(
          runner,
          inventoryService: RecordingInventoryService(
            onReserve: (_) =>
                ledger.writeAsStringSync('reserve\n', mode: FileMode.append),
          ),
          // Phase 1 is committed by the time phase 2 runs. Dying HERE leaves
          // exactly the mid-task state recovery exists for.
          paymentService: RecordingPaymentService(
            onCapture: (_) {
              ledger.writeAsStringSync('capture\n', mode: FileMode.append);
              exit(9);
            },
          ),
        ),
      );
      final outcome = await bootstrap.orderCheckoutUseCase(
        const CheckoutInput(orderId: 'ord-crash', cents: 2500),
        ZfaContext.root(),
      );
      // Unreachable: the phase exits the process before returning.
      stderr.writeln('task unexpectedly returned: ${outcome.errorOrNull}');
      exit(2);
    });
    return;
  }

  // mode == 'recover': a brand-new process reopens the same store.
  await guard(ledgerPath, () async {
    var reservesAfterReopen = 0;
    var capturesAfterReopen = 0;
    final bootstrap = await AppBootstrap.open(
      storeFile,
      ownerId: 'crash-recovery-fixture',
      createOrderCheckoutUseCase: (runner) => OrderCheckoutUseCase(
        runner,
        inventoryService: RecordingInventoryService(
          onReserve: (_) => reservesAfterReopen++,
        ),
        paymentService: RecordingPaymentService(
          onCapture: (_) => capturesAfterReopen++,
        ),
      ),
    );
    final recovered = await bootstrap.resumeAll(ZfaContext.root());
    if (recovered.length != 1) {
      throw StateError('resumeAll answered ${recovered.length} task(s), not 1');
    }
    final outcome = recovered.single;
    final value = outcome.result.valueOrNull;
    if (value is! Capture || value.captureId != 'cap-rcpt-ord-crash') {
      throw StateError(
        'recovered task did not complete: ${outcome.result.errorOrNull}',
      );
    }
    if (reservesAfterReopen != 0) {
      throw StateError('committed phase 1 re-ran ${reservesAfterReopen}x');
    }
    if (capturesAfterReopen != 1) {
      throw StateError('interrupted phase 2 ran ${capturesAfterReopen}x, not 1x');
    }
    await bootstrap.close();
    stdout.writeln('RECOVERED');
  });
}
''');

      final storeFile = p.join(temp.path, 'durable.jsonl');
      final ledger = p.join(temp.path, 'ledger.log');

      final crash = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        p.join(temp.path, 'bin', 'main.dart'),
        'crash',
        storeFile,
        ledger,
      ], workingDirectory: temp.path);
      // The process died INSIDE phase 2 — a hard crash, not a Dart error.
      expect(
        crash.exitCode,
        9,
        reason: 'crash mode must exit(9) from inside phase 2:\n${crash.stderr}',
      );
      expect(File(ledger).readAsStringSync().split('\n'), <String>[
        'reserve',
        'capture',
        '',
      ], reason: 'phase 1 ran, then the process died inside phase 2');

      final recover = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        p.join(temp.path, 'bin', 'main.dart'),
        'recover',
        storeFile,
        ledger,
      ], workingDirectory: temp.path);
      expect(
        recover.exitCode,
        0,
        reason:
            'recovery process failed:\n'
            'stderr:\n${recover.stderr}\n'
            'ledger:\n${File(ledger).readAsStringSync()}',
      );
      expect(recover.stdout, contains('RECOVERED'));
    },
  );

  test('an embedded-storage bootstrap analyzes clean', () async {
    final bootstrap = const BootstrapAstEmitter().emit(
      const BootstrapSpec(
        backend: BootstrapStorageBackend.sqlite,
        embedStorage: true,
      ),
    );
    await analyzeEmitted(<String, String>{'lib/bootstrap.g.dart': bootstrap});
  });

  test('the sqlite and jsonl backends analyze clean', () async {
    final factory = const DurableStorageFactory();
    await analyzeEmitted(<String, String>{
      'lib/sqlite_durable_storage.g.dart': factory.emit(
        DurableStorageBackend.sqlite,
        coreVersion: 'unversioned',
      ),
    });
    await analyzeEmitted(<String, String>{
      'lib/jsonl_durable_storage.g.dart': factory.emit(
        DurableStorageBackend.jsonl,
        coreVersion: 'unversioned',
      ),
    });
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
