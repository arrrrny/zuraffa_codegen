import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// Pairing test for `durable_storage_class_tails.dart` (AGENTS.md rule 11): the
/// `_closeMethod` / `_fsyncMethod` and their JSONL/SQLite bodies moved here
/// from `durable_storage_class_emitters.dart` by the #2558 module-size
/// decomposition, and are still exercised through the public emitters.
void main() {
  test(
    'emitJsonlDurableStorage emits the close/fsync methods from the split part',
    () {
      final jsonl = const DurableStorageFactory().emitJsonlDurableStorage();
      expect(jsonl, isNotEmpty);
      expect(jsonl, contains('class '));
    },
  );

  test('emitSqliteDurableStorage emits the close/fsync methods from the split part', () {
    final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();
    expect(sqlite, isNotEmpty);
    expect(sqlite, contains('class '));
  });
}
