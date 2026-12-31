import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteChainEmitters] (AGENTS.md rule 11):
/// the per-key and bulk serialization chains and the rows write with its
/// store-key preflight.
void main() {
  const factory = PersistenceFactory();

  test('the chains name the per-key and bulk methods', () {
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
  });

  test('each chain clears only its own tail', () {
    expect(
      CodeBuilderFactory.emit(factory.serializedMethod()),
      contains('if (identical(_mutations[identity], tail)) {'),
    );
    expect(
      CodeBuilderFactory.emit(factory.serializedAllMethod()),
      contains('if (identical(_barrier, tail)) {'),
    );
    expect(
      CodeBuilderFactory.emit(factory.serializedMethod()),
      contains('unawaited(_mutations.remove(identity));'),
    );
  });

  test('persistWriteMethod writes through the rows driver', () {
    for (final mechanism in PersistenceMechanism.values) {
      final method = factory.persistWriteMethod(mechanism);
      expect(method.name, '_persist');
      expect(method.body, isNotNull);
    }
  });
}
