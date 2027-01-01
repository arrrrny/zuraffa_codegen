import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterBatchEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the batch and flush arms remain emitted', () {
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
  });

  test('the persistent batch arm reconciles every touched bucket from the current durable, retaining flushed entries', () {
    final emitted = CodeBuilderFactory.emit(
      factory.batchMethod(PersistenceMechanism.sqlite),
    );
    expect(emitted, contains('_serializedAll'));
    expect(emitted, contains('await _flush(value)'));
    expect(emitted, contains('_reconcileMirrorToDurable(touchedTypeNames)'));
    expect(emitted, isNot(contains('_snapshotTouchedDurable')));
    expect(emitted, isNot(contains('_restoreDurableSnapshot')));
  });
}
