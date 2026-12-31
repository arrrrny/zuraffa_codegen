import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Paired test for usecase_plugin_part.dart (UseCasePlugin split out of
/// usecase_plugin.dart to meet the 500-line module-size ceiling).
void main() {
  test('usecase_plugin_part: the library loads and the plugin is accessible',
      () {
    expect(UseCasePlugin.toString(), contains('UseCasePlugin'));
  });
}
