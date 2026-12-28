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

/// The reassembled single E2E facade — the whole testing API, lossless from
/// the parent+parts split (#1865). Content assertions read this so they stay
/// valid across the split; the split structure and bytes are pinned by
/// zuraffa_flutter_testing_test and the emit golden.
String emitTestingSingle() =>
    ZuraffaFlutterTestingEmitter().apiSingleSource(testingManifest.coreVersion);

/// The emitted E2E facade split files (parent + parts), by path. The parent
/// carries the archetypes and the Zorphy-generated part directive (#1998);
/// the single source has no part directives, so parent-only assertions read
/// this map.
Map<String, String> emitTestingFacadeFiles([
  Manifest manifest = testingManifest,
]) => {
        for (final e in emitTesting(manifest).entries)
          if (e.key.startsWith('lib/src/testing/zfa_e2e_driver')) e.key: e.value,
      };
