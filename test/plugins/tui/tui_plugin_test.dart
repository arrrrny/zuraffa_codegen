import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

/// Mirror test for `tui_plugin.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('TuiPlugin', () {
    test('emits a zuraffa_tui screen with no nochterm/flutter import', () {
      final source = TuiPlugin(
        screen: const TuiScreen(name: 'Dashboard', widgets: ['label']),
      ).emit();
      expect(source, contains('class DashboardScreen'));
      expect(
        source,
        contains("import 'package:zuraffa_tui/zuraffa_tui.dart';"),
      );
      expect(source, isNot(contains('nocterm')));
      expect(source, isNot(contains('package:flutter')));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('provides the ui capability', () {
      final plugin = TuiPlugin(screen: const TuiScreen(name: 'S'));
      expect(plugin.id, 'tui');
      expect(plugin.provides, contains(Capability.ui));
    });
  });
}
