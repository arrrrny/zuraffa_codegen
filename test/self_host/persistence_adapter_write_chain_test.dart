import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteChainEmitters] (AGENTS.md rule 11):
/// the per-key chain and the bulk barrier every durable write rides.
void main() {
  const factory = PersistenceFactory();

  test('the serialized chain wraps the per-key and bulk bodies', () {
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
  });

  test('the serialized chain clears its own tail only', () {
    final perKey = factory.serializedMethod().body.toString();
    final bulk = factory.serializedAllMethod().body.toString();
    expect(perKey, contains('if (identical(_mutations[identity], tail)) {'));
    expect(bulk, contains('if (identical(_barrier, tail)) {'));
    expect(perKey, contains('unawaited(_mutations.remove(identity));'));
    expect(bulk, contains('_barrier = Future<void>.value();'));
  });
}
