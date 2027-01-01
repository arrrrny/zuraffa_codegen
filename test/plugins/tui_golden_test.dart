import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the tui plugin (issue #2099).
///
/// The tui plugin emits a terminal screen library through its real `emit`
/// path. Two cases: a Dashboard screen (happy) and a Settings screen (edge —
/// the screen-name substitution).
void main() {
  test('happy path — the Dashboard screen', () {
    recordGoldenSource(
      plugin: 'tui',
      caseName: 'happy',
      emit: () => TuiPlugin(screen: const TuiScreen(name: 'Dashboard')).emit(),
    );
  });

  test('edge — the Settings screen', () {
    recordGoldenSource(
      plugin: 'tui',
      caseName: 'edge',
      emit: () => TuiPlugin(screen: const TuiScreen(name: 'Settings')).emit(),
    );
  });
}
