import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Pairing test for `lib/src/self_host/zuraffa_package_smoke_templates.dart`
/// (AGENTS.md rule 11).
void main() {
  Manifest manifestFor(String coreVersion) => Manifest(
    coreVersion: coreVersion,
    publicSurface: const <String>[],
    capabilities: const <CapabilityDescriptor>[],
    bridges: const <WidgetBridgeDescriptor>[],
  );

  String smokeFor(String coreVersion) => const ZuraffaPackageEmitter()
      .emit(manifestFor(coreVersion))
      .singleWhere((op) => op.path == 'test/smoke_test.dart')
      .content!;

  test('pre-dev.73 smoke template retains the legacy StateError assertion', () {
    final smoke = smokeFor('8.0.0-dev.72');
    expect(smoke, contains('ZfaVirtualClock(0)'));
    expect(smoke, contains('throwsA(isA<StateError>())'));
    expect(smoke, contains('final class _KillOnceStorage'));
  });

  test('dev.73+ smoke template swaps in the typed UnexpectedFailure Err', () {
    final smoke = smokeFor('8.0.0-dev.80');
    expect(smoke, contains('isA<UnexpectedFailure>()'));
    expect(smoke, contains("contains('simulated process kill')"));
    expect(smoke, isNot(contains('throwsA(isA<StateError>())')));
  });
}
