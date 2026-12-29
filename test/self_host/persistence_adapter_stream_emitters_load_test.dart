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
