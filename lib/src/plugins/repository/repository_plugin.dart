/// The `repository` plugin: emits the `<Entity>Repository` persistence contract
/// for each requested entity, and — per the store axes — the store-bound
/// implementation of it plus its DI registration (zuraffa_codegen#231).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/factories/store_binding_factory.dart';
import '../../core/builder/shared/entity_key.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';

/// Emits abstract repository contracts and their store bindings.
class RepositoryPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for the given entity [entities] (type names).
  ///
  /// [store] emits the store-bound `<Entity>Repository` implementation,
  /// [persistence] additionally emits the DI registration that binds the
  /// descriptor and keeps the generated adapter on the container, and [sync]
  /// wraps every write through the outbox. Naming a [persistence] implies
  /// [store]: the registration reuses the adapter the store-bound data source
  /// is built over.
  RepositoryPlugin({
    required this.entities,
    this.store = false,
    this.persistence,
    this.sync = false,
    this.key = const EntityKey.scalar(),
  });

  /// The entity type names to emit repositories for.
  final List<String> entities;

  /// Whether to emit the store-bound data source.
  final bool store;

  /// The persistence mechanism the DI registration resolves, if any.
  final StorePersistence? persistence;

  /// Whether writes enqueue their delta through the outbox.
  final bool sync;

  /// The Dart type of the entity's principal key.
  ///
  /// The repository addresses one row by this key, and the outbox is generic
  /// over the entity AND it, so this is what narrows
  /// `ZfaSyncOutbox<Entity, Object>` to the real key and lets the generated
  /// `<Entity>OutboxCodec` implement `ZfaOutboxCodec<Entity, K>`.
  final EntityKey key;

  @override
  String get id => 'repository';

  @override
  String get name => 'Repository Plugin';

  @override
  Set<Capability> get provides => {Capability.repository};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final mechanism = persistence;
    final storeBound = store || mechanism != null;
    final operations = <FileOperation>[
      for (final entity in entities)
        ..._operations(entity, mechanism, storeBound),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The operations one entity contributes, in commit order.
  Iterable<FileOperation> _operations(
    String entity,
    StorePersistence? mechanism,
    bool storeBound,
  ) sync* {
    final path = snakeCase(entity);
    yield generatedFile(
      path: 'lib/src/domain/repositories/${path}_repository.dart',
      spec: Library(
        (b) => b
          ..directives.add(Directive.import('../entities/$path/$path.dart'))
          ..body.add(RepositoryFactory.repositoryInterface(entity, key: key)),
      ),
    );
    if (!storeBound) return;
    yield generatedFile(
      path: _dataSourcePath(path),
      spec: Library(
        (b) => b
          ..directives.addAll([
            Directive.import('dart:async'),
            Directive.import(SpecUrls.zuraffaCore),
            Directive.import('../../domain/entities/$path/$path.dart'),
            Directive.import(
              '../../domain/repositories/${path}_repository.dart',
            ),
          ])
          ..body.add(
            const StoreBindingFactory().dataSource(
              entity,
              sync: sync,
              key: key,
            ),
          ),
      ),
    );
    if (sync) {
      yield generatedFile(
        path: 'lib/src/sync/${path}_outbox_codec.dart',
        spec: Library(
          (b) => b
            ..directives.addAll([
              Directive.import(SpecUrls.zorphyAnnotation),
              Directive.import(SpecUrls.zuraffaCore),
              Directive.import('../domain/entities/$path/$path.dart'),
            ])
            ..body.add(const StoreBindingFactory().outboxCodec(entity, key)),
        ),
      );
    }
    if (mechanism == null) return;
    yield generatedFile(
      path: 'lib/src/di/${path}_registration.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            Directive.import(
              SpecUrls.zuraffa,
              show: ['ZfaContainer', ..._facadeShows(mechanism, sync)],
            ),
            Directive.import('../domain/entities/$path/$path.dart'),
            if (sync) Directive.import('../sync/${path}_outbox_codec.dart'),
          ])
          ..body.add(
            const StoreBindingFactory().registration(
              entity,
              mechanism,
              sync: sync,
              key: key,
            ),
          ),
      ),
    );
  }

  /// The `package:zuraffa` symbols the registration reaches besides
  /// `ZfaContainer`: the mechanism's adapter, the rows driver a durable one
  /// needs, and the outbox when the sync axis is on.
  ///
  /// `show` is what keeps the import unambiguous: `package:zuraffa` also
  /// re-exports `Result`, `AppFailure` and the store types the data source file
  /// imports from `zuraffa_core`, and an unprefixed import of both would make
  /// every one of those names ambiguous.
  List<String> _facadeShows(StorePersistence mechanism, bool sync) => [
    mechanism.adapterClassName,
    if (mechanism.requiresRows) 'PersistentStoreRows',
    // The hydration failure is folded through the kernel's `Result`, and the
    // registration returns it to the caller instead of throwing.
    if (mechanism.requiresRows) ...['Result', 'AppFailure'],
    if (sync) 'ZfaSyncOutbox',
  ];

  String _dataSourcePath(String path) =>
      'lib/src/data/datasources/store_${path}_data_source.dart';
}
