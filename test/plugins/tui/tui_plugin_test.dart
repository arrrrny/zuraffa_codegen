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

    test('emits the spec widgets as a const list', () {
      final source = TuiPlugin(
        screen: const TuiScreen(
          name: 'OperatorConsole',
          widgets: ['table', 'text'],
        ),
      ).emit();
      expect(
        source,
        contains("List<String> widgets() => const ['table', 'text'];"),
      );
      expect(parseString(content: source).errors, isEmpty);
    });

    test('emits an empty const list when the spec names no widgets', () {
      final source = TuiPlugin(screen: const TuiScreen(name: 'Dashboard'))
          .emit();
      expect(source, contains('List<String> widgets() => const [];'));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('emits a mountable zuraffa_tui Screen', () {
      final source = TuiPlugin(screen: const TuiScreen(name: 'Dashboard'))
          .emit();
      // `Screen` is the documented screen base zuraffa_tui exports, so the
      // emitted class is a nocterm.Component a TuiApp can mount.
      expect(source, contains('extends Screen'));
      expect(source, contains('const DashboardScreen({super.key});'));
      expect(source, contains('Column build(Object? context)'));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('the screen path defaults to lib/src/tui', () {
      expect(
        TuiPlugin(screen: const TuiScreen(name: 'Dashboard')).screenPath,
        'lib/src/tui/dashboard_screen.dart',
      );
    });

    test('the screen path follows the spec output directory', () {
      expect(
        TuiPlugin(
          screen: const TuiScreen(
            name: 'OperatorConsole',
            outputDir: 'lib/src/screens',
          ),
        ).screenPath,
        'lib/src/screens/operator_console_screen.dart',
      );
    });

    test('provides the ui capability', () {
      final plugin = TuiPlugin(screen: const TuiScreen(name: 'S'));
      expect(plugin.id, 'tui');
      expect(plugin.provides, contains(Capability.ui));
    });
  });
}
