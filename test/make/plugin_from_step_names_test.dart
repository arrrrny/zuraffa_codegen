import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

/// Pairing test for the name/path-helper part (AGENTS.md rule 11): the
/// identifier/type/path regexes and `_kebab`/`_tuiOutputDir`/`_tuiScreen`
/// moved here from `plugin_from_step_ui_specs.dart` by the #2558 module-size
/// decomposition, and are still exercised through the public spec-parsing API.
void main() {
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

  test('an intent that is not a Dart identifier is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'identityFields': ['taskId'],
            'intents': [
              {'name': 'not valid!', 'usecase': 'ClaimTaskUseCase'},
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an intent type that is not a Dart type is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'identityFields': ['taskId'],
            'intents': [
              {'name': 'ClaimIntent', 'usecase': 'Not A Type'},
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });
}
