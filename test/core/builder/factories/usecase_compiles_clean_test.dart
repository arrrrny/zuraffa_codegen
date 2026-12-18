import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';

import '../../../support/compiles_clean_gate.dart';
import '../../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the durable use-case emitter's retry policy
/// (AGENTS.md rules 4 and 15).
///
/// The factory suite asserts what the emitter *says*: `contains('backoff:
/// retryBackoff')` passes whether or not the identifier resolves. That is how
/// a private `_retryBackoff` shipped: the generated library imports the
/// declaration library, but no import can make a private name visible. This
/// gate writes the emitter's real output into a throwaway package whose
/// declaration library defines a public `retryBackoff`, resolves the actual
/// `zuraffa_core`, and runs `dart analyze` over it.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_usecase_compiles_'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('a re-emitted retry policy compiles against the real kernel', () async {
    final coreRoot = zuraffaCorePackageRoot();
    final zorphyRoot = resolvedPackageRoot('zorphy_annotation');
    if (coreRoot == null || zorphyRoot == null) {
      markTestSkipped(
        'zuraffa_core / zorphy_annotation package roots not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved '
        'dependencies',
      );
      return;
    }

    final useCase = CodeBuilderFactory.emit(
      UseCaseFactory.durableUseCase(
        name: 'UpdateProduct',
        inputType: 'UpdateProductInput',
        outputType: 'Product',
        version: 1,
        identityFields: const ['id'],
        dependencies: const ['ProductRepository'],
        typeImports: const {
          'UpdateProductInput': 'package:zcg_usecase_compiles/retrying.dart',
          'Product': 'package:zcg_usecase_compiles/retrying.dart',
        },
        retryPolicy: const DurableInvocation(
          type: 'ZfaTaskRetryPolicy',
          arguments: <String, Object?>{
            'maxAttempts': 3,
            'jitter': 0.25,
            'backoff': DurableIdentifier('retryBackoff'),
            'maxDelay': DurableInvocation(
              type: 'Duration',
              arguments: <String, Object?>{'seconds': 5},
            ),
          },
        ),
        phases: const [
          DurablePhase(
            name: 'execute',
            inputType: 'UpdateProductInput',
            outputType: 'Product',
            serviceField: '_productRepository',
            executeMethod: 'update',
          ),
        ],
      ),
    );

    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_usecase_compiles\n'
          'environment:\n'
          '  sdk: ^3.13.0\n'
          'dependencies:\n'
          '  zuraffa_core:\n'
          '    path: ${coreRoot.path}\n'
          '  zorphy_annotation: ^3.3.7\n'
          'dependency_overrides:\n'
          '  zorphy_annotation:\n'
          '    path: ${zorphyRoot.path}\n',
      // The declaration library: the public identifier the policy names lives
      // here, and the generated library imports it for its own types.
      'lib/retrying.dart': '''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

Duration retryBackoff(int attempt) => Duration(milliseconds: attempt * 10);

final class UpdateProductInput implements ZorphyIntentBase, ZorphyIntentDigestible {
  const UpdateProductInput({required this.id});

  final String id;

  @override
  bool operator ==(Object other) =>
      other is UpdateProductInput && other.id == id;

  @override
  int get hashCode => id.hashCode;

  // 3.7.0: the archetype base declares the wire encoder with the recursion
  // policy a generic hop forwards, and every intent carries a canonical digest.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};

  String intentDigest() =>
      ZorphyIntentDigest.compute('UpdateProductInput', toWire());

  static ZorphyBoundaryResult<UpdateProductInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<UpdateProductInput>(
        targetType: 'UpdateProductInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<UpdateProductInput>(UpdateProductInput(id: id));
  }
}

final class Product {
  const Product({required this.id});

  final String id;

  Map<String, Object?> toWire() => <String, Object?>{'id': id};

  static ZorphyBoundaryResult<Product> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<Product>(
        targetType: 'Product',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Product>(Product(id: id));
  }
}

final class ProductRepository {
  // A generated `*Repository` contract takes the runtime context as its
  // trailing POSITIONAL parameter and knows no `requestId` -- that is the shape
  // the durable use-case emitter calls (zuraffa_codegen#504), so a fixture that
  // declares named `requestId`/`context` measures a repository that does not
  // exist.
  Future<Result<Product, AppFailure>> update(
    UpdateProductInput input,
    ZfaContext context,
  ) async => Result<Product, AppFailure>.ok(Product(id: input.id));
}
''',
      'lib/update_product_use_case.dart': useCase,
    };

    final report = await PooledCompilesCleanGate(
      processes: const LocalZfaProcessManager(),
      workspace: temp,
      concurrency: 1,
    ).run([CompilesCleanFixture(name: 'durable_retry_policy', files: files)]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason:
          'emitted retry policy does not compile:\n'
          '${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  });

  test('a mapped phase argument compiles against the real kernel', () async {
    // zuraffa_codegen#947: a `{from, to}` mapping is emitted in the generated
    // repository contract's parameter order, never the phase's declaration
    // order. The factory suite pins that order as a RegExp over source text,
    // which proves the string but not that the ordered call type-checks. The
    // stub repository below declares DISTINCT parameter types, so a swapped
    // order is an analyzer error instead of a silently wrong call.
    final coreRoot = zuraffaCorePackageRoot();
    final zorphyRoot = resolvedPackageRoot('zorphy_annotation');
    if (coreRoot == null || zorphyRoot == null) {
      markTestSkipped(
        'zuraffa_core / zorphy_annotation package roots not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved '
        'dependencies',
      );
      return;
    }

    final useCase = CodeBuilderFactory.emit(
      UseCaseFactory.durableUseCase(
        name: 'PatchProduct',
        inputType: 'PatchProductInput',
        outputType: 'Product',
        version: 1,
        identityFields: const ['id'],
        dependencies: const ['ProductRepository'],
        typeImports: const {
          'PatchProductInput': 'package:zcg_usecase_compiles/patching.dart',
          'Product': 'package:zcg_usecase_compiles/patching.dart',
        },
        phases: const [
          DurablePhase(
            name: 'patch',
            inputType: 'PatchProductInput',
            outputType: 'Product',
            serviceField: '_productRepository',
            executeMethod: 'patch',
            // Declared delta-first: the contract (id, delta) must win.
            arguments: [
              PhaseArgument.mapped(
                expression: 'stepInput.delta',
                parameter: 'delta',
              ),
              PhaseArgument.mapped(expression: 'stepInput.id', parameter: 'id'),
            ],
          ),
        ],
      ),
    );

    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_usecase_compiles\n'
          'environment:\n'
          '  sdk: ^3.13.0\n'
          'dependencies:\n'
          '  zuraffa_core:\n'
          '    path: ${coreRoot.path}\n'
          '  zorphy_annotation: ^3.3.7\n'
          'dependency_overrides:\n'
          '  zorphy_annotation:\n'
          '    path: ${zorphyRoot.path}\n',
      'lib/patching.dart': '''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

final class PatchProductInput implements ZorphyIntentBase, ZorphyIntentDigestible {
  const PatchProductInput({required this.id, required this.delta});

  final String id;
  final int delta;

  @override
  bool operator ==(Object other) =>
      other is PatchProductInput && other.id == id && other.delta == delta;

  @override
  int get hashCode => Object.hash(id, delta);

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id, 'delta': delta};

  String intentDigest() =>
      ZorphyIntentDigest.compute('PatchProductInput', toWire());

  static ZorphyBoundaryResult<PatchProductInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    final delta = wire['delta'];
    if (id is! String || delta is! int) {
      return BoundaryErr<PatchProductInput>(
        targetType: 'PatchProductInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<PatchProductInput>(
      PatchProductInput(id: id, delta: delta),
    );
  }
}

final class Product {
  const Product({required this.id, required this.delta});

  final String id;
  final int delta;

  Map<String, Object?> toWire() => <String, Object?>{'id': id, 'delta': delta};

  static ZorphyBoundaryResult<Product> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    final delta = wire['delta'];
    if (id is! String || delta is! int) {
      return BoundaryErr<Product>(
        targetType: 'Product',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Product>(Product(id: id, delta: delta));
  }
}

final class ProductRepository {
  // Distinct types, contract order (id, delta): a mapped call emitted in the
  // phase's declaration order passes an int where a String is declared.
  Future<Result<Product, AppFailure>> patch(
    String id,
    int delta,
    ZfaContext context,
  ) async => Result<Product, AppFailure>.ok(Product(id: id, delta: delta));
}
''',
      'lib/patch_product_use_case.dart': useCase,
    };

    final report =
        await PooledCompilesCleanGate(
          processes: const LocalZfaProcessManager(),
          workspace: temp,
          concurrency: 1,
        ).run([
          CompilesCleanFixture(name: 'durable_mapped_arguments', files: files),
        ]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason:
          'emitted mapped phase argument does not compile:\n'
          '${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  });
}
