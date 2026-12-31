// Compiles-clean gate for the `provider` emitter (AGENTS.md rule 15,
// zuraffa_codegen#2476). The emitter used to name the capability contract, the
// driver backend and the method payloads with no import for them, so the
// standalone file did not compile under `--fatal-infos`.
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';

import '../../support/emitter_compiles_clean.dart';

void main() {
  test(
    'the emitted driver provider compiles against the real kernel (#2476)',
    () async {
      await runsEmitterCompilesClean(
        name: 'provider/avfoundation_camera',
        // The payloads and the driver backend exist (resolved); the capability
        // contract is generated in the same run, so it is absent while
        // planning and the emitter must fall back to its conventional import.
        partialFiles: {
          'lib/src/model/photo.dart': photoSource,
          'lib/src/model/resolution.dart': resolutionSource,
          'lib/src/data/backends/avfoundation_backend.dart':
              avFoundationBackendSource,
        },
        analyzeExtraFiles: {
          'lib/src/domain/services/camera_service.dart': cameraServiceSource,
        },
        plan: (rooted) async => (await ProviderPlugin(
          providers: [
            ProviderSpec(
              driver: 'AvFoundation',
              capability: 'Camera',
              methods: [
                const ServiceMethodSpec(
                  name: 'take',
                  inputs: [PatternField(name: 'res', type: 'Resolution')],
                  outputType: 'Photo',
                  kind: ServiceReturnKind.future,
                ),
              ],
            ),
          ],
        ).plan(rooted)).operations,
      );
    },
  );
}
