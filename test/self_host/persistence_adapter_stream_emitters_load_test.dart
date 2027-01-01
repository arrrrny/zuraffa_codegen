import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

import '../support/zuraffa_core_gate.dart';

/// The emitted source of [method], for shape assertions.
String emit(Method method) => method.accept(DartEmitter()).toString();

/// Pairing test for [PersistenceAdapterLoadEmitters] (AGENTS.md rule 11):
/// the `load` / `decode` / `_decodeAll` / `_persist` arms that live in
/// `persistence_adapter_stream_emitters_load.dart`.
void main() {
  const factory = PersistenceFactory();

  test('the load and persist arms name their methods', () {
    expect(factory.loadMethod(PersistenceMechanism.fileWal).name, 'load');
    expect(factory.loadMethod(PersistenceMechanism.sqlite).name, 'load');
    expect(
      factory.persistMethod(PersistenceMechanism.fileWal).name,
      '_persist',
    );
    expect(factory.persistMethod(PersistenceMechanism.sqlite).name, '_persist');
    expect(factory.decodeMethod().name, 'decode');
    expect(factory.decodeAllMethod().name, '_decodeAll');
  });

  test('the persistent load decodes and mirrors; in-memory just reads', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.loadMethod(mechanism).body.toString();
      if (mechanism == PersistenceMechanism.inMemory) {
        expect(
          source,
          contains('readAll'),
          reason: 'in-memory loads via readAll',
        );
      } else {
        expect(source, contains('decodeAll'), reason: '$mechanism must decode');
        expect(source, contains('_store'), reason: '$mechanism must mirror');
      }
    }
  });

  test(
    '_decodeAll decodes through the strict boundary into an unmodifiable list',
    () {
      final source = factory.decodeAllMethod().body.toString();
      expect(source, contains('ZorphyWireMode.strict'));
      expect(source, contains('unmodifiable'));
      expect(factory.decodeMethod().name, 'decode');
      expect(factory.decodeMethod().body, isNotNull);
    },
  );

  // Issue #2691: the pool.run input is a record (descriptor + raw) and the
  // worker is a static tear-off (_decodePooled<T>), so the closure captures
  // NOTHING — not `this`, not `_store`, not even the descriptor as a local.
  test('issue #2691: the pool.run closure passes a record and a static tear-off, capturing nothing', () {
    final source = emit(factory.decodeMethod());
    expect(
      source,
      contains('_decodePooled<T>'),
      reason: 'the pool.run worker must be the static _decodePooled<T> tear-off',
    );
    expect(
      source,
      contains('(descriptor: _descriptor, raw: raw)'),
      reason: 'the pool input must be the (descriptor, raw) record',
    );
    expect(
      source,
      contains('({ZorphyEntityDescriptor<T> descriptor, Map<String, Object?> raw})'),
      reason: 'pool.run must be typed over the record input',
    );
    expect(
      source,
      isNot(contains('(input) => _store.decode')),
      reason: 'the pool.run closure must not capture _store',
    );
    expect(
      source,
      isNot(contains('(input) => _decodeStrict')),
      reason: 'the pool.run closure must not be a descriptor-only lambda',
    );
  });

  // Issue #2123: the emitted static helper mirrors ZfaStore.decode's
  // migration seam and strict boundary, and the pool == null path still
  // delegates to the store decode with strict mode.
  test('issue #2123: emitted _decodeStrict migrates, wraps migrateWire throws, decodes strictly', () {
    final source = emit(factory.decodeStrictHelperMethod());
    // migration seam: apply migrateWire for older schemas, stamp current version
    expect(source, contains('migrate != null && fromVersion < current'));
    expect(source, contains('...migrate(raw, fromVersion)'));
    expect(source, contains("'schemaVersion': current"));
    // a migrateWire throw becomes AppFailure.boundaryViolation
    expect(source, contains('migrateWire threw'));
    expect(source, contains('AppFailure.boundaryViolation'));
    // strict decoding on the final fromWire, violations preserved in the fold
    expect(
      source,
      contains('fromWire(effective, mode: ZorphyWireMode.strict)'),
    );
    expect(source, contains('violations: error.violations'));
    // generic over E with the ZorphyEntityBase bound, returning Result<E, AppFailure>
    expect(
      source,
      contains(
        'static Result<E, AppFailure> _decodeStrict<E extends ZorphyEntityBase<Object?>>',
      ),
    );
  });

  test('issue #2123: the pool == null path still delegates to _store.decode with strict mode', () {
    final source = emit(factory.decodeMethod());
    expect(
      source,
      contains(
        '_store.decode<T>(_descriptor, raw, mode: ZorphyWireMode.strict',
      ),
      reason: 'the no-pool fast path must keep delegating to the store decode with strict mode',
    );
  });

  test('issue #2691: the generated in-memory adapter class carries _decodeStrict + the _decodePooled record worker and a tear-off closure', () {
    final coreVersion = zuraffaCoreVersion() ?? '8.0.0-dev.72';
    final ops = factory.emit(
      coreVersion: coreVersion,
      mechanisms: [PersistenceMechanism.inMemory],
    );
    final source = ops
        .firstWhere(
          (op) => op.path.contains('in_memory'),
          orElse: () => ops.first,
        )
        .content;
    expect(
      source,
      contains('static Result<E, AppFailure> _decodeStrict'),
      reason: 'the generated class must register the static _decodeStrict helper',
    );
    expect(
      source,
      contains('ZorphyEntityBase<Object?>'),
      reason: 'the helper must carry the ZorphyEntityBase bound',
    );
    expect(
      source,
      contains('_decodePooled<T>'),
      reason: 'the generated decode closure must use the _decodePooled<T> tear-off',
    );
    expect(
      source,
      contains('static Result<T, AppFailure> _decodePooled<'),
      reason: 'the generated class must register the record-taking _decodePooled worker',
    );
    expect(
      source,
      contains('record.descriptor, record.raw'),
      reason: 'the _decodePooled worker must delegate to _decodeStrict via the record',
    );
    expect(
      source,
      isNot(contains('(input) => _store.decode')),
      reason: 'the generated closure must not capture _store',
    );
  });
}
