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

  /// Mutation survivor (issue #1462): builtin.arith.sub_0 flips the hyphen in
  /// `in-flight` to `+` on the FileWalRows doc block at
  /// lib/src/self_host/persistence_file_wal_rows_emitters.dart:43. No test
  /// pinned the documentation line, so the mutation passed silently. Pin it in
  /// the emitted rows module and forbid the `in+flight` form.
  test('the emitted driver pins its segment serialization guarantee', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    expect(
      source,
      contains(
        'Operations on one segment are serialized in this isolate, so a '
        'write never lands on a segment an in-flight compaction has '
        'unlinked.',
      ),
    );
    expect(source, isNot(contains('in+flight')));
  });
}
