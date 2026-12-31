import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';

void main() {
  group('PersistenceMechanism', () {
    test('fromWireName resolves the wire names and rejects unknown', () {
      expect(
        PersistenceMechanism.fromWireName('in_memory'),
        PersistenceMechanism.inMemory,
      );
      expect(
        PersistenceMechanism.fromWireName('sqlite'),
        PersistenceMechanism.sqlite,
      );
      expect(
        PersistenceMechanism.fromWireName('file_wal'),
        PersistenceMechanism.fileWal,
      );
      expect(PersistenceMechanism.fromWireName('bogus'), isNull);
    });

    test('parseSelection accepts, rejects, and deduplicates', () {
      expect(PersistenceMechanism.parseSelection('in_memory,sqlite'), [
        PersistenceMechanism.inMemory,
        PersistenceMechanism.sqlite,
      ]);
      // Duplicates collapse to their first occurrence.
      expect(PersistenceMechanism.parseSelection('sqlite,sqlite'), [
        PersistenceMechanism.sqlite,
      ]);
      expect(
        () => PersistenceMechanism.parseSelection(''),
        throwsFormatException,
      );
      expect(
        () => PersistenceMechanism.parseSelection('bogus'),
        throwsFormatException,
      );
    });
  });

  group('emitted-path constants', () {
    test('paths and imports are stable', () {
      expect(rowsModule, 'lib/src/persistence/persistent_rows.dart');
      expect(rowsImport, 'persistent_rows.dart');
      expect(
        persistentAdapterModule,
        'lib/src/persistence/persistent_store_adapter.dart',
      );
      expect(persistentAdapterImport, 'persistent_store_adapter.dart');
      expect(zuraffaCoreUrl, 'package:zuraffa_core/zuraffa_core.dart');
      expect(
        zorphyAnnotationUrl,
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
      expect(kernelPersistenceSymbols, [
        'FileWalRows',
        'FileWalStoreDataSource',
        'PersistentStoreDataSource',
        'PersistentStoreRows',
        'WalCorruption',
      ]);
    });
  });

  group('version-dependent helpers', () {
    test('old core keeps its own zorphy import and hides nothing', () {
      expect(kernelPersistenceHideFor('8.0.0-dev.21'), isEmpty);
      expect(zorphyImportRequired('8.0.0-dev.21'), isTrue);
      expect(
        zorphyUrlForKernel('8.0.0-dev.21'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
    });

    test('dev.72+ kernel re-exports and ships file_wal persistence', () {
      expect(
        kernelPersistenceHideFor('8.0.0-dev.72'),
        kernelPersistenceSymbols,
      );
      expect(zorphyImportRequired('8.0.0-dev.72'), isFalse);
      expect(
        zorphyUrlForKernel('8.0.0-dev.72'),
        'package:zuraffa_core/zuraffa_core.dart',
      );
    });
  });
}
