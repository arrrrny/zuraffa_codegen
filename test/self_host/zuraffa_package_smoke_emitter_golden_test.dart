import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Golden for the emitted `test/smoke_test.dart` of [ZuraffaPackageEmitter]
/// when every capability is selected. That input exercises the whole
/// `_kProviderProbes` map (including the `processIdempotencyOwner` sysctl
/// probe), so a mutation in the probe strings or in `_smokeTest`'s assembly
/// changes these bytes and fails here instead of passing silently.
final Manifest _goldenManifest = Manifest(
  coreVersion: '8.0.0-dev.45',
  publicSurface: ['Result'],
  capabilities: [
    for (final name in CapabilityFactory.capabilityNames)
      CapabilityDescriptor(name: name),
  ],
  bridges: [],
);

void main() {
  final emitted = ZuraffaPackageEmitter()
      .emit(_goldenManifest, axes: {SelfHostAxis.capability})
      .firstWhere((operation) => operation.path == 'test/smoke_test.dart')
      .content!;
  final golden = File('test/self_host/fixtures/smoke_test.golden');

  test('the emitted smoke test matches its golden byte-for-byte', () {
    expect(golden.existsSync(), isTrue, reason: 'missing golden');
    expect(
      emitted,
      golden.readAsStringSync(),
      reason:
          'emitted smoke test differs from the golden — a smoke emitter '
          'source mutation changed the output',
    );
  });
}
