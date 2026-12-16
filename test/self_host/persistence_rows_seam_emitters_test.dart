import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_rows_seam_emitters.dart';

/// Pairing test for [PersistenceRowsSeamEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the seam is the abstract backend-neutral rows port', () {
    final seam = factory.rowsSeam();
    expect(seam.name, 'PersistentStoreRows');
    expect(seam.abstract, isTrue);
  });

  test('the seam is part of the emitted rows module', () {
    expect(
      factory
          .emit(
            coreVersion: '9.9.9',
            mechanisms: [PersistenceMechanism.fileWal],
          )
          .singleWhere((op) => op.path == rowsModule)
          .content,
      contains('PersistentStoreRows'),
    );
  });
}
