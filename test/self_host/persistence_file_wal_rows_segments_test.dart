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
}
