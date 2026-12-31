import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart' show CliUsageException;
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

/// Pairing test for the UI path/identifier helpers (AGENTS.md rule 11): the
/// safe-relative-path, string-map, identifier and path-segment validation
/// that `plugin_from_step_ui_specs_paths.dart` centralizes.
void main() {
  test('a dynamic-ui directory that escapes the package is rejected', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'dynamic_ui',
          target: 'Home',
          spec: const {
            'root': {'nodeType': 'zfa_column_node', 'key': 'root'},
            'directory': '../escape',
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a tui output directory with a parent segment is rejected', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'tui',
          target: 'OperatorConsole',
          spec: const {
            'widgets': ['table'],
            'outputDir': 'lib/src/tui/../escape',
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a route path parameter map rejects a malformed entry', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'route',
          target: 'Home',
          spec: const {
            'pathParameters': {'bad key!': 'String'},
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a route accepts typed path and query parameters', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'route',
        target: 'Home',
        spec: const {
          'pathParameters': {'id': 'String'},
          'queryParameters': {'q': 'int?'},
        },
      ),
    ) as RoutePlugin;

    expect(plugin.route!.pathParameters, {'id': 'String'});
    expect(plugin.route!.queryParameters, {'q': 'int?'});
  });

  test(
    'a controller feature segment that is not a safe path segment is rejected',
    () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'Product',
            spec: const {'feature': '../escape'},
          ),
          root: '/tmp/shop_app',
        ),
        throwsA(isA<CliUsageException>()),
      );
    },
  );

  test('a controller accepts a safe feature segment', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'controller',
        target: 'Product',
        spec: const {'feature': 'checkout'},
      ),
      root: '/tmp/shop_app',
    ) as ControllerPlugin;

    expect(plugin.feature!.feature, 'checkout');
  });
}
