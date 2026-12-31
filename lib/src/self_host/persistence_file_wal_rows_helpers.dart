part of 'persistence_file_wal_rows_emitters.dart';

extension PersistenceFileWalRowsHelpers on PersistenceFactory {
  /// The `_seedStagingSequence` emitter, extracted from
  /// `fileWalRowsMethods` to keep that module under the
  /// 500-line ceiling.
  Method _seedStagingSequenceMethod() => Method(
    (m) => m
      ..name = '_seedStagingSequence'
      ..static = true
      ..returns = refer('int')
      ..docs.add(
        '/// A random starting point for [_stagingSequence].\n'
        '///\n'
        '/// Isolates of one process share [pid], and a wall-clock seed '
        'lets two\n'
        '/// of them reach the same staging name, so each isolate starts '
        'at a\n'
        '/// random point of the sequence instead.',
      )
      ..body = Code(
        'final random = Random();\n'
        'return random.nextInt(1 << 30) * (1 << 30) +\n'
        '    random.nextInt(1 << 30);',
      ),
  );
}
