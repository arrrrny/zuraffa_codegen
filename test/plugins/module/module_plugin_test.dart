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
      // Exact, not `isNotEmpty`: the name is the catalog label, and the
      // `micro-frontend` compound is what a reader parses it as — a `-` -> `+`
      // edit still reads as a plausible label.
      expect(plugin.name, 'Module plugin (micro-frontend feature facade)');
    });
  });
}
