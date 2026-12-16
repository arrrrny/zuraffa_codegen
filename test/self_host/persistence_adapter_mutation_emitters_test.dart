import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterMutationEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('each mutation member names its kernel port method', () {
    expect(factory.deleteMethod(PersistenceMechanism.sqlite).name, 'delete');
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
    expect(factory.queryMethod().name, 'query');
    expect(factory.snapshotMethod().name, '_snapshot');
  });

  test('the mechanism-backed members take the mechanism into account', () {
    final sqlite = factory.deleteMethod(PersistenceMechanism.sqlite);
    final inMemory = factory.deleteMethod(PersistenceMechanism.inMemory);
    expect(sqlite.body.toString(), isNot(inMemory.body.toString()));
  });
}
