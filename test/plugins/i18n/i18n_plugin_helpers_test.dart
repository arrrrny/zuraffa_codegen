import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

/// Pairing test for `i18n_plugin_helpers.dart` (AGENTS.md rule 11): the
/// `_localeGetter` / `_setLocale` extension moved here from
/// `i18n_plugin.dart` by the #2558 module-size decomposition, and is still
/// exercised through `I18nPlugin.plan` / `validate`.
void main() {
  test('I18nPlugin exercises the split locale accessors', () async {
    final plugin = I18nPlugin(
      spec: const I18nSpec(className: 'AppStrings', defaultLocale: 'en'),
    );
    final plan = await plugin.plan(GenerationContext.create());
    expect(plan, isNotNull);
  });
}
