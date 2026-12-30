// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
/// The Layer 3 persistence-axis factory (ZCG-011 / issue #104).
///
/// [PersistenceFactory] emits the four persistent `ZfaStoreAdapter<T>`
/// implementations for Layer 3 (`package:zuraffa`):
/// - `lib/src/persistence/in_memory_store_datasource.dart`
/// - `lib/src/persistence/sqlite_store_datasource.dart`
/// - `lib/src/persistence/file_wal_store_datasource.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and routes every persisted payload through the schema-migration (`migrateWire`)
/// and strict boundary (`ZorphyWireMode.strict`) seam defined on
/// `ZorphyEntityDescriptor<T>` and `ZfaStore<T>`.
///
/// The three mechanism-backed adapters persist and hydrate for real (issue
/// #192): `_persist` serializes the entity through `_descriptor.toWire` and
/// hands the wire map to the adapter's [PersistentStoreRows] driver, `load()`
/// reads that driver's rows back and decodes them through the same strict
/// boundary, and `patch` / `delete` keep the backing rows in step. The driver
/// seam is mechanism-neutral, so no adapter depends on a backend package: a
/// a `sqlite3` table wrapper satisfies it, and
/// `lib/src/persistence/persistent_rows.dart` ships a real `dart:io` driver
/// (`FileWalRows`) for the write-ahead-log mechanism.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_rows_seam_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_wal_corruption_emitters.dart';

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

/// The deterministic Layer 3 persistence factory (ZCG-011 / issue #104).
final class PersistenceFactory {
  /// Creates a persistence factory.
  const PersistenceFactory();

  /// Plans the persistence modules in sorted path order.
  ///
  /// The rows seam ([rowsModule]) is planned whenever any mechanism-backed
  /// adapter is asked for — those adapters are the only consumers of it.
  List<FileOperation> emit({
    required String coreVersion,
    List<PersistenceMechanism> mechanisms = PersistenceMechanism.values,
    bool coreTarget = false,
  }) {
    final persistent = mechanisms.any(
      (mechanism) => mechanism != PersistenceMechanism.inMemory,
    );
    final files = <String, String>{
      if (persistent)
        rowsModule: _emitRows(coreVersion, coreTarget: coreTarget),
      // One shared durable adapter implementation: sqlite and file_wal
      // differ only by the wrapper class that names them (issue #1197).
      // Emitted as a root + part (zuraffa_codegen#2598): a single public root
      // that extends a private state/helpers base in the store_internals.dart
      // part — one public class, no base+facade split, no mixin.
      if (persistent)
        ...emitPersistentAdapterFiles(coreVersion, coreTarget: coreTarget),
      for (final mechanism in mechanisms)
        'lib/src/persistence/${_moduleStem(mechanism)}_store_datasource.dart':
            emitAdapter(coreVersion, mechanism, coreTarget: coreTarget),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [mechanism].
  String _moduleStem(PersistenceMechanism mechanism) => switch (mechanism) {
    PersistenceMechanism.inMemory => 'in_memory',
    PersistenceMechanism.sqlite => 'sqlite',
    PersistenceMechanism.fileWal => 'file_wal',
  };

  /// plus the real `dart:io` write-ahead-log driver the `file_wal` mechanism
  /// needs. The seam names no backend package, so a `sqlite3` table wrapper and
  /// the emitted [FileWalRows] driver satisfy it without the emitted facade
  /// depending on either.
  String _emitRows(String coreVersion, {bool coreTarget = false}) {
    final spec = Library((lib) {
      lib.directives.addAll([
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('dart:io'),
        Directive.import('dart:math'),
      ]);
      lib.body.addAll([rowsSeam(), walCorruption(), fileWalRows()]);
    });
    return '${header(coreVersion, coreTarget: coreTarget)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  String header(String coreVersion, {bool coreTarget = false}) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:${coreTarget ? 'zuraffa_core' : 'zuraffa'} | '
      'layer:${coreTarget ? 1 : 3} | source:zuraffa_core@$coreVersion';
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
