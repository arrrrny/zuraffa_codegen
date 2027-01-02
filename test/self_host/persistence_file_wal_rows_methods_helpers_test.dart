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
        '_canonicalJson',
        '_seedStagingSequence',
      ]),
    );
    // ...and the head entries stay in the parent.
    expect(names, containsAll(<String>['_fold', '_serialized']));
  });

  test('the emitted _canonicalJson sorts keys by jsonEncode(key) and falls back '
      'through JSON for custom values (#2691/#2667)', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    // The canonical slot is _canonicalJson, not the old _canonicalKeySlot.
    expect(source, contains('String _canonicalJson(Object? value)'));
    expect(source, isNot(contains('_canonicalKeySlot')));

    // Map keys are sorted and encoded with jsonEncode(key) — NOT stringified
    // with .toString() (that dropped the Enum/DateTime/custom normalization).
    expect(source, contains('jsonEncode(a.key).compareTo(jsonEncode(b.key))'));
    expect(
      source,
      contains('jsonEncode(entry.key) + ":" + _canonicalJson(entry.value)'),
    );
    expect(source, isNot(contains('jsonEncode(entry.key.toString())')));

    // Enum/DateTime keep their canonical form; unknown types fall back through
    // JSON so a custom key written under the canonical slot is still found.
    expect(source, contains('return jsonEncode(value.name);'));
    expect(source, contains('return jsonEncode(value.toIso8601String());'));
    expect(
      source,
      contains('return _canonicalJson(jsonDecode(jsonEncode(value)));'),
    );
  });
}
