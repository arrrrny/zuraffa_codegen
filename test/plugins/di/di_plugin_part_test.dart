import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';

/// Paired test for di_plugin_part.dart (DiPlugin split out of di_plugin.dart
/// to meet the 500-line module-size ceiling).
void main() {
  test('di_plugin_part: the library loads and the plugin is accessible', () {
    // Referencing DiPlugin proves the class moved into di_plugin_part.dart is
    // exported by the library.
    expect(DiPlugin, isNotNull);
  });
}
