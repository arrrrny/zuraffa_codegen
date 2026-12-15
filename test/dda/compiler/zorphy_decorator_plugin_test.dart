import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';
import 'package:zuraffa_codegen/src/dda/compiler/zorphy_decorator_plugin.dart';

GenerationContext _context(InMemoryFileSystem fs) => GenerationContext(
  fileSystem: fs,
  store: ContextStore(),
  options: const GenerationOptions(outputDir: 'lib/src'),
);

void main() {
  group('ZorphyDecoratorPlugin', () {
    test('declares a stable id and provides the di capability', () {
      final plugin = ZorphyDecoratorPlugin();

      expect(plugin.id, 'dda.zorphy.decorator');
      expect(plugin.provides, contains(Capability.di));
    });

    test('plan returns the pipeline operations and never writes', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final plugin = ZorphyDecoratorPlugin();

      final plan = await plugin.plan(_context(fs));

      expect(plan.operations, hasLength(1));
      expect(plan.operations.single.path, 'lib/src/zfa_di.zfa.dart');
      expect(
        plan.diagnostics,
        <String>['DDA scanned 1 declaration(s); emitted 1 file(s)'],
        reason:
            'the diagnostic is the run summary an operator reads: the counts '
            'and the `declaration(s)` label are the contract, and asserting '
            'only the operations accepted an emitter that dropped them '
            '(issue #194)',
      );
      expect(
        fs.files.containsKey('lib/src/zfa_di.zfa.dart'),
        isFalse,
        reason: 'a plugin plan must not write to disk',
      );
    });

    test('plan reports an annotation no plugin dispatches', () async {
      final fs = InMemoryFileSystem()
        ..seed('lib/src/user.dart', '@Unknown()\nclass User {}\n');
      // The shipped scanner's default set is exactly the union of the four
      // discovered plugins' annotations, so with `const AstScanner()` the
      // pipeline can never report an undispatched annotation: the seam is the
      // only way to reach the branch.
      final plugin = ZorphyDecoratorPlugin(
        pipeline: BuildPipeline(
          scanner: const AstScanner(annotations: <String>{'Unknown'}),
        ),
      );

      final plan = await plugin.plan(_context(fs));

      expect(
        plan.diagnostics,
        <String>[
          'DDA scanned 1 declaration(s); emitted 0 file(s)',
          'undispatched DDA annotation: Unknown',
        ],
        reason:
            'an annotation no plugin claims is a visible diagnostic, not a '
            'silent drop: the run summary must be followed by one line per '
            'undispatched annotation',
      );
    });

    test('verify passes on a committed tree', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final plugin = ZorphyDecoratorPlugin();
      await BuildPipeline().run(_context(fs));

      final result = await plugin.verify(_context(fs));

      expect(result.isValid, isTrue);
    });

    test('verify fails when a generated file is missing', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final plugin = ZorphyDecoratorPlugin();

      final result = await plugin.verify(_context(fs));

      expect(result.isValid, isFalse);
    });
  });
}
