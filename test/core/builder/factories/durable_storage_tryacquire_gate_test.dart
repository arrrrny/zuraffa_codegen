import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// #2682 — the emitted `tryAcquire` must mirror the TARGET kernel's non-due
/// waiting refusal. Zuraffa_core dev.76 added the gate and refuses a non-due
/// `waiting` record unconditionally (issue #680 conformance); dev.72 and
/// earlier have no such gate, and an unversioned target is pre-.76. The old
/// gated form (`!leaseExpired && !parkedForRecovery`) matched neither kernel.
///
/// Both emitted backends share the `_tryAcquireMethod` body, so the gate is
/// asserted on the sqlite and jsonl emissions alike.
///
/// Assertions key off emitted comments (formatting-robust against dart_style).
/// RED on the unfixed emitter: dev.76 emitted the gated refusal, which
/// ACQUIRED the expired-lease non-due waiting record the conformance test
/// expects to be refused, and carries no .76 unconditional-refusal marker.
String emit(DurableStorageBackend backend, String coreVersion) =>
    const DurableStorageFactory().emit(backend, coreVersion: coreVersion);

const _unconditional76 = '#2682: non-due waiting refused unconditionally';
const _oldGated = 'non-due check is gated on it not';

const _backends = <DurableStorageBackend>[
  DurableStorageBackend.jsonl,
  DurableStorageBackend.sqlite,
];

void main() {
  test('dev.76 emits the UNCONDITIONAL non-due refusal for both backends, '
      'not the gated form', () {
    for (final backend in _backends) {
      final out = emit(backend, '8.0.0-dev.76');
      expect(
        out,
        contains(_unconditional76),
        reason: '$backend dev.76 must emit the unconditional non-due refusal',
      );
      expect(
        out,
        isNot(contains(_oldGated)),
        reason: '$backend dev.76 must not carry the gated form',
      );
    }
  });

  test('pre-.76 / unversioned emit no .76 refusal and not the gated form, '
      'both backends', () {
    for (final backend in _backends) {
      for (final v in <String>['8.0.0-dev.72', 'unversioned']) {
        final out = emit(backend, v);
        expect(
          out,
          isNot(contains(_unconditional76)),
          reason:
              '$backend $v must not emit the .76-only unconditional refusal',
        );
        expect(
          out,
          isNot(contains(_oldGated)),
          reason: '$backend $v must not carry the gated form',
        );
      }
    }
  });
}
