import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/composite_scaffolder.dart';

/// Mirror test for `composite_scaffolder.dart` (TDD pairing, ZCG-010).
void main() {
  group('CompositeScaffolder', () {
    test('emits a deterministic composite surface of child contracts', () {
      final source = CompositeScaffolder(
        name: 'LoginSurface',
        children: const ['zfa.button', 'zfa.input'],
      ).emit();
      expect(source, contains('class LoginSurface'));
      expect(source, contains("'zfa.button'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('provides the ui capability', () {
      final scaffolder = CompositeScaffolder(name: 'S', children: const []);
      expect(scaffolder.id, 'skin.composite');
      expect(scaffolder.provides, contains(Capability.ui));
    });

    test(
      'plans the surface as one create operation under lib/src/skin',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final scaffolder = CompositeScaffolder(
          name: 'LoginSurface',
          children: const ['zfa.button'],
        );
        final plan = await scaffolder.plan(generation);

        expect(plan.operations, hasLength(1));
        expect(plan.operations.single.path, 'lib/src/skin/login_surface.dart');
        expect(plan.operations.single.content, scaffolder.emit());
      },
    );

    test('snake-cases every internal capital of the surface name', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );

      Future<String> plannedPath(String name) async {
        final plan = await CompositeScaffolder(
          name: name,
          children: const [],
        ).plan(generation);
        return plan.operations.single.path;
      }

      // The first letter is lower-cased without a leading separator, and each
      // later upper-case letter is a new word boundary — including the edges of
      // the upper-case range itself (`A` = 0x41, `Z` = 0x5A).
      expect(
        await plannedPath('ProductDetailSurface'),
        'lib/src/skin/product_detail_surface.dart',
      );
      expect(
        await plannedPath('ProductARefSurface'),
        'lib/src/skin/product_a_ref_surface.dart',
      );
      expect(
        await plannedPath('ProductZebraSurface'),
        'lib/src/skin/product_zebra_surface.dart',
      );
      expect(await plannedPath('AbSurface'), 'lib/src/skin/ab_surface.dart');
      expect(await plannedPath('A'), 'lib/src/skin/a.dart');
    });
  });
}
