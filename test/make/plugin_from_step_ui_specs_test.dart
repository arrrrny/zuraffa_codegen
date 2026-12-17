import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Pairing test for the UI specs and routes (AGENTS.md rule 11): the route
/// tree, its tabs and guards, and the dynamic-UI / presentation-test specs.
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

  test('a presentation-test step is refused while it is unwired', () {
    expect(
      () =>
          pluginFromStep(MakeStep(plugin: 'presentation_test', target: 'Home')),
      throwsA(anything),
    );
  });
}
