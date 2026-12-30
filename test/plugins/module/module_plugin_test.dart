import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';

/// Mirror test for `module_plugin.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('ModulePlugin', () {
    test('emits a deterministic micro-frontend module facade', () {
      final source = ModulePlugin(
        module: const ModuleSpec(name: 'Catalog', features: ['product']),
      ).emit();
      expect(source, contains('class CatalogModule'));
      expect(source, contains("'product'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('declares a stable id', () {
      final plugin = ModulePlugin(module: const ModuleSpec(name: 'M'));
      expect(plugin.id, 'module');
      // The exact descriptor string, not `isNotEmpty`: the name is the only
      // user-visible thing this plugin declares, so a string mutation in it
      // must fail here (mutation gate shard 5).
      expect(plugin.name, 'Module plugin (micro-frontend feature facade)');
    });

    test('defaults the module id to the snake-case name', () {
      expect(const ModuleSpec(name: 'CatalogBook').resolvedId, 'catalog_book');
      expect(
        const ModuleSpec(name: 'CatalogBook', id: 'catalog.v2').resolvedId,
        'catalog.v2',
      );
    });

    test('emits the v8 ZfaModule lifecycle when requested', () {
      final source = ModulePlugin(
        module: const ModuleSpec(
          name: 'Catalog',
          features: ['product'],
          dependsOn: ['session'],
          descriptors: ['Product.descriptor'],
          lifecycle: true,
        ),
      ).emit();

      expect(source, contains('final class CatalogModule extends ZfaModule'));
      expect(source, contains('const CatalogModule();'));
      expect(source, contains("String get id => 'catalog';"));
      expect(
        source,
        contains("Set<String> get dependsOn => const {'session'};"),
      );
      expect(
        source,
        contains('void registerDescriptors(ZfaTypeRegistry registry)'),
      );
      expect(source, contains('registry.register(Product.descriptor);'));
      expect(source, contains('void configure(ZfaBootstrapBuilder builder)'));
      expect(
        source,
        contains('Future<Result<void, AppFailure>> start(ZfaContext context)'),
      );
      expect(source, contains('return const Ok<void, AppFailure>(null);'));
      expect(source, contains('Future<void> stop() async'));
      expect(source, contains("List<String> features() => ['product']"));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('omits the lifecycle when not requested', () {
      final source = ModulePlugin(module: const ModuleSpec(name: 'Catalog'))
          .emit();
      expect(source, isNot(contains('ZfaModule')));
      expect(source, isNot(contains('registerDescriptors')));
    });

    test(
      'escapes a dollar sign and a backslash in a feature id (issue #2149)',
      () {
        // literalString(raw: false) left `$` and `\` unescaped, so a feature id
        // carrying either interpolated or mis-escaped in the generated file.
        const tricky =
            'pr'
            r'$od\uct'; // pr$od\uct
        final source = ModulePlugin(
          module: const ModuleSpec(name: 'Catalog', features: [tricky]),
        ).emit();
        expect(source, contains(r"'pr\$od\\uct'"));
        expect(parseString(content: source).errors, isEmpty);
      },
    );
  });
}
