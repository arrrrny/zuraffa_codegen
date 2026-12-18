import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';
import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the controller emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#643).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics. This gate writes the emitted controller beside a
/// real UI-state sibling, an intents library of its own and the use-case
/// libraries it imports, into a package that resolves the facade this
/// generator emits, then runs `dart analyze --fatal-infos` with the consuming
/// app's strict lint set (the `zuraffa_agent` `analysis_options.yaml`: lints
/// recommended + `avoid_redundant_argument_values` + strict raw types).
void main() {
  test('controller emits Dart dart analyze --fatal-infos accepts under the '
      'consumer lint set', () {
    final coreRoot = zuraffaCorePackageRoot();
    expect(
      coreRoot,
      isNotNull,
      reason:
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved kernel dependency',
    );

    final temp = Directory.systemTemp.createTempSync('zcg_controller_clean_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot!);
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_controller_compiles', emitted: emitted, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

    const feature = VpcFeature(
      entity: 'Product',
      feature: 'product',
      outputRoot: 'lib/src/presentation',
      // Distinct libraries: the controller names the entity in
      // `AsyncSlice<Product>` and the intents in `_run<Intent>` signatures,
      // and importing one library does not re-export the other
      // (zuraffa_codegen#646).
      entityPath: 'lib/src/domain/entities/product/product.dart',
      intentsPath: 'lib/src/domain/intents/product_intents.dart',
      intents: [
        VpcIntent(
          name: 'LoadProduct',
          usecase: 'GetProductUseCase',
          resultType: 'Product',
          slice: 'activeSlice',
        ),
        // A void result settles through the same handler: `data: value` on a
        // void slice and `ok(value)` on an `Object?` are both void_checks.
        VpcIntent(
          name: 'ResetProduct',
          usecase: 'ResetProductUseCase',
          resultType: 'void',
          slice: 'resetSlice',
        ),
      ],
    );

    final featureDir = Directory('${app.path}/lib/src/presentation/product')
      ..createSync(recursive: true);
    File('${featureDir.path}/product_ui_state.zfa.dart')
        .writeAsStringSync(_uiStateSource);
    File('${featureDir.path}/product_controller.zfa.dart')
        .writeAsStringSync(ControllerPlugin().emitController(feature));

    final entity = File(
      '${app.path}/lib/src/domain/entities/product/product.dart',
    )..createSync(recursive: true);
    entity.writeAsStringSync(_entitySource);

    final intents = File(
      '${app.path}/lib/src/domain/intents/product_intents.dart',
    )..createSync(recursive: true);
    intents.writeAsStringSync(_intentsSource);

    final useCases = Directory('${app.path}/lib/src/domain/usecases')
      ..createSync(recursive: true);
    File('${useCases.path}/get_product_use_case.dart')
        .writeAsStringSync(_entityUseCaseSource);
    File('${useCases.path}/reset_product_use_case.dart')
        .writeAsStringSync(_voidUseCaseSource);

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted controller is not clean:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );

    // The analyze verdict is static: it proves `_state.dispose()` resolves,
    // never that the emitted dispose releases the island. This runtime proof
    // records a throwaway subscriber with the kernel's
    // `ZfaSignalLeakDetector`, keeps the controller itself reachable, and then
    // drops every other strong reference: a dispose that only marks a flag
    // leaves the subscriber retained through the live signal's subscriber set
    // (arrrrny/zuraffa_codegen#868).
    File('${app.path}/bin/leak_proof.dart')
      ..parent.createSync()
      ..writeAsStringSync(_leakProofSource);

    final proofRun = Process.runSync(
      Platform.resolvedExecutable,
      ['run', 'bin/leak_proof.dart'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      proofRun.exitCode,
      0,
      reason:
          'the emitted controller does not release its state signal:\n'
          '${proofRun.stdout}\n${proofRun.stderr}',
    );
    // A GC hiccup is inconclusive, not a pass: the proof says so itself, and
    // the gate must not read silence as release.
    expect(
      proofRun.stdout,
      contains('released:'),
      reason: 'the leak proof did not certify a release:\n${proofRun.stdout}',
    );
  });
}

/// The consumer's analysis gate: lints recommended plus the extra rule the
/// `zuraffa_agent` checkout enables, over strict type checking.
const _strictLints = '''
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    - avoid_redundant_argument_values
''';

/// The UI-state sibling the controller imports and patches.
const _uiStateSource = '''
import 'package:zuraffa/zuraffa.dart';

import '../../domain/entities/product/product.dart';

class ProductUiState {
  const ProductUiState();

  ProductUiState copyWith({
    AsyncSlice<Product>? activeSlice,
    AsyncSlice<void>? resetSlice,
  }) => this;

  AsyncSlice<Product> get activeSlice => AsyncSlice<Product>.idle();

  AsyncSlice<void> get resetSlice => AsyncSlice<void>.idle();
}
''';

/// The entity library the controller imports for `AsyncSlice<Product>`.
const _entitySource = '''
class Product {
  const Product();
}
''';

/// The intents library the controller imports: the command classes.
const _intentsSource = '''
import 'package:zuraffa/zuraffa.dart';

class LoadProductIntent implements ZorphyIntentBase {
  const LoadProductIntent();

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};

  String intentDigest() => 'LoadProductIntent';
}

class ResetProductIntent implements ZorphyIntentBase {
  const ResetProductIntent();

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};

  String intentDigest() => 'ResetProductIntent';
}
''';

const _entityUseCaseSource = '''
import 'package:zuraffa/zuraffa.dart';

import '../entities/product/product.dart';
import '../intents/product_intents.dart';

class GetProductUseCase {
  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) async => Result<Product, AppFailure>.ok(const Product());
}
''';

const _voidUseCaseSource = '''
import 'package:zuraffa/zuraffa.dart';

import '../intents/product_intents.dart';

class ResetProductUseCase {
  Future<Result<void, AppFailure>> call(
    ResetProductIntent intent,
    ZfaContext ctx,
  ) async => Result<void, AppFailure>.ok(null);
}
''';

/// The runtime half of the gate: it drives the emitted controller's
/// `dispose()` against the kernel's real signal graph and watches a subscriber
/// with `ZfaSignalLeakDetector`.
///
/// The controller stays reachable for the whole proof (the leak is only
/// meaningful while the owner lives); the subscriber's owner and the subscriber
/// itself are dropped before the collection pass, so the signal's subscriber
/// set is the only thing that can retain it.
const _leakProofSource = r'''
import 'dart:async';
import 'dart:io';

import 'package:zuraffa/zuraffa.dart';

import 'package:zcg_controller_compiles/src/domain/intents/product_intents.dart';
import 'package:zcg_controller_compiles/src/domain/usecases/get_product_use_case.dart';
import 'package:zcg_controller_compiles/src/domain/usecases/reset_product_use_case.dart';
import 'package:zcg_controller_compiles/src/presentation/product/product_controller.zfa.dart';
import 'package:zcg_controller_compiles/src/presentation/product/product_ui_state.zfa.dart';

/// Real collection pressure: allocate until a probe weak reference clears,
/// yielding between rounds. Returns whether a collection was observed.
Future<bool> forceGc() async {
  final probe = WeakReference<Object>(Object());
  for (var round = 0; round < 200 && probe.target != null; round++) {
    final sink = <Object>[];
    for (var i = 0; i < 2000; i++) {
      sink.add(Object());
    }
    sink.length;
    await Future<void>.delayed(Duration.zero);
  }
  return probe.target == null;
}

/// Subscribes a throwaway effect to the controller's state signal and returns:
/// neither the effect's owner nor the effect survives this frame, so only the
/// signal's subscriber set can retain the effect.
void subscribeAndForget(
  ZfaSignalLeakDetector detector,
  ProductController controller,
) {
  final owner = Object();
  final effect = ZfaEffect(owner, () {
    controller.state.value;
  });
  detector.watch(effect);
}

/// Drives dispatch across dispose: the signal is dead afterwards, so the
/// in-flight call must settle without a raw `StateError`, and a call issued
/// after dispose must answer the kernel's typed `controller.disposed` failure.
Future<void> proveDisposedDispatchGuard() async {
  final controller = ProductController(
    const ProductUiState(),
    GetProductUseCase(),
    ResetProductUseCase(),
  );
  final ctx = ZfaContext.root();
  final inFlight = controller.dispatch(const LoadProductIntent(), ctx);
  controller.dispose();
  try {
    await inFlight;
  } on Object catch (error) {
    stdout.writeln('in-flight dispatch threw after dispose: $error');
    exitCode = 1;
    return;
  }
  final afterDispose = await controller.dispatch(
    const LoadProductIntent(),
    ctx,
  );
  final code = afterDispose.errorOrNull?.code;
  if (code != 'controller.disposed') {
    stdout.writeln(
      'post-dispose dispatch answered '
      '${afterDispose.isOk ? 'Ok' : 'Err($code)'} - '
      'expected Err(controller.disposed)',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln('disposed: in-flight settled, post-dispose typed');
}

Future<void> main() async {
  final controller = ProductController(
    const ProductUiState(),
    GetProductUseCase(),
    ResetProductUseCase(),
  );
  final detector = ZfaSignalLeakDetector();
  subscribeAndForget(detector, controller);
  controller.dispose();
  var collected = false;
  var certified = false;
  for (var attempt = 0; attempt < 3 && !certified; attempt++) {
    final report = await detector.verify(() async {
      collected = collected || await forceGc();
    });
    certified = report.certified;
  }
  // The controller is the point of the proof and stays reachable: a dispose
  // that only marks a flag leaves the recorded subscriber retained through the
  // live signal.
  if (!controller.state.isOwnerAlive) {
    stdout.writeln('the controller owner died - the proof is vacuous');
    exitCode = 1;
    return;
  }
  if (!collected) {
    stdout.writeln('inconclusive: no collection was observed');
    return;
  }
  if (!certified) {
    stdout.writeln('LEAK: a subscriber survived dispose');
    exitCode = 1;
    return;
  }
  stdout.writeln('released: 1 watched, 0 retained');
  await proveDisposedDispatchGuard();
}
''';
