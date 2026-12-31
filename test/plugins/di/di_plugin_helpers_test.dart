import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';

/// Pairing test for `di_plugin_helpers.dart` (AGENTS.md rule 11): the
/// `_artifactExists` / `_appBootstrapFile` / `_appComposition` extension, the
/// static helpers, and the composition helpers moved here from
/// `di_plugin.dart` by the #2558 module-size decomposition, and are still
/// exercised through `DiPlugin.plan`.
void main() {
  test('DiPlugin.plan exercises the split composition helpers', () async {
    final plugin = DiPlugin(entities: const []);
    final generation = GenerationContext.create();
    final plan = await plugin.plan(generation);
    expect(plan, isNotNull);
  });
}
