import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the module plugin (issue #2099).
///
/// The module plugin emits a module library through its real `emit` path.
/// Two cases: a module with features (happy) and a module with a custom id
/// (edge — the derived-id vs explicit-id branch).
void main() {
  test('happy path — a Catalog module with features', () {
    recordGoldenSource(
      plugin: 'module',
      caseName: 'happy',
      emit: () => ModulePlugin(
        module: const ModuleSpec(name: 'Catalog', features: ['product']),
      ).emit(),
    );
  });

  test('edge — a module with an explicit id', () {
    recordGoldenSource(
      plugin: 'module',
      caseName: 'edge',
      emit: () => ModulePlugin(
        module: const ModuleSpec(name: 'CatalogBook', id: 'catalog.v2'),
      ).emit(),
    );
  });
}
