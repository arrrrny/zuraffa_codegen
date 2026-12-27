import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_crud_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Renders one emitted [Constructor] through a throwaway class, so this pair
/// test asserts the emitter's real source (the same way the entrypoint test
/// greps `emitAdapter` output) rather than code_builder internals.
String _renderConstructor(Constructor c) => CodeBuilderFactory.emit(
  Library(
    (b) => b.body.add(
      Class(
        (cl) => cl
          ..name = 'Probe'
          ..constructors.add(c),
      ),
    ),
  ),
);

/// Pairing test for [PersistenceAdapterCrudEmitters] (AGENTS.md rule 11): the
/// adapter, durable-wrapper and delegating constructors split out of
/// `persistence_adapter_emitters.dart`, asserted on the emitted source. The
/// member emitters beside them are owned by the core part, whose paired test
/// asserts them.
void main() {
  const factory = PersistenceFactory();

  test('adapterConstructor: in-memory takes the store and descriptor and no '
      'durable members', () {
    final source = _renderConstructor(
      factory.adapterConstructor(PersistenceMechanism.inMemory),
    );
    expect(source, contains('ZfaStore store'));
    expect(source, contains('ZorphyEntityDescriptor<T> descriptor'));
    expect(source, contains('_store = store'));
    expect(source, contains('_descriptor = descriptor'));
    expect(source, isNot(contains('rows')));
    expect(source, isNot(contains('disposeTimeout')));
  });

  test('adapterConstructor: a durable adapter adds the required rows and the '
      '30s disposeTimeout default, and assigns every field', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final source = _renderConstructor(factory.adapterConstructor(mechanism));
      expect(
        source,
        contains('required PersistentStoreRows rows'),
        reason: mechanism.name,
      );
      expect(
        source,
        contains('disposeTimeout = const Duration(seconds: 30)'),
        reason: mechanism.name,
      );
      expect(source, contains('_store = store'), reason: mechanism.name);
      expect(
        source,
        contains('_descriptor = descriptor'),
        reason: mechanism.name,
      );
      expect(source, contains('_rows = rows'), reason: mechanism.name);
      expect(
        source,
        contains('_disposeTimeout = disposeTimeout'),
        reason: mechanism.name,
      );
    }
  });

  test('wrapperConstructor and adapterDelegatingConstructor forward every '
      'parameter as a super formal with the default, carrying no own '
      'initializer (#1281)', () {
    for (final ctor in [
      factory.wrapperConstructor(),
      factory.adapterDelegatingConstructor(),
    ]) {
      final source = _renderConstructor(ctor);
      expect(source, contains('super.store'));
      expect(source, contains('super.descriptor'));
      expect(source, contains('required super.rows'));
      expect(
        source,
        contains('super.disposeTimeout = const Duration(seconds: 30)'),
      );
      expect(
        source,
        isNot(contains('_store = store')),
        reason: 'a super formal carries no forwarding initializer',
      );
    }
  });
}
