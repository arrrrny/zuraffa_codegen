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
}
