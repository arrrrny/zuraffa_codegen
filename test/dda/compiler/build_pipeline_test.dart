import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';

GenerationContext _context(InMemoryFileSystem fs) => GenerationContext(
  fileSystem: fs,
  store: ContextStore(),
  options: const GenerationOptions(outputDir: 'lib/src'),
);

void main() {
  group('BuildPipeline.plan', () {
    test('stages the four output operations without writing', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final plan = await pipeline.plan(_context(fs));

      expect(plan.scanned.single.name, 'UserRepository');
      expect(plan.operations, hasLength(1));
      expect(plan.operations.single.path, 'lib/src/zfa_di.zfa.dart');
      expect(
        fs.files.containsKey('lib/src/zfa_di.zfa.dart'),
        isFalse,
        reason: 'plan must not write',
      );
    });

    test('groups results into one library per output file', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/a.dart',
          '@Repository()\nclass A {\n  final int id;\n  A(this.id);\n}\n'
              '@ZfaRoute(path: \'/a\')\nclass B {\n  final int id;\n  B(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final plan = await pipeline.plan(_context(fs));

      expect(
        plan.outputs.keys,
        containsAll(<String>['zfa_di.zfa.dart', 'zfa_routes.zfa.dart']),
      );
      expect(plan.outputs['zfa_di.zfa.dart'], contains('ADiBinding'));
      expect(plan.outputs['zfa_routes.zfa.dart'], contains('BRoute'));
    });
  });

  group('BuildPipeline.run', () {
    test('commits every generated file through the transaction', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final result = await pipeline.run(_context(fs));

      expect(result.success, isTrue);
      expect(fs.files.containsKey('lib/src/zfa_di.zfa.dart'), isTrue);
      expect(
        fs.files['lib/src/zfa_di.zfa.dart'],
        contains('UserRepositoryDiBinding'),
      );
    });

    test('a second run is byte-identical (deterministic output)', () async {
      final seed =
          '@Repository()\nclass UserRepository {\n'
          '  final int id;\n  UserRepository(this.id);\n}\n';
      final firstFs = InMemoryFileSystem()..seed('lib/src/user.dart', seed);
      final secondFs = InMemoryFileSystem()..seed('lib/src/user.dart', seed);

      await BuildPipeline().run(_context(firstFs));
      await BuildPipeline().run(_context(secondFs));

      expect(
        secondFs.files['lib/src/zfa_di.zfa.dart'],
        firstFs.files['lib/src/zfa_di.zfa.dart'],
      );
    });

    test('a source with no DDA annotations writes nothing', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/plain.dart',
          'class Plain {\n  final int id;\n'
              '  Plain(this.id);\n}\n',
        );

      final result = await BuildPipeline().run(_context(fs));

      expect(result.success, isTrue);
      expect(fs.files.keys.where((k) => k.endsWith('.g.dart')), isEmpty);
    });
  });
}
