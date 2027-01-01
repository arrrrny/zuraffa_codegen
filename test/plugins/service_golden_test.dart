import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the service emitter (issue #2099).
///
/// The service plugin emits a pure abstract interface per `ServiceSpec` through
/// its real `plan` path. Two cases: a single-camera service (happy) and a
/// two-service plan (edge — multiple services in one run).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — single Camera service emits the interface', () async {
    await recordGoldenPlan(
      plugin: 'service',
      caseName: 'happy',
      emit: () async {
        final plugin = ServicePlugin(
          services: [
            ServiceSpec(
              capability: 'Camera',
              methods: [
                ServiceMethodSpec(
                  name: 'capture',
                  inputs: const [PatternField(name: 'photoId', type: 'String')],
                  outputType: 'Photo',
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

  test('edge — two services in one plan emit both interfaces', () async {
    await recordGoldenPlan(
      plugin: 'service',
      caseName: 'edge',
      emit: () async {
        final plugin = ServicePlugin(
          services: [
            ServiceSpec(
              capability: 'Camera',
              methods: [
                ServiceMethodSpec(
                  name: 'capture',
                  inputs: const [PatternField(name: 'photoId', type: 'String')],
                  outputType: 'Photo',
                  kind: ServiceReturnKind.future,
                ),
              ],
            ),
            ServiceSpec(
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
