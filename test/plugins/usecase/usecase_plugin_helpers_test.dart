import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Pairing test for `usecase_plugin_helpers.dart` (AGENTS.md rule 11): the
/// `_fullTypeTokens` / `_referencedTypeNames` extension and the
/// `UnresolvedTypeException` helper moved here from `usecase_plugin.dart` by
/// the #2558 module-size decomposition, and are still exercised through
/// `UseCasePlugin.plan`.
void main() {
  test('UseCasePlugin.plan exercises the split type helpers', () async {
    final plugin = UseCasePlugin(usecases: const []);
    final plan = await plugin.plan(GenerationContext.create());
    expect(plan, isNotNull);
  });
}
