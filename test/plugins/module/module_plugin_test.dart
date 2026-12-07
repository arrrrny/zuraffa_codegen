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
  });
}
