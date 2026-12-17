import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory task emitters', () {
    test('emit the task storage methods and the lease acquire', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('upsertTask'));
      expect(source, contains('loadTask'));
      expect(source, contains('renewLease'));
    });
  });
}
