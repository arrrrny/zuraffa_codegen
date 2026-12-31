import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteMutateEmitters] (AGENTS.md rule 11):
/// the rows write with its store-key preflight and the delete arm.
void main() {
  const factory = PersistenceFactory();

  test('the write arms name their methods', () {
    expect(
      factory.persistWriteMethod(PersistenceMechanism.sqlite).name,
      '_persist',
    );
    expect(
      factory.persistWriteMethod(PersistenceMechanism.fileWal).name,
      '_persist',
    );
    expect(
      factory.persistWriteMethod(PersistenceMechanism.inMemory).name,
      '_persist',
    );
    expect(factory.deleteMethod(PersistenceMechanism.sqlite).name, 'delete');
    expect(factory.deleteMethod(PersistenceMechanism.inMemory).name, 'delete');
  });

  test('the rows write preflights the key before the row is written', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.persistWriteMethod(mechanism).body.toString();
      if (mechanism == PersistenceMechanism.inMemory) {
        expect(source, contains('Future<void>.value()'));
      } else {
        expect(source, contains('zfaPrincipalKeyDigest(_descriptor, key)'));
        expect(source, contains('_rows.put('));
      }
    }
  });

  test('the delete arm answers a typed Result and never leaks a throw', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.deleteMethod(mechanism).body.toString();
      expect(source, contains('Result<bool, AppFailure>'));
      expect(source, contains("code: 'store.delete.failed'"));
      expect(source, contains('_notify()'));
    }
  });
}
