import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart' show CliUsageException;
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Pairing test for the durable-phase helpers (AGENTS.md rule 11): the phase
/// mapping, its argument bindings, and the ephemeral-chain rejections that
/// live in `plugin_from_step_agents_durable.dart`.
void main() {
  test('a phase maps its compensate method and a bound argument', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'ClaimTask',
        spec: const {
          'identityFields': ['taskId'],
          'phases': [
            {
              'name': 'claim',
              'inputType': 'ClaimTaskIntent',
              'outputType': 'PoolTask',
              'serviceField': 'repository',
              'executeMethod': 'getById',
              'compensateMethod': 'release',
              'arguments': [
                'stepInput.taskId',
                {'from': 'stepInput.key', 'to': 'taskKey'},
              ],
            },
          ],
        },
      ),
    ) as UseCasePlugin;

    final phase = plugin.usecases.single.phases.single;
    expect(phase.compensateMethod, 'release');
    expect(phase.arguments, hasLength(2));
    expect(phase.arguments!.first.expression, 'stepInput.taskId');
    expect(phase.arguments!.last.expression, 'stepInput.key');
    expect(phase.arguments!.last.parameter, 'taskKey');
  });

  test('a phaseRuntime call on an ephemeral phase is rejected', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'durable': false,
            'phases': [
              {
                'name': 'claim',
                'inputType': 'UpdateClaimTask',
                'outputType': 'ClaimTask',
                'serviceField': 'repository',
                'executeMethod': 'getById',
                'call': 'phaseRuntime',
              },
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a phase missing a required field is rejected by name', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'identityFields': ['taskId'],
            'phases': [
              {'name': 'claim', 'inputType': 'ClaimTaskIntent'},
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an ephemeral phase chain whose links do not match is rejected', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'durable': false,
            'phases': [
              {
                'name': 'one',
                'inputType': 'UpdateClaimTask',
                'outputType': 'First',
                'serviceField': 'repository',
                'executeMethod': 'getById',
              },
              {
                'name': 'two',
                'inputType': 'WrongInput',
                'outputType': 'ClaimTask',
                'serviceField': 'repository',
                'executeMethod': 'getById',
              },
            ],
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });
}
