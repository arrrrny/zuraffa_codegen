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

  // Issue #1512 mutation survivor: `builtin.or_0` rewrites the escape guard's
  // `||` into `&&`, so an empty remainder or one carrying a separator would no
  // longer be refused. The collection guard rejects `..` before this point, so
  // the branch is unreachable through the public API; pin the emitted guard
  // verbatim and reject the narrowed `&&` form.
  test('the escape guard rejects an empty or separator-bearing remainder', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(
      source,
      contains(
        "    if (remainder.isEmpty || remainder.contains('/')) {\n"
        '      throw ArgumentError.value(\n'
        '        collection,\n'
        "        'collection',\n"
        "        'escapes directoryPath',\n"
        '      );\n'
        '    }',
      ),
      reason: 'the escape guard must keep the disjunctive check',
    );
    expect(
      source,
      isNot(contains("if (remainder.isEmpty && remainder.contains('/'))")),
      reason: 'narrowing the escape guard with `&&` must not pass silently',
    );
  });

  // #403/#2603: the backwards walk's final pending line is decoded strictly
  // (allowMalformed: false; invalid UTF-8 is skipped so _append repairs it),
  // CRLF-stripped, and completeness-checked before visit — not a lenient
  // visitLine. These markers exist only in the strict final block, so a
  // regression to the lenient walk (original master) fails them.
  test('the backwards walk decodes the final line strictly, strips CRLF and '
      'checks completeness (#403/#2603)', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());
    expect(source, contains(r'raw.endsWith("\r")'));
    expect(source, contains('rec.containsKey("key")'));
    expect(
      source,
      contains('rec["erased"] == true && !rec.containsKey("row")'),
    );
    expect(
      source,
      contains('if (complete) visit(stripped, pendingLow, true);'),
    );
    expect(source, contains('so _append repairs (#403)'));
  });
}
