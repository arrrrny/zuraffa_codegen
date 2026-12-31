import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';

void main() {
  group('SyncFactoryTarget', () {
    test('SyncFactory implements the shared extension target', () {
      const factory = SyncFactory();
      expect(factory, isA<SyncFactoryTarget>());
    });

    test('the shared config constants are intact', () {
      expect(SyncFactory.reportPath, 'lib/src/sync/zfa_sync_report.dart');
      expect(
        SyncFactory.coordinatorPath,
        'lib/src/sync/zfa_sync_coordinator.dart',
      );
      expect(
        SyncFactory.inMemoryPath,
        'lib/src/sync/in_memory_sync_transport.dart',
      );
      expect(
        SyncFactory.httpJsonPath,
        'lib/src/sync/http_json_sync_transport.dart',
      );
      expect(
        SyncFactory.graphqlPath,
        'lib/src/sync/graphql_sync_transport.dart',
      );
      expect(SyncFactory.httpPackage, 'http');
      expect(SyncFactory.modulePaths, [
        SyncFactory.graphqlPath,
        SyncFactory.httpJsonPath,
        SyncFactory.inMemoryPath,
        SyncFactory.coordinatorPath,
        SyncFactory.reportPath,
      ]);
    });
  });
}
