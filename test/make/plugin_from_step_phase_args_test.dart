import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Pairing test for the phase-argument/call part (AGENTS.md rule 11): the
/// `_phaseArguments` / `_phaseCall` parsers moved here from
/// `plugin_from_step_agents.dart` by the #2558 module-size decomposition, and
/// are still exercised through the public spec-parsing API.
void main() {
  test('a bare phase argument stays an expression with no parameter', () {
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
              'arguments': ['stepInput.taskId'],
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    final argument = plugin.usecases.single.phases.single.arguments!.single;
    expect(argument.expression, 'stepInput.taskId');
    expect(argument.parameter, isNull);
  });

  test('a mapped phase argument binds the expression to a parameter', () {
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

  test('a phase call maps to its durable call convention', () {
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
              'call': 'namedContext',
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    expect(
      plugin.usecases.single.phases.single.call,
      DurablePhaseCall.namedContext,
    );
  });

  test('an unknown phase argument mapping key is a usage error', () {
    expect(
      () => pluginFromStep(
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
                'arguments': [
                  {'from': 'intent.id', 'to': 'id', 'bogus': 1},
                ],
              },
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a phase argument mapping without a target is a usage error', () {
    expect(
      () => pluginFromStep(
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
                'arguments': [
                  {'from': 'intent.id'},
                ],
              },
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an unknown phase call is a usage error', () {
    expect(
      () => pluginFromStep(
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
                'call': 'telepathy',
              },
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });
}
