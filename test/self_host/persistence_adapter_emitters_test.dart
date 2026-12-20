import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterEmitters] (AGENTS.md rule 11): the
/// adapter class and its core members are asserted directly.
void main() {
  const factory = PersistenceFactory();

  test('adapterClass names one adapter per mechanism', () {
    expect(
      factory.adapterClass(PersistenceMechanism.inMemory),
      'InMemoryStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.sqlite),
      'SqliteStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.fileWal),
      'FileWalStoreDataSource',
    );
  });

  test('emitAdapter emits the mechanism adapter over the store port', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.emitAdapter('9.9.9', mechanism);
      expect(
        source,
        contains('final class ${factory.adapterClass(mechanism)}'),
      );
      if (mechanism == PersistenceMechanism.inMemory) {
        expect(source, contains('ZfaStoreAdapter<T>'));
      } else {
        // Issue #1197: the durable body is emitted once in the shared base,
        // and a mechanism file is a thin wrapper naming the backend.
        expect(
          source,
          contains('extends PersistentStoreDataSource<T>'),
          reason: mechanism.name,
        );
        expect(
          source,
          contains('persistent_rows.dart'),
          reason: mechanism.name,
        );
        expect(
          source,
          contains('persistent_store_adapter.dart'),
          reason: mechanism.name,
        );
        expect(
          source,
          isNot(contains('_serialized(')),
          reason: '${mechanism.name} must not carry its own durable body',
        );
      }
    }
  });

  test('every durable mechanism emits the same adapter body', () {
    String body(PersistenceMechanism mechanism) => factory
        .emitAdapter('9.9.9', mechanism)
        .replaceAll(factory.adapterClass(mechanism), '<Adapter>');

    expect(
      body(PersistenceMechanism.sqlite),
      body(PersistenceMechanism.fileWal),
      reason:
          'the shared durable base is emitted from one representative '
          'mechanism; a mechanism-specific emitter branch would silently '
          'leave one wrapper inheriting the other mechanism body',
    );
  });

  test('the durable implementation is emitted once, in the shared base', () {
    final source = factory.emitPersistentAdapterBase('9.9.9');
    expect(
      source,
      contains('T extends ZorphyEntityBase<Object?>'),
      reason: 'the adapter bound must be explicit, never raw (#1225)',
    );
    expect(source, isNot(contains('ZorphyEntityBase>')));
    expect(source, contains('implements ZfaStoreAdapter<T>'));
    expect(source, contains('Future<void> dispose() async {'));
    expect(source, contains('Future<R> _serialized<R>('));
    expect(source, contains('persistent_rows.dart'));
  });

  test('adapterMethods carries every member, persistence members included', () {
    List<String> names(PersistenceMechanism mechanism) => factory
        .adapterMethods(mechanism)
        .map((method) => method.name ?? '<unnamed>')
        .toList();

    expect(names(PersistenceMechanism.inMemory), [
      'descriptor',
      'read',
      'readAll',
      'decode',
      'upsert',
      'patch',
      'compareAndSet',
      'delete',
      'batch',
      'query',
      '_snapshot',
      'watch',
      'watchQuery',
      'dispose',
      '_notify',
      'load',
    ]);
    expect(names(PersistenceMechanism.sqlite), [
      'descriptor',
      'read',
      'readAll',
      'decode',
      'upsert',
      'patch',
      'compareAndSet',
      'delete',
      'batch',
      'query',
      '_snapshot',
      'watch',
      'watchQuery',
      'dispose',
      '_notify',
      '_serialized',
      '_serializedAll',
      '_reconcilePatch',
      'load',
      '_decodeAll',
      '_persist',
      '_flush',
    ]);
  });

  test('the core members name their kernel port methods', () {
    expect(factory.descriptorGetter().name, 'descriptor');
    expect(factory.readMethod().name, 'read');
    expect(factory.readAllMethod().name, 'readAll');
    expect(factory.decodeMethod().name, 'decode');
    expect(factory.upsertMethod(PersistenceMechanism.sqlite).name, 'upsert');
    expect(factory.patchMethod(PersistenceMechanism.sqlite).name, 'patch');
    expect(
      factory.compareAndSetMethod(PersistenceMechanism.sqlite).name,
      'compareAndSet',
    );
  });
}
