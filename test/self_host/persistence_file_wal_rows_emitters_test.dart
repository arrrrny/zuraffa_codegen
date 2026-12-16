import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for [PersistenceFileWalRowsEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the driver is the final FileWalRows implementation', () {
    final rows = factory.fileWalRows();
    expect(rows.name, 'FileWalRows');
    expect(
      rows.implements.map((t) => t.symbol),
      contains('PersistentStoreRows'),
    );
  });

  test('the driver is part of the emitted rows module', () {
    expect(
      factory
          .emit(
            coreVersion: '9.9.9',
            mechanisms: [PersistenceMechanism.fileWal],
          )
          .singleWhere((op) => op.path == rowsModule)
          .content,
      contains('FileWalRows'),
    );
  });
}
