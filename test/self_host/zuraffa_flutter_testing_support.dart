import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// The empty manifest every testing-entrypoint emitter test emits from: the
/// testing surface is manifest-independent except for the provenance version.
const Manifest testingManifest = Manifest(
  coreVersion: '8.0.0-dev.1',
  publicSurface: <String>[],
  capabilities: <CapabilityDescriptor>[],
  bridges: <WidgetBridgeDescriptor>[],
);

/// The emitted testing-entrypoint files, by path.
Map<String, String> emitTesting([Manifest manifest = testingManifest]) => {
  for (final op in const ZuraffaFlutterTestingEmitter().emit(manifest))
    op.path: op.content!,
};
