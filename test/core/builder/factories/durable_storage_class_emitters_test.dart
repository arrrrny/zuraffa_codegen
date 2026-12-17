import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory class emitters', () {
    test('emit the storage class with its fields and close seam', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('class JsonlDurableStorage'));
      expect(source, contains('_tasks'));
      expect(source, contains('Future<void> close'));
    });
  });
}
