import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Pairing test for the agent and durable-use-case parsing (AGENTS.md rule
/// 11): the phase call convention, its arguments, and the tool pack.
void main() {
  test('a phase carries its call convention and arguments', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'ClaimTask',
        spec: const {
          'identityFields': ['taskId'],
          'dependencies': ['PoolTaskRepository'],
          'phases': [
            {
              'name': 'claim',
              'inputType': 'ClaimTaskIntent',
              'outputType': 'PoolTask',
              'serviceField': 'repository',
              'executeMethod': 'getById',
              'call': 'context',
              'arguments': ['stepInput.taskId'],
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    final phase = plugin.usecases.single.phases.single;
    expect(phase.call, DurablePhaseCall.context);
    expect(phase.arguments, ['stepInput.taskId']);
  });

  test('an absent phase call stays unset for the emitter', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'RunTask',
        spec: const {
          'identityFields': ['id'],
          'phases': [
            {
              'name': 'run',
              'inputType': 'RunTaskIntent',
              'outputType': 'Task',
              'serviceField': 'service',
              'executeMethod': 'run',
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    expect(plugin.usecases.single.phases.single.call, isNull);
  });

  test('an agent-tools pack step builds its tools', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'agent_tools',
        target: 'BrowserToolPack',
        spec: const {
          'agent': 'zuraffa_browser',
          'description': 'Browser tools.',
          'tools': [
            {
              'name': 'browser_open',
              'description': 'Open a tab.',
              'arguments': {'url': 'String'},
              'outputType': 'String',
            },
          ],
        },
      ),
    ) as AgentToolsPlugin;

    final pack = plugin.packs.single;
    expect(pack.name, 'BrowserToolPack');
    expect(pack.agent, 'zuraffa_browser');
    expect(pack.tools.single.name, 'browser_open');
    expect(pack.tools.single.intentName, 'BrowserOpenIntent');
    expect(pack.tools.single.arguments.single.name, 'url');
  });
}
