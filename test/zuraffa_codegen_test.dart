import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

/// The public barrel is the contract generators (and the merge gate) import;
/// this test pins the types it must expose so a refactor cannot silently
/// delete one.
void main() {
  test('the CLI kernel is exported', () async {
    expect(ExitProtocol.success, 0);
    expect(ZfaExecutable.isDartScript('a.dart'), isTrue);
    expect(isVmExecutableName('dart'), isTrue);
    expect(BinaryStaleness.shortCommit('abcdefghijklm'), 'abcdefghijkl');
    // The declarative command model is part of the contract: a consumer can
    // name a CliCommand and run it with a CliRunContext from the barrel.
    final command = CliCommand(
      name: 'exported',
      usage: 'prove the CLI kernel is exported',
      execute: (_, _) async => ExitProtocol.success,
    );
    expect(
      await command.run(
        const [],
        CliRunContext(stdout: StringBuffer(), stderr: StringBuffer()),
      ),
      ExitProtocol.success,
    );
  });

  test('the process seam is exported', () {
    // The exported initCommand / verifyCommand / runCheckSandbox accept a
    // ZfaProcessManager, so a consumer must be able to name it from the barrel.
    expect(kLocalZfaProcessManager, isA<ZfaProcessManager>());
    expect(
      const LocalZfaProcessManager().canRun(Platform.resolvedExecutable),
      isTrue,
    );
    expect(const ZfaProcessResult(exitCode: 3).exitCode, 3);
  });

  test('the transaction kernel is exported', () {
    expect(FileOperationType.values, hasLength(4));
    expect(ConflictDetector.hashContent('x'), isA<int>());
    expect(GenerationTransaction(dryRun: true).operations, isEmpty);
    expect(ConflictPolicy.values, hasLength(2));
    expect(
      TransactionResult(
        success: true,
        dryRun: false,
        operations: const [],
      ).errors,
      isEmpty,
    );
  });

  test('the plugin kernel is exported', () {
    expect(Capability.di.name, 'di');
    expect(PluginLifecycleStage.values, hasLength(4));
    expect(PluginRegistry().plugins, isEmpty);
    expect(ValidationResult.success().isValid, isTrue);
    expect(const GenerationPlan().operations, isEmpty);
  });

  test('the generation context is exported', () {
    final context = GenerationContext.create();
    expect(context.outputDir, 'lib/src');
    expect(context.store, isA<ContextStore>());
    expect(context.fileSystem, isA<FileSystem>());
    expect(context.progress, isA<NullProgressReporter>());
  });

  test('the formatter seam is exported', () {
    expect(const DartFormatterSeam().formatDart('void main() {}'), isNotEmpty);
  });

  test('the durable emitter and factory surface is exported', () {
    // The emitters and factories a host composes the durable runtime from.
    expect(UseCaseAstEmitter(), isA<UseCaseAstEmitter>());
    expect(const BootstrapAstEmitter(), isA<BootstrapAstEmitter>());
    expect(const DurableStorageFactory(), isA<DurableStorageFactory>());
    expect(const DiBootstrapFactory(), isA<DiBootstrapFactory>());
    expect(BootstrapStorageBackend.values, isNotEmpty);
    expect(
      const DurablePhaseSpec(
        name: 'reserve',
        inputType: 'Map<String, Object?>',
        outputType: 'Map<String, Object?>',
        executeExpression: '(input, runtime) async => Result.ok(input)',
      ),
      isA<DurablePhaseSpec>(),
    );
    expect(
      const DurableUseCaseBindingSpec(
        useCaseName: 'FulfillOrder',
        fieldName: 'fulfillOrder',
        importUri: 'package:app/fulfill_order.dart',
      ),
      isA<DurableUseCaseBindingSpec>(),
    );
  });

  test('the proof surface is exported', () {
    expect(const BoundaryHygieneAuditor(), isA<BoundaryHygieneAuditor>());
    expect(
      ProofChainRunner(root: '.', expectedMajor: '8'),
      isA<ProofChainRunner>(),
    );
    expect(ReceiptVerifier(root: '.'), isA<ReceiptVerifier>());
    expect(ProofSeverity.values, isNotEmpty);
    expect(ProofDiagnostic, isA<Type>());
    expect(ProofReport, isA<Type>());
  });

  test(
    'the bare UseCaseSpec name is the plugin kernel\'s, not the emitter\'s',
    () {
      // Both `usecase_plugin.dart` and `usecase_ast_emitter.dart` declare a
      // `UseCaseSpec`. The barrel exposes the plugin kernel's (`kind` /
      // `intentType`); the emitter's is hidden from this barrel and stays
      // reachable by its import path. If the `hide` were dropped, this library
      // would fail to compile on the ambiguous name. `UseCaseKind` must be
      // nameable too, or the spec's own required `kind:` parameter is not.
      const spec = UseCaseSpec(
        name: 'n',
        outputType: 'o',
        intentType: 'i',
        kind: UseCaseKind.use,
        dependencies: <String>[],
      );
      expect(spec.kind, UseCaseKind.use);
      expect(spec.intentType, 'i');
    },
  );
}
