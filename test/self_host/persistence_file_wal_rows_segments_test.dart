import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for [PersistenceFileWalRowsSegments] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the segment helpers carry the path guard and the backwards walk', () {
    final names = factory.fileWalRows().methods.map((method) => method.name);
    expect(
      names,
      containsAll(<String>['_isLive', '_walkBackwards', '_segment']),
    );
  });

  test('the collection guard rejects separators before resolving a path', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());
    expect(source, contains(r"collection.contains(r'\')"));
    expect(source, contains('escapes directoryPath'));
    expect(source, contains('.normalizePath()'));
  });

  // Issue #1510 mutation survivor: `builtin.arith.sub_0` turned the emitted
  // guard message's `file-name` into `file+name` and the suite stayed green.
  // Pin the whole throw so a renamed message cannot slip through silently.
  test('the collection guard carries the plain file-name message', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());
    expect(
      source,
      contains(
        '      throw ArgumentError.value(\n'
        '        collection,\n'
        "        'collection',\n"
        "        'must be one plain file-name segment',\n"
        '      );',
      ),
      reason: 'the guard must name the one-plain-file-name-segment contract',
    );
    expect(
      source,
      isNot(contains('file+name')),
      reason: 'the builtin.arith.sub_0 mutant must not pass silently',
    );
  });
}
