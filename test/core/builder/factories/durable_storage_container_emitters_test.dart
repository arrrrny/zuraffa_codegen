import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory container emitters', () {
    test('emit the ordered journal view and checkpoint key helper', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('_journalOrdered'));
      expect(source, contains('_checkpointKey'));
      expect(source, contains('unawaited(client.close());'));
    });
  });
}
