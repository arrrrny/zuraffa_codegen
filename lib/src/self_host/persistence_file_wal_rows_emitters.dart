/// The `FileWalRows` driver emitter (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
part 'persistence_file_wal_rows_methods.dart';

extension PersistenceFileWalRowsEmitters on PersistenceFactory {
  /// The real `dart:io` rows driver: one append-only segment per collection,
  /// one JSON record per line, last record wins, `erased` records are
  /// tombstones, a torn tail is reported as [WalCorruption] (and repaired by
  /// the next write), and a segment that outgrows its threshold compacts back
  /// to its live rows.
  Class fileWalRows() => Class(
    (b) => b
      ..name = 'FileWalRows'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('PersistentStoreRows'))
      ..docs.add(
        '/// An append-only, `dart:io`-backed [PersistentStoreRows].\n'
        '///\n'
        '/// Each collection lives in its own `<collection>.wal` segment under '
        '[directoryPath]; every write appends one JSON record, so a replay is '
        'the fold of that log — last record per key wins, an `erased` record '
        'removes the key. The directory is created on the first write.\n'
        '///\n'
        '/// The key is persisted as its JSON value, not as text: `1` and '
        "`'1'` are distinct principal keys to [ZfaStore], so flattening them "
        'through `toString()` would silently collapse two rows into one. A key '
        '`jsonEncode` cannot represent is rejected by the write rather than '
        'flattened.\n'
        '///\n'
        '/// The log is append-only between compactions: a segment grows with '
        'the number of writes, not the number of live rows, so [rows] '
        'compacts it automatically once it outgrows [_compactThresholdBytes] '
        'and carries dead records, and [compact] forces the same rewrite.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'directoryPath'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_compactThresholdBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('64 * 1024'),
        ),
        Field(
          (f) => f
            ..name = '_chunkBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('4096'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'directoryPath'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll(fileWalRowsMethods()),
  );
}
