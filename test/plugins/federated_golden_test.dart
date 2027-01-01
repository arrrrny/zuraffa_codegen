import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the federated plugin (issue #2099).
///
/// The federated workspace emitter emits every workspace member per
/// `FederatedPluginSpec` through its real `plan` path. Two cases: a
/// three-platform share workspace (happy) and a single-platform cache
/// workspace (edge — the reduced platform set).
void main() {
  const flavor = FederatedPluginSpec(
    name: 'share',
    org: 'com.example',
    platforms: [
      FederatedPlatform.android,
      FederatedPlatform.ios,
      FederatedPlatform.web,
    ],
  );

  const singleFlavor = FederatedPluginSpec(
    name: 'cache',
    org: 'com.example',
    platforms: [FederatedPlatform.android],
  );

  test('happy path — a three-platform workspace emits every member', () async {
    await recordGoldenPlan(
      plugin: 'federated',
      caseName: 'happy',
      emit: () async => const FederatedWorkspaceEmitter(spec: flavor).plan(),
    );
  });

  test('edge — a single-platform workspace emits its members', () async {
    await recordGoldenPlan(
      plugin: 'federated',
      caseName: 'edge',
      emit: () async =>
          const FederatedWorkspaceEmitter(spec: singleFlavor).plan(),
    );
  });
}
