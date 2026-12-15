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
