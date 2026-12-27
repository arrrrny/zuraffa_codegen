import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory container emitters', () {
    test('emit the ordered journal view and checkpoint key helper', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('_journalOrdered'));
      expect(source, contains('_checkpointKey'));
      expect(source, contains('client.close().ignore();'));
      // #1964: the emitted `_acquireOwner` must drain an accepted probe
      // socket before closing it, or the VM never exits after a refused
      // concurrent open. Order matters — close() before drain() still hangs.
      expect(source, contains('client.drain<void>().ignore();'));
      final drainIndex = source.indexOf('client.drain<void>().ignore();');
      final closeIndex = source.indexOf('client.close().ignore();');
      expect(drainIndex, greaterThan(0));
      expect(closeIndex, greaterThan(drainIndex));
    });
  });
}
