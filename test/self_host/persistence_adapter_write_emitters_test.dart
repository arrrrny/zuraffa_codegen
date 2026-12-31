import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteEmitters] (AGENTS.md rule 11): the
/// serialized write chain and the single-entity write/delete arms that live in
/// `persistence_adapter_write_emitters.dart`.
void main() {
  const factory = PersistenceFactory();

  test('the serialized chain wraps the per-key and bulk bodies', () {
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
  });

  test('the serialized chain clears its own tail only', () {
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

  test(
    'the single-entity write and delete arms name their methods and are async',
    () {
      for (final mechanism in PersistenceMechanism.values) {
        final persist = factory.persistWriteMethod(mechanism);
        expect(persist.name, '_persist');
        expect(persist.modifier.toString(), contains('async'));

        final delete = factory.deleteMethod(mechanism);
        expect(delete.name, 'delete');
        expect(delete.modifier.toString(), contains('async'));
      }
    },
  );

  test(
    'the in-memory delete notifies after the removal and wraps the store call',
    () {
      final source = CodeBuilderFactory.emit(
        factory.deleteMethod(PersistenceMechanism.inMemory),
      );
      expect(source, contains('_store.delete<T>(_descriptor, key)'));
      expect(source, contains('_notify();'));
      expect(source, contains('store.delete.failed'));
    },
  );

  test('the mechanism delete erases through the rows driver inside the per-key chain', () {
    final source = CodeBuilderFactory.emit(
      factory.deleteMethod(PersistenceMechanism.sqlite),
    );
    expect(source, contains('_serialized(key, () async {'));
    expect(source, contains('_rows.erase(_descriptor.typeName, key)'));
    expect(source, contains('_store.delete<T>(_descriptor, key)'));
  });
}
