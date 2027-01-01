import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Pairing test for the emitted smoke test (AGENTS.md rule 11): the probes it
/// carries are decided by the axis selection and the kernel version, so both
/// decisions are asserted here.
void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.45',
    publicSurface: ['Result'],
    capabilities: [CapabilityDescriptor(name: 'clock')],
    bridges: [],
  );

  String smoke(Manifest m, Set<SelfHostAxis> axes) => ZuraffaPackageEmitter()
      .emit(m, axes: axes)
      .firstWhere((operation) => operation.path == 'test/smoke_test.dart')
      .content!;

  test('the smoke test asserts the curated core surface', () {
    final source = smoke(manifest, {SelfHostAxis.runtime});
    expect(
      source,
      contains("test('the facade exposes the curated core surface'"),
    );
    expect(source, contains('expect(ZfaContext.root(), isA<ZfaContext>());'));
  });

  test('a capability provider is probed only when its axis is selected', () {
    expect(
      smoke(manifest, {SelfHostAxis.capability}),
      contains('expect(const SystemClockProvider().now(), isA<DateTime>());'),
    );
    expect(
      smoke(manifest, {SelfHostAxis.persistence}),
      isNot(contains('SystemClockProvider')),
    );
  });

  test(
    'the processIdempotencyOwner probe pins the sysctl executable order',
    () {
      // A mutation survivor (issue #1604): the probe is emitted as a string, so
      // a swapped `expect(executable, 'sysctl')` passes at runtime — the fake
      // sysctl always receives 'sysctl'. Only the emitted text pins the order.
      final ownerManifest = Manifest(
        coreVersion: '8.0.0-dev.45',
        publicSurface: ['Result'],
        capabilities: [CapabilityDescriptor(name: 'idempotency_owner')],
        bridges: [],
      );
      final source = smoke(ownerManifest, {SelfHostAxis.capability});
      expect(source, contains("expect(executable, 'sysctl');"));
      expect(source, isNot(contains("expect('sysctl', executable)")));
    },
  );

  test('the durable acceptance follows the testing axis of a proof-in-testing kernel', () {
    final withTesting = smoke(manifest, {SelfHostAxis.testing});
    expect(
      withTesting,
      contains('a durable task killed mid-phase resumes from the journal'),
    );
    expect(
      withTesting,
      contains("import 'package:zuraffa/zuraffa_testing.dart';"),
    );

    final withoutTesting = smoke(manifest, {SelfHostAxis.runtime});
    expect(
      withoutTesting,
      isNot(contains('a durable task killed mid-phase resumes')),
    );
    expect(
      withoutTesting,
      isNot(contains("import 'package:zuraffa/zuraffa_testing.dart';")),
    );
  });

  test('the dev.53 runtime clock needs no testing axis or import', () {
    final current = Manifest(
      coreVersion: '8.0.0-dev.53',
      publicSurface: manifest.publicSurface,
      capabilities: manifest.capabilities,
      bridges: manifest.bridges,
    );
    for (final axes in <Set<SelfHostAxis>>[
      <SelfHostAxis>{SelfHostAxis.runtime},
      <SelfHostAxis>{SelfHostAxis.testing},
    ]) {
      final source = smoke(current, axes);
      expect(
        source,
        contains('a durable task killed mid-phase resumes from the journal'),
      );
      expect(
        source,
        isNot(contains("import 'package:zuraffa/zuraffa_testing.dart';")),
      );
    }
  });

  test('the emitted kill test asserts the typed-Result failure, not a thrown StateError', () {
    // dev.75 core: ZfaTaskRunner.runOrResume returns Future<Result<O, AppFailure>>
    // and surfaces a storage-boundary kill as Result.err(AppFailure.from(...))
    // (zuraffa_core 8.0.0-dev.75 zfa_task_runner.dart:221-224). The emitted kill
    // test must assert the typed-Result failure, not the pre-refactor throw.
    final current = Manifest(
      coreVersion: '8.0.0-dev.53',
      publicSurface: manifest.publicSurface,
      capabilities: manifest.capabilities,
      bridges: manifest.bridges,
    );
    final source = smoke(current, {SelfHostAxis.runtime});
    final killStart = source.indexOf("test('a durable task killed mid-phase");
    expect(
      killStart >= 0,
      isTrue,
      reason: 'the durable kill test is emitted for a runtime kernel',
    );
    final killEnd = source.indexOf("test('a failing phase", killStart);
    final killBlock = source.substring(killStart, killEnd);
    expect(
      killBlock,
      isNot(contains('throwsA')),
      reason: 'no pre-refactor throw assertion in the kill test',
    );
    expect(
      killBlock,
      contains('isErr'),
      reason: 'the kill test asserts the typed-Result failure',
    );
    expect(
      killBlock,
      contains("expect(journal.single.phaseName, 'reserve')"),
      reason: 'the kill journal assertions are intact',
    );
  });
}
