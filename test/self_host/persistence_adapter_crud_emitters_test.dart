import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_crud_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Renders one emitted [Constructor] or [Method] through a throwaway class, so
/// this pair test asserts the emitter's real source (the same way the entrypoint
/// test greps `emitAdapter` output) rather than code_builder internals.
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

String _renderMethod(Method m) => CodeBuilderFactory.emit(
  Library(
    (b) => b.body.add(
      Class(
        (cl) => cl
          ..name = 'Probe'
          ..methods.add(m),
      ),
    ),
  ),
);

/// Pairing test for [PersistenceAdapterCrudEmitters] (AGENTS.md rule 11): the
/// CRUD surface split out of `persistence_adapter_emitters.dart` — the three
/// constructors, `dispose`/`_notify`/`descriptor`/`read`/`readAll`/`upsert`/
/// `patch` — asserted on the emitted source, as the entrypoint file owns them
/// no longer.
void main() {
  const factory = PersistenceFactory();

  test('adapterConstructor: in-memory takes the store and descriptor and no '
      'durable members', () {
    final source = _renderConstructor(
      factory.adapterConstructor(PersistenceMechanism.inMemory, '8.0.0-dev.67'),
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
      final source = _renderConstructor(
        factory.adapterConstructor(mechanism, '8.0.0-dev.67'),
      );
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

  test('disposeMethod marks disposal started before its first await, closes '
      'the watch controllers and the change stream', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = _renderMethod(factory.disposeMethod(mechanism));
      expect(source, contains('_disposed = true;'), reason: mechanism.name);
      expect(source, contains('_watches.remove(controller)?.call();'));
      expect(source, contains('await _changes.close();'));
      expect(
        source,
        contains('const Duration(seconds: 1)'),
        reason:
            '$mechanism: only the watch-controller close stays bounded at 1s '
            '(a paused subscription defers its done event)',
      );
    }
  });

  test('disposeMethod: the durable drain is bounded by disposeTimeout and '
      'reports, never silently drops, an undrained chain (#1197)', () {
    final durable = _renderMethod(
      factory.disposeMethod(PersistenceMechanism.fileWal),
    );
    expect(durable, contains('_disposeTimeout'));
    expect(durable, contains('on TimeoutException'));
    expect(durable, contains('still running'));
    expect(durable, contains('throw TimeoutException('));

    final inMemory = _renderMethod(
      factory.disposeMethod(PersistenceMechanism.inMemory),
    );
    expect(
      inMemory,
      isNot(contains('_disposeTimeout')),
      reason: 'an in-memory adapter has no mutation chain to drain',
    );
    expect(inMemory, isNot(contains('still running')));
  });

  test(
    'disposeMethod documents the timeout only on a mechanism-backed adapter',
    () {
      final durableDocs = _renderMethod(
        factory.disposeMethod(PersistenceMechanism.fileWal),
      );
      expect(durableDocs, contains('disposeTimeout'));
      expect(durableDocs, contains('TimeoutException'));

      final inMemoryDocs = _renderMethod(
        factory.disposeMethod(PersistenceMechanism.inMemory),
      );
      expect(
        inMemoryDocs,
        isNot(contains('TimeoutException')),
        reason: 'an in-memory adapter has no drain to throw',
      );
    },
  );

  test('notifyMethod is a no-op on a closed change stream (review #193)', () {
    final source = _renderMethod(factory.notifyMethod());
    expect(source, contains('void _notify()'));
    expect(
      source.replaceAll(RegExp(r'\s+'), ' '),
      contains('if (_changes.isClosed) { return; }'),
    );
    expect(source, contains('_changes.add(null);'));
  });

  test('descriptorGetter returns the stored descriptor and overrides', () {
    final source = _renderMethod(factory.descriptorGetter('8.0.0-dev.67'));
    expect(source, contains('ZorphyEntityDescriptor<T> get descriptor'));
    expect(source, contains('@override'));
    expect(source, contains('return _descriptor;'));
  });

  test('readMethod reads one key through the store port', () {
    final source = _renderMethod(factory.readMethod());
    expect(source, contains('Future<Result<T?, AppFailure>> read(Object key)'));
    expect(source, contains('async'));
    expect(source, contains('_store.read<T>(_descriptor, key)'));
  });

  test('readMethod turns an unaddressable key into Result.err instead of an '
      'uncaught throw (issue #2219)', () {
    final source = _renderMethod(factory.readMethod());
    // The store port throws AppFailure('key.unsupported') synchronously for a
    // key it cannot address; read() must answer a typed Result, never let
    // the throw escape the Future<Result<T?, AppFailure>> it promises.
    expect(source, contains('try {'));
    expect(source, contains('on AppFailure catch (error)'));
    expect(source, contains('Result<T?, AppFailure>.err(error)'));
    expect(source, contains('AppFailure.storage('));
    expect(source, contains("code: 'store.read.failed'"));
  });

  test('readAllMethod reads every row and returns an unmodifiable list', () {
    final source = _renderMethod(factory.readAllMethod());
    expect(source, contains('Future<Result<List<T>, AppFailure>> readAll('));
    expect(source, contains('Result<List<T>, AppFailure>.ok'));
    expect(
      source,
      contains('List<T>.unmodifiable(_store.readAll<T>(_descriptor))'),
    );
  });

  test('upsertMethod and patchMethod delegate to the write arms', () {
    for (final mechanism in PersistenceMechanism.values) {
      expect(
        _renderMethod(factory.upsertMethod(mechanism)),
        _renderMethod(factory.upsertWriteMethod(mechanism)),
        reason: '${mechanism.name}: upsert must ride the mutation write arm',
      );
      expect(
        _renderMethod(factory.patchMethod(mechanism, '8.0.0-dev.67')),
        _renderMethod(factory.patchWriteMethod(mechanism, '8.0.0-dev.67')),
        reason: '${mechanism.name}: patch must ride the mutation write arm',
      );
    }
  });
}
