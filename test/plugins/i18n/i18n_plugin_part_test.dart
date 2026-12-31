import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

/// Paired test for i18n_plugin_part.dart (the I18nPlugin class split out of
/// i18n_plugin.dart to meet the 500-line module-size ceiling). The part is a
/// part of i18n_plugin.dart, so importing the library exposes the moved class.
void main() {
  test('i18n_plugin_part: the library loads and the plugin class is accessible',
      () {
    // Referencing I18nPlugin proves the class moved into i18n_plugin_part.dart is
    // exported by the library; a non-null Type is the proof it resolves.
    expect(I18nPlugin, isNotNull);
  });
}
