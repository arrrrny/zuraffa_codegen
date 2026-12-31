import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';
import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the view emitter (AGENTS.md rule 15 / rule 4,
/// this issue's `view` row).
///
/// The per-plugin suite asserts what the emitter *says* — the slice-getter
/// text. This gate writes the emitted `<Entity>View` beside the real emitted
/// controller, the UI-state sibling it reads, and the entity its `Product`
/// slice is typed by, into a package resolving the facade this generator
/// emits, then runs `dart analyze --fatal-infos` with the consumer lint set.
/// The view names `ZfaSignal` / `AsyncSlice` and the ui-state/entity types, so
/// those must resolve against the kernel and the declared siblings.
void main() {
  test('the emitted view compiles against the real zuraffa line', () {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail(
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
      );
    }

    final temp = Directory.systemTemp.createTempSync('zcg_view_clean_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final facade = emitFacade(workspace: temp, coreRoot: coreRoot);
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_view_compiles', emitted: facade, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

    const feature = VpcFeature(
      entity: 'Product',
      feature: 'product',
      outputRoot: 'lib/src/presentation',
      entityPath: 'lib/src/domain/entities/product/product.dart',
      intentsPath: 'lib/src/domain/intents/product_intents.dart',
      intents: [
        VpcIntent(
          name: 'LoadProduct',
          usecase: 'GetProductUseCase',
          resultType: 'Product',
          slice: 'activeSlice',
        ),
        VpcIntent(
          name: 'ResetProduct',
          usecase: 'ResetProductUseCase',
          resultType: 'void',
          slice: 'resetSlice',
        ),
      ],
    );

    // The sibling libraries the view imports: the emitted controller (the view
    // mirrors the controller's feature), the UI state, and the entity its
    // Product slice is typed by.
    _write(
      '${app.path}/lib/src/domain/entities/product/product.dart',
      _entitySource,
    );
    _write(
      '${app.path}/lib/src/domain/intents/product_intents.dart',
      _intentsSource,
    );
    _write(
      '${app.path}/lib/src/domain/usecases/get_product_use_case.dart',
      _entityUseCaseSource,
    );
    _write(
      '${app.path}/lib/src/domain/usecases/reset_product_use_case.dart',
      _voidUseCaseSource,
    );
    _write(
      '${app.path}/lib/src/presentation/product/product_ui_state.zfa.dart',
      _uiStateSource,
    );
    _write(
      '${app.path}/lib/src/presentation/product/product_controller.zfa.dart',
      ControllerPlugin().emitController(
        feature,
        coreVersion: zuraffaCoreVersion(),
      ),
    );
    _write(
      '${app.path}/lib/src/presentation/product/product_view.zfa.dart',
      ViewPlugin().emitView(feature),
    );

    final environment = <String, String>{
      if (Platform.environment['PUB_CACHE'] case final String cache)
        if (cache.isNotEmpty) 'PUB_CACHE': cache,
    };
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final analyze = Process.runSync(
      Platform.resolvedExecutable,
      ['analyze', '--fatal-infos'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted view is not clean:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );
  });
}

/// The consumer's analysis gate: lints recommended plus the extra rule the
/// `zuraffa_agent` checkout enables, over strict type checking. Copied from
/// `test/plugins/controller/controller_compiles_clean_test.dart` (the model for
/// this presentation-layer gate).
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

/// The UI-state sibling the view reads its slices from.
const _uiStateSource = '''
import 'package:zuraffa/zuraffa.dart';

import '../../domain/entities/product/product.dart';

class ProductUiState {
  const ProductUiState({
    this.activeSlice = const AsyncSlice<Product>.idle(),
    this.resetSlice = const AsyncSlice<void>.idle(),
  });

  final AsyncSlice<Product> activeSlice;
  final AsyncSlice<void> resetSlice;

  ProductUiState copyWith({
    AsyncSlice<Product>? activeSlice,
    AsyncSlice<void>? resetSlice,
  }) => ProductUiState(
    activeSlice: activeSlice ?? this.activeSlice,
    resetSlice: resetSlice ?? this.resetSlice,
  );
}
''';

/// The minimal entity the view's Product slice is typed by.
const _entitySource = '''
class Product {
  const Product(this.id);

  final int id;
}
''';

/// The intents library the feature declares (the controller references it).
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
import 'dart:async';

import 'package:zuraffa/zuraffa.dart';

import '../entities/product/product.dart';
import '../intents/product_intents.dart';

class GetProductUseCase {
  final List<Completer<Result<Product, AppFailure>>> pending =
      <Completer<Result<Product, AppFailure>>>[];

  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) {
    final completer = Completer<Result<Product, AppFailure>>();
    pending.add(completer);
    return completer.future;
  }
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

/// Writes [content] to [path], creating parents.
void _write(String path, String content) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(content);
}
