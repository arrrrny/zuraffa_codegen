import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

/// Pairing test for the dependency and key helpers (AGENTS.md rule 11): the
/// target a synthesized provider step depends on.
void main() {
  test('uses the usecase outputType for a synthesized entity', () {
    expect(
      dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {'outputType': 'Product'},
        ),
      ),
      'Product',
    );
  });

  test('falls back to the step target when no outputType is declared', () {
    expect(
      dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      ),
      'UpdateProduct',
    );
  });

  test('forwards the step target for a non-entity provider', () {
    expect(
      dependencyTargetFor(
        providerId: 'repository',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      ),
      'UpdateProduct',
    );
  });
}
