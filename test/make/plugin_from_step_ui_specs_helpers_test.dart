import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart'
    show CliUsageException;
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';

/// Pairing test for the UI-specs helpers part (AGENTS.md rule 11): the
/// validators and small constructors the UI spec builders share — intent
/// result types, the positive-number/int guards, and the safe-relative-path
/// and guard-map checks.
void main() {
  // --- issue #2172: _typeValue/_typeName allow a trailing nullable marker.
  test('a VPC state intent result type may be top-level nullable', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'state',
        target: 'Product',
        spec: const {
          'intents': [
            {'name': 'load', 'resultType': 'Product?'},
          ],
        },
      ),
    ) as StatePlugin;
    expect(plugin.intents.single.resultType, 'Product?');
  });

  test('a presentation-test frame budget must be a positive integer', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'test',
          target: 'AgentWorkspace',
          spec: const {
            'screenPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            'registryPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            'visual': true,
            'frameBudget': 0.5,
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
      reason: 'frameBudget 0.5 must not truncate to 0 frames',
    );
  });

  test('a presentation-test goldenDirectory that escapes is a usage error',
      () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'test',
          target: 'AgentWorkspace',
          spec: const {
            'screenPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            'registryPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            'visual': true,
            'goldenDirectory': '../../outside',
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a route guard without a guardImports entry is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'route',
          target: 'HomePage',
          spec: const {
            'path': '/home',
            'guards': ['AuthGuard'],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
      reason: 'a guard must declare its package import',
    );
  });
}