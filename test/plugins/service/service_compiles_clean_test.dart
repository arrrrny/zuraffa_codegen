// Compiles-clean gate for the `service` emitter (AGENTS.md rule 15,
// zuraffa_codegen#2476). The emitter used to name the method payloads with no
// import for them, so the standalone contract did not compile under
// `--fatal-infos`.
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';

import '../../support/emitter_compiles_clean.dart';

void main() {
  test('the emitted capability service compiles against the real kernel (#2476)', () async {
    await runsEmitterCompilesClean(
      name: 'service/camera',
      // The payloads exist (resolved); the contract is the file being emitted,
      // so it imports only its payloads plus the kernel.
      partialFiles: {
        'lib/src/model/photo.dart': photoSource,
        'lib/src/model/resolution.dart': resolutionSource,
      },
      analyzeExtraFiles: const {},
      pubspec: emitterAppPubspecForCurrentRepo(),
      plan: (rooted) async => (await ServicePlugin(
        services: [
          ServiceSpec(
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
  });
}
