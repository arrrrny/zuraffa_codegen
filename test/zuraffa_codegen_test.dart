import 'package:test/test.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

/// The public barrel is the contract generators (and the merge gate) import;
/// this test pins the types it must expose so a refactor cannot silently
/// delete one.
void main() {
  test('the CLI kernel is exported', () {
    expect(ExitProtocol.success, 0);
    expect(ZfaExecutable.isDartScript('a.dart'), isTrue);
    expect(isVmExecutableName('dart'), isTrue);
    expect(BinaryStaleness.shortCommit('abcdefghijklm'), 'abcdefghijkl');
    expect(CliInvocation.parse(const []).command, 'help');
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
}
