import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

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

  // Issue #2724: the adapter `decode` pins the COMMITTED simple closure
  // (`pool.run` over the raw map with a plain `(input) => _store.decode(...)`
  // lambda), not the #2691 record-input / static `_decodePooled` / `_decodeStrict`
  // form — the strong-72 emitter must reproduce the committed
  // `persistent_store_adapter.dart` / `in_memory_store_datasource.dart` exactly.
  test('issue #2724: the adapter decode pins the committed simple closure', () {
    final source = factory.decodeMethod().body.toString();
    expect(
      source,
      contains('pool.run<Map<String, Object?>, Result<T, AppFailure>>'),
      reason: 'committed decode runs pool.run over the raw map',
    );
    expect(source, contains('(input) =>'));
    expect(
      source,
      contains(
        '_store.decode<T>(_descriptor, input, mode: ZorphyWireMode.strict)',
      ),
    );
    expect(source, isNot(contains('_decodePooled')));
    expect(source, isNot(contains('_decodeStrict')));
    expect(source, isNot(contains('(descriptor: _descriptor, raw: raw)')));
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
}
