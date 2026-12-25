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

  test('the resolved-path guard keeps the directory separator check', () {
    // Issue #1511 mutation survivor (builtin.arith.div_0): rewriting the
    // emitted guard's `/` separator to `*` left the suite green because
    // nothing asserted the remainder check. Pin the emitted guard verbatim
    // and forbid the mutated form.
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(
      source,
      contains(
        '    final remainder = segment.path.startsWith(root.path)\n'
        '        ? segment.path.substring(root.path.length)\n'
        "        : '';\n"
        "    if (remainder.isEmpty || remainder.contains('/')) {\n",
      ),
      reason:
          'a resolved segment leaving the directory is rejected by its '
          'path separator',
    );
    expect(
      source,
      isNot(contains("remainder.contains('*')")),
      reason: 'the guard must test the path separator, not a wildcard',
    );
  });
}
