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
///
/// The `PersistenceMechanism` axis and the emitted-path constants/helpers the
/// emitters share live in `persistence_config.dart`, which this factory
/// re-exports; the emitters import that module instead of this file (issue
/// #2298, no import cycle).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_rows_seam_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_wal_corruption_emitters.dart';

import 'persistence_config.dart';

export 'persistence_config.dart';

/// The deterministic Layer 3 persistence factory (ZCG-011 / issue #104).
final class PersistenceFactory implements PersistenceFactoryTarget {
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

  @override
  String header(String coreVersion, {bool coreTarget = false}) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:${coreTarget ? 'zuraffa_core' : 'zuraffa'} | '
      'layer:${coreTarget ? 1 : 3} | source:zuraffa_core@$coreVersion';
}
