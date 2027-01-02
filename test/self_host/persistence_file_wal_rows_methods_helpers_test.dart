import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for `persistence_file_wal_rows_methods_helpers.dart`
/// (AGENTS.md rule 11): the tail of the `PersistenceFileWalRowsMethods`
/// extension — the `_writeLatest` / `_canonicalKeySlot` /
/// `_seedStagingSequence` list entries — moved here from
/// `persistence_file_wal_rows_methods.dart` by the #2558 module-size
/// decomposition as the `_lateWalMethods` list, spread back into
/// `fileWalRowsMethods`. Exercised through the public
/// `PersistenceFileWalRowsEmitters.fileWalRows()` and the emitted rows module.
void main() {
  const factory = PersistenceFactory();

  test('fileWalRowsMethods includes the helper-spread tail entries', () {
    final names = factory.fileWalRowsMethods().map((m) => m.name).toSet();
    // The three tail entries live in the helper's _lateWalMethods, spread in.
    expect(
      names,
      containsAll(<String>[
        '_writeLatest',
        '_canonicalKeySlot',
        '_seedStagingSequence',
      ]),
    );
    // ...and the head entries stay in the parent.
    expect(names, containsAll(<String>['_fold', '_serialized']));
  });

  test('the emitted rows module carries the helper-generated WAL fold', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    expect(source, contains('_canonicalKeySlot'));
    expect(source, contains('Rewrites [segment] as [latest] alone'));
    expect(source, contains('A random starting point for [_stagingSequence]'));
  });

  test('#2667: the emitted _canonicalKeySlot fallback round-trips custom keys through canonical JSON', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    // The fallback must re-canonicalize a JSON-encodable custom key so put
    // and erase resolve the same slot (finding #383). A plain jsonEncode
    // fallback regresses #2667 by dropping the canonicalization.
    expect(source, contains('String _canonicalJson('));
    expect(source, contains('_canonicalJson(jsonDecode(jsonEncode(key)))'));
    expect(source, isNot(contains('return jsonEncode(key);')));
  });
}
