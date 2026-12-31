import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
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
    expect(phase.arguments!.single.expression, 'stepInput.taskId');
    expect(phase.arguments!.single.parameter, isNull);
  });

  test('a phase argument maps an expression onto a target parameter', () {
    // zuraffa_codegen#947: the declarative mapping form beside a bare
    // expression.
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'GetStoreProduct',
        spec: const {
          'intentType': 'GetStoreProductIntent',
          'outputType': 'StoreProduct',
          'durable': false,
          'dependencies': ['StoreProductRepository'],
          'phases': [
            {
              'name': 'get',
              'inputType': 'GetStoreProductIntent',
              'outputType': 'StoreProduct',
              'serviceField': '_storeProductRepository',
              'executeMethod': 'getById',
              'arguments': [
                {'from': 'intent.id', 'to': 'id'},
              ],
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    final argument = plugin.usecases.single.phases.single.arguments!.single;
    expect(argument.expression, 'intent.id');
    expect(argument.parameter, 'id');
  });

  test('a malformed argument mapping is a usage error', () {
    MakeStep step(Object? argument) => MakeStep(
      plugin: 'usecase',
      target: 'GetStoreProduct',
      spec: {
        'identityFields': ['id'],
        'phases': [
          {
            'name': 'get',
            'inputType': 'GetStoreProductIntent',
            'outputType': 'StoreProduct',
            'serviceField': 'repository',
            'executeMethod': 'getById',
            'arguments': [argument],
          },
        ],
      },
    );

    Matcher usageErrorWith(String fragment) => throwsA(
      isA<CliUsageException>().having(
        (e) => e.message,
        'message',
        contains(fragment),
      ),
    );

    expect(
      () => pluginFromStep(step({'from': 'intent.id', 'to': 'id', 'extra': 1})),
      usageErrorWith('unknown key "extra"'),
    );
    expect(
      () => pluginFromStep(
        step({'from': 'intent.id', 'to': 'id', 'extra': 1, 'more': 2}),
      ),
      usageErrorWith('unknown keys "extra", "more"'),
    );
    for (final argument in <Object?>[
      {'from': 'intent.id'},
      {'to': 'id'},
      {'from': '', 'to': 'id'},
      {'from': '  ', 'to': 'id'},
      {'from': 'intent.id', 'to': ''},
      {'from': 'intent.id', 'to': '  '},
      {'from': 1, 'to': 'id'},
      {'from': 'intent.id', 'to': 1},
      42,
    ]) {
      expect(
        () => pluginFromStep(step(argument)),
        throwsA(isA<CliUsageException>()),
        reason: 'accepted $argument',
      );
    }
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

  // --- issue #2172: a use-case version must be a positive integer, and a
  // non-integer version is a usage error, not an uncaught TypeError.
  test('a usecase step with a non-positive or non-integer version is a usage error', () {
    for (final version in <Object>[0, -1, '1', 1.5]) {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'ClaimTask',
            spec: <String, Object?>{'version': version},
          ),
        ),
        throwsA(isA<CliUsageException>()),
        reason: 'version $version must be refused',
      );
    }
  });

  test('a usecase step with a non-string kind is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {'kind': 5},
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an entity intent with a non-boolean replaySafe is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Task',
          spec: const {
            'fields': {'id': 'String'},
            'intents': [
              {'name': 'load', 'replaySafe': 'yes'},
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test(
    'an agent-tools tool with a non-string description is a usage error',
    () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'agent_tools',
            target: 'BrowserToolPack',
            spec: const {
              'tools': [
                {'name': 'browser_open', 'description': 5},
              ],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    },
  );
}
