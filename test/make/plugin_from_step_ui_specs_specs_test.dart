import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart'
    show CliUsageException;
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

/// Pairing test for the UI-specs specs part (AGENTS.md rule 11): the spec
/// constructors the UI builders expose — routes/tabs, the dynamic-UI screen,
/// the TUI screen, and the presentation-test spec.
void main() {
  test('a route step parses its path, tabs and guards', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'route',
        target: 'HomePage',
        spec: const {
          'path': '/home',
          'tabs': [
            {'className': 'SettingsTab', 'path': '/settings'},
          ],
          'guards': ['AuthGuard'],
          'guardImports': {'AuthGuard': 'package:shopper/auth.dart'},
        },
      ),
    ) as RoutePlugin;

    expect(plugin.route!.className, 'HomePageView');
    expect(plugin.route!.path, '/home');
    expect(plugin.route!.tabs.single.path, '/settings');
    expect(plugin.route!.guards, ['AuthGuard']);
    expect(plugin.route!.guardImports, {
      'AuthGuard': 'package:shopper/auth.dart',
    });
  });

  test('a dynamic-UI step parses its screen spec', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'dynamic_ui',
        target: 'Home',
        spec: const {
          'screenId': 'home',
          'title': 'Home',
          'root': {'nodeType': 'zfa_column_node', 'key': 'root'},
        },
      ),
    ) as DynamicUiPlugin;

    expect(plugin.spec!.screenId, 'home');
    expect(plugin.spec!.title, 'Home');
  });

  test('a tui step parses its widgets and output directory', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'tui',
        target: 'OperatorConsole',
        spec: const {
          'widgets': ['table', 'text'],
          'outputDir': 'lib/src/screens',
        },
      ),
    ) as TuiPlugin;

    expect(plugin.screen.name, 'OperatorConsole');
    expect(plugin.screen.widgets, ['table', 'text']);
    expect(plugin.screenPath, 'lib/src/screens/operator_console_screen.dart');
  });

  test('a tui step defaults its output directory to lib/src/tui', () {
    final plugin = pluginFromStep(
      MakeStep(plugin: 'tui', target: 'OperatorConsole'),
    ) as TuiPlugin;

    expect(plugin.screen.widgets, isEmpty);
    expect(plugin.screenPath, 'lib/src/tui/operator_console_screen.dart');
  });

  test('a tui step refuses an unsafe output directory', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'tui',
          target: 'Foo',
          spec: const {'outputDir': '../outside'},
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a tui step refuses a non-string output directory', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'tui',
          target: 'Foo',
          spec: const {
            'outputDir': {'dir': 'lib/src/screens'},
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a presentation-test step is refused while it is unwired', () {
    expect(
      () =>
          pluginFromStep(MakeStep(plugin: 'presentation_test', target: 'Home')),
      throwsA(anything),
    );
  });

  test('a presentation-test step accepts a whole-number frame budget', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'test',
        target: 'AgentWorkspace',
        spec: const {
          'screenPath':
              'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
          'registryPath':
              'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
          'visual': true,
          'largeTextScale': 2.5,
          'frameBudget': 4,
        },
      ),
    );
    expect(plugin, isNotNull);
  });

  test('a presentation-test goldenDirectory inside the package is accepted',
      () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'test',
        target: 'AgentWorkspace',
        spec: const {
          'screenPath':
              'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
          'registryPath':
              'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
          'visual': true,
          'goldenDirectory': 'test/visual_baselines',
        },
      ),
    );
    expect(plugin, isNotNull);
  });
}