import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the provider plugin (issue #2099).
///
/// The provider plugin emits one provider per driver through its real `plan`
/// path. Two cases: two drivers for one capability (happy) and a single
/// provider for a different capability (edge).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  final capture = [
    ServiceMethodSpec(
      name: 'capture',
      inputs: const [PatternField(name: 'photoId', type: 'String')],
      outputType: 'Photo',
      kind: ServiceReturnKind.future,
    ),
  ];

  test('happy path — two drivers for Camera emit both providers', () async {
    await recordGoldenPlan(
      plugin: 'provider',
      caseName: 'happy',
      emit: () async {
        final plugin = ProviderPlugin(
          providers: [
            ProviderSpec(
              driver: 'AvFoundation',
              capability: 'Camera',
              methods: capture,
            ),
            ProviderSpec(
              driver: 'CameraX',
              capability: 'Camera',
              methods: capture,
            ),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });

  test('edge — a single provider for a different capability', () async {
    await recordGoldenPlan(
      plugin: 'provider',
      caseName: 'edge',
      emit: () async {
        final plugin = ProviderPlugin(
          providers: [
            ProviderSpec(
              driver: 'Gavelling',
              capability: 'Storage',
              methods: [
                ServiceMethodSpec(
                  name: 'read',
                  inputs: const [PatternField(name: 'key', type: 'String')],
                  outputType: 'Uint8List',
                  kind: ServiceReturnKind.future,
                ),
              ],
            ),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });
}
