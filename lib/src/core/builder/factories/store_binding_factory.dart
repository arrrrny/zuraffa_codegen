/// Builds the store-binding specs: the `<Entity>Repository` implementation that
/// answers through a `ZfaStoreAdapter<T>`, and the DI registration that binds
/// the entity's descriptor and resolves the generated persistence adapter
/// (zuraffa_codegen#231).
///
/// The gap this closes: `zfa make` emitted a repository *contract* and nothing
/// that bound it to the v8 store, so every consumer app hand-wrote the glue
/// between "I declared an entity" and "its data lives in a `ZfaStore`, is
/// persisted by a generated adapter, and syncs through the outbox".
///
/// Three axes, each independent:
///
///  * the data source takes `ZfaStoreAdapter<T>` — never a concrete datasource,
///    so `ZFA005` stays satisfied and the app chooses the mechanism;
///  * `ZfaStoreAdapter<T>` carries `read` / `readAll` / `decode` / `upsert` /
///    `patch` / `compareAndSet` / `delete`. `query` / `watch` / `load` are the
///    *generated adapter's* extras (`SqliteStoreDataSource`,
///    `FileWalStoreDataSource`), so the registration unit calls `load()` on
///    the concrete adapter it constructs while the data source answers `query`
///    from the store-bound `ZfaQuery` it is handed;
///  * every write reports through `Result`, and a missing row is
///    `AppFailure.notFound(code: 'store.missing')` — never a throw.
library;

import 'package:code_builder/code_builder.dart';

import '../shared/entity_key.dart';
import '../shared/zfa_references.dart';

part 'store_binding_data_source_emitter.dart';
part 'store_binding_registration_emitters.dart';
part 'store_binding_read_emitters.dart';
part 'store_binding_write_emitters.dart';

/// The persistence mechanism a `--persistence=<name>` axis selects.
///
/// The names are the flag's values, and each one names a store adapter the
/// emitted `zuraffa` facade exports (ZCG-011), so the registration resolves a
/// real class rather than a name this generator invented.
enum StorePersistence {
  /// `SqliteStoreDataSource<T>` — durable rows behind the sqlite driver.
  sqlite('SqliteStoreDataSource', requiresRows: true),

  /// `FileWalStoreDataSource<T>` — durable rows behind the append-only WAL.
  fileWal('FileWalStoreDataSource', requiresRows: true),

  /// `InMemoryStoreDataSource<T>` — reactive, process-lifetime only.
  inMemory('InMemoryStoreDataSource', requiresRows: false);

  const StorePersistence(this.adapterClassName, {required this.requiresRows});

  /// The adapter class the registration constructs.
  final String adapterClassName;

  /// Whether the adapter needs a `PersistentStoreRows` driver.
  ///
  /// The two durable mechanisms read and write wire maps through the seam; the
  /// in-memory one keeps them in its store and has nothing to persist.
  final bool requiresRows;

  /// Parses a `--persistence=<name>` value.
  ///
  /// An unknown name is a `FormatException` — the CLI maps it onto a usage
  /// error — never a silently defaulted mechanism: a wrong persistence choice
  /// is a data-loss bug, not a cosmetic default.
  static StorePersistence parse(String value) {
    for (final mechanism in values) {
      if (mechanism.name == value) return mechanism;
    }
    throw FormatException(
      'unknown persistence "$value" (expected '
      '${values.map((mechanism) => mechanism.name).join(', ')})',
    );
  }
}

/// Builds the store-bound data source and its DI registration.
final class StoreBindingFactory {
  /// Creates the factory; every emitter is a member extension.
  const StoreBindingFactory();
}
