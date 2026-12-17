import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory journal emitters', () {
    test('emit the journal, outbox and cursor seams', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('readAll'));
      expect(source, contains('enqueue'));
      expect(source, contains('loadCursor'));
      expect(source, contains('saveCursor'));
    });
  });
}
