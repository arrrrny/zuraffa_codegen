import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterCasEmitters] (AGENTS.md rule 11): the
/// atomic compare-and-set arms and the patch reconciliation.
void main() {
  const factory = PersistenceFactory();

  test('the CAS arm is emitted once per mechanism', () {
    for (final mechanism in PersistenceMechanism.values) {
      final method = factory.compareAndSetMethod(mechanism);
      expect(method.name, 'compareAndSet');
      expect(method.body, isNotNull);
    }
  });

  test('the reconcile helper is the patch reconciliation', () {
    expect(factory.reconcileMethod().name, '_reconcilePatch');
  });
}
