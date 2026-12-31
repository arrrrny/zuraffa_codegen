import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';

/// Mirror test for `module_plugin.dart` (TDD pairing, ZCG-010 / issue #44).

/// Writes [relative] under [dir], creating parents, the way the repository's
/// own fixture helpers do.
void _write(Directory dir, String relative, String content) {
  final file = File(p.join(dir.path, relative));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

/// Builds a throwaway app package [name] whose `lib/` holds [libFiles], with a
/// valid `.dart_tool/package_config.json` so the `TypeLibraryResolver` can see
/// it — the same shape `repository_plugin_test.dart` uses.
Directory _fixtureApp(String name, Map<String, String> libFiles) {
  final dir = Directory.systemTemp.createTempSync('zfa_mod_fix_');
  _write(dir, 'pubspec.yaml', 'name: $name\n');
  _write(
    dir,
    '.dart_tool/package_config.json',
    jsonEncode({
      'configVersion': 2,
      'packages': [
        {'name': name, 'rootUri': '../', 'packageUri': 'lib/'},
      ],
    }),
  );
  libFiles.forEach((relative, content) => _write(dir, relative, content));
  return dir;
}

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

  group('descriptor imports (issue #2165)', () {
    late Directory app;

    setUp(() {
      app = _fixtureApp('mod_app', {
        'lib/product.dart': 'class Product {}\n',
        'lib/counter.dart': 'class Counter {}\n',
      });
    });

    tearDown(() {
      if (app.existsSync()) app.deleteSync(recursive: true);
    });

    test(
      'emits an import for a descriptor receiver resolved from the root',
      () async {
        // The old emitter wrote `registry.register(Product.descriptor);` with
        // no import for `Product`, so the facade did not compile
        // (`undefined_identifier`). The receiver must be resolved against the
        // session root and imported before the register line is emitted.
        final plan = await ModulePlugin(
          module: const ModuleSpec(
            name: 'Catalog',
            descriptors: ['Product.descriptor'],
            lifecycle: true,
          ),
        ).plan(GenerationContext.create(root: app.path));
        final content = plan.operations.single.content!;

        expect(content, contains('registry.register(Product.descriptor);'));
        expect(content, contains("import 'package:mod_app/product.dart';"));
        expect(parseString(content: content).errors, isEmpty);
      },
    );

    test('emits an import for every descriptor receiver', () async {
      final plan = await ModulePlugin(
        module: const ModuleSpec(
          name: 'Catalog',
          descriptors: ['Product.descriptor', 'Counter.descriptor'],
          lifecycle: true,
        ),
      ).plan(GenerationContext.create(root: app.path));
      final content = plan.operations.single.content!;

      expect(content, contains("import 'package:mod_app/product.dart';"));
      expect(content, contains("import 'package:mod_app/counter.dart';"));
      expect(content, contains('registry.register(Product.descriptor);'));
      expect(content, contains('registry.register(Counter.descriptor);'));
    });

    test('emit carries explicit ModuleSpec.imports for the receivers', () {
      // Synchronous `emit` has no root to resolve against, so a caller passes
      // the receiver imports explicitly via ModuleSpec.imports.
      final source = ModulePlugin(
        module: const ModuleSpec(
          name: 'Catalog',
          descriptors: ['Product.descriptor'],
          imports: ['package:mod_app/product.dart'],
          lifecycle: true,
        ),
      ).emit();
      expect(source, contains("import 'package:mod_app/product.dart';"));
      expect(source, contains('registry.register(Product.descriptor);'));
    });
  });
}
