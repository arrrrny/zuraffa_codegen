import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteEmitters] (AGENTS.md rule 11): the
/// serialized write chain and the flush arm.
void main() {
  const factory = PersistenceFactory();

  test('the serialized chain wraps the per-key and bulk bodies', () {
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
  });

  test('the batch and flush arms are emitted', () {
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
  });
}
