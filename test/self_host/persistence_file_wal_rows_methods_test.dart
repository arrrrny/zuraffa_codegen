import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for [PersistenceFileWalRowsMethods] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test(
    'the rows driver carries its fold, append, read and compaction methods',
    () {
      final rows = factory.fileWalRows();
      final names = rows.methods.map((method) => method.name).toList();

      expect(names, contains('rows'));
      expect(names, contains('put'));
      expect(names, contains('erase'));
      expect(names, contains('compact'));
      expect(names, contains('_segment'));
    },
  );

  /// Every survivor the secondary mutation sweep filed for this part
  /// (`mutation-scope-di-bootstrap.xml`) is pinned here by its exact
  /// emitted fragment.
  test('the rows driver pins its WAL line accounting and warnings', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());
    int occurrences(String needle) =>
        RegExp(RegExp.escape(needle)).allMatches(source).length;

    expect(source, contains('(a read-only directory, a failed swap)'));
    // Two folds emit these lines; each occurrence must stay intact.
    expect(occurrences('lineNumber: index + 1,'), 2);
    expect(occurrences('tornTail: index == lines.length - 1,'), 2);
  });

  test('the fold documents its lenient decode of malformed UTF-8', () {
    final fold = factory.fileWalRows().methods.singleWhere(
      (method) => method.name == '_fold',
    );

    expect(
      fold.docs.join('\n'),
      contains(
        'bytes that are not valid UTF-8 reach the same fold as any other '
        'bad line instead of throwing a decode error past it.',
      ),
    );
  });
}
