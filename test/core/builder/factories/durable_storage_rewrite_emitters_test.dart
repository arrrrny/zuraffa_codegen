import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory rewrite emitters', () {
    test('emit the append, replay and rewrite path', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('_apply'));
      expect(source, contains('_replay'));
      expect(source, contains('_rewrite'));
    });
  });
}
