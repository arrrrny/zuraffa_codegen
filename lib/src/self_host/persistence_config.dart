/// The Layer 3 persistence-axis config shared by the emitters and the factory
/// (issue #2298).
///
/// [PersistenceMechanism] and the emitted-path constants/helpers the emitters
/// consume live here so the emitters import this module instead of
/// `persistence_factory.dart` — which is what broke the factory <-> emitters
/// import cycle. `PersistenceFactory` re-exports this module for API compat.
library;

import '../core/builder/shared/kernel_barrels.dart';

/// The three persistence mechanisms Layer 3 emits.
///
/// The enum is the **per-backend persistence axis** (zuraffa_codegen#619): a
/// facade states which backends it ships instead of always carrying all four,
/// so a backend that moved out to its own package (the sqlite extraction,
/// `arrrrny/zuraffa_storage#8`) is dropped from the emission by name. The
/// [wireName] is the CLI spelling (`in_memory`, `sqlite`, `file_wal`)
/// and is stable independently of the Dart identifier.
enum PersistenceMechanism {
  /// Reactive in-memory adapter over `ZfaStore<T>`.
  inMemory('in_memory'),

  /// Persistent `sqlite3` table adapter.
  sqlite('sqlite'),

  /// Persistent append-only write-ahead log adapter.
  fileWal('file_wal');

  const PersistenceMechanism(this.wireName);

  /// The CLI name of this backend, e.g. `file_wal`.
  final String wireName;

  /// The mechanism named [name], or `null` when no backend carries it.
  static PersistenceMechanism? fromWireName(String name) {
    for (final mechanism in values) {
      if (mechanism.wireName == name) return mechanism;
    }
    return null;
  }

  /// Parses a comma-separated backend [selection] such as
  /// `in_memory,sqlite,file_wal`.
  ///
  /// An empty name or an unknown backend throws [FormatException] instead of
  /// being dropped: a typo must never quietly narrow the facade to fewer
  /// backends than the caller asked for (the same contract as
  /// `SelfHostAxis.parse`, zuraffa_codegen#201). Duplicates collapse to their
  /// first occurrence.
  static List<PersistenceMechanism> parseSelection(String selection) {
    final selected = <PersistenceMechanism>[];
    for (final raw in selection.split(',')) {
      final name = raw.trim();
      if (name.isEmpty) {
        throw const FormatException('empty persistence backend name');
      }
      final mechanism = fromWireName(name);
      if (mechanism == null) {
        throw FormatException(
          'unknown persistence backend "$name" (expected '
          '${values.map((m) => m.wireName).join(', ')})',
        );
      }
      if (!selected.contains(mechanism)) selected.add(mechanism);
    }
    return selected;
  }
}

const String zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';

/// The kernel-owned file_wal entity-persistence symbols the umbrella exports
/// from dev.72 (zuraffa_core#604). An emitted facade that defines its own
/// copies hides these on its core import, so the local declaration/import keeps
/// the bare names unambiguous.
const List<String> kernelPersistenceSymbols = <String>[
  'FileWalRows',
  'FileWalStoreDataSource',
  'PersistentStoreDataSource',
  'PersistentStoreRows',
  'WalCorruption',
];

/// The symbols to hide on a facade persistence file's core umbrella import.
///
/// Empty before dev.72 (the kernel exports none) and for a core-target emission
/// (the file lives inside the kernel, which owns the names).
List<String> kernelPersistenceHideFor(
  String coreVersion, {
  bool coreTarget = false,
}) => !coreTarget && kernelShipsFileWalPersistence(coreVersion)
    ? kernelPersistenceSymbols
    : const <String>[];
const String zorphyAnnotationUrl =
    'package:zorphy_annotation/zorphy_annotation.dart';

/// Whether a generated file still needs its own `zorphy_annotation` import
/// for kernel [coreVersion]: false once the kernel re-exports the zorphy
/// surface (dev.68+, zuraffa_core#564), where the import would be redundant.
bool zorphyImportRequired(String coreVersion) =>
    !kernelReexportsZorphyAnnotation(coreVersion);

/// The library providing the zorphy entity types for kernel [coreVersion]:
/// `zuraffa_core` on dev.68+ (it re-exports the zorphy surface), else
/// `zorphy_annotation`.
String zorphyUrlForKernel(String coreVersion) =>
    zorphyAnnotationSurfaceUri(coreVersion);

/// The emitted rows module, relative to the emitted package root.
const String rowsModule = 'lib/src/persistence/persistent_rows.dart';

/// The sibling import the persistent adapters use for [rowsModule].
const String rowsImport = 'persistent_rows.dart';

/// The emitted shared durable adapter module, relative to the emitted package
/// root.
const String persistentAdapterModule =
    'lib/src/persistence/persistent_store_adapter.dart';

/// The sibling import a durable adapter uses for [persistentAdapterModule].
const String persistentAdapterImport = 'persistent_store_adapter.dart';

/// The shared persistence-factory surface the emitter extensions attach to
/// (issue #2298).
///
/// [PersistenceFactory] implements it; the emitter extensions are declared on
/// it so they resolve on `PersistenceFactory` receivers without the emitters
/// importing `persistence_factory.dart` — which is what broke the factory
/// <-> emitters import cycle.
abstract interface class PersistenceFactoryTarget {
  /// The file header every emitted persistence library starts with.
  String header(String coreVersion, {bool coreTarget = false});
}
