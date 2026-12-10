/// The `repository` plugin: emits the `<Entity>Repository` persistence contract
/// for each requested entity, and — per the store axes — the store-bound
/// implementation of it plus its DI registration (zuraffa_codegen#231).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/factories/store_binding_factory.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits abstract repository contracts and their store bindings.
class RepositoryPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for the given entity [entities] (type names).
  ///
  /// [store] emits the store-bound `<Entity>Repository` implementation,
  /// [persistence] additionally emits the DI registration that binds the
  /// descriptor and resolves the generated adapter, and [sync] wraps every
  /// write through the outbox. Naming a [persistence] implies [store]: the
  /// registration's whole job is binding the store-bound data source.
  RepositoryPlugin({
    required this.entities,
    this.store = false,
    this.persistence,
    this.sync = false,
  });

  /// The entity type names to emit repositories for.
  final List<String> entities;

  /// Whether to emit the store-bound data source.
  final bool store;

  /// The persistence mechanism the DI registration resolves, if any.
  final StorePersistence? persistence;

  /// Whether writes enqueue their delta through the outbox.
  final bool sync;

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
    yield FileOperation.create(
      path: 'lib/src/domain/repositories/${path}_repository.dart',
      content: CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.add(Directive.import('../entities/$path/$path.dart'))
            ..body.add(RepositoryFactory.repositoryInterface(entity)),
        ),
      ),
    );
    if (!storeBound) return;
    yield FileOperation.create(
      path: _dataSourcePath(path),
      content: CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.addAll([
              Directive.import('dart:async'),
              Directive.import(SpecUrls.zuraffaCore),
              Directive.import('../../domain/entities/$path/$path.dart'),
              Directive.import(
                '../../domain/repositories/${path}_repository.dart',
              ),
            ])
            ..body.add(StoreBindingFactory.dataSource(entity, sync: sync)),
        ),
      ),
    );
    if (mechanism == null) return;
    yield FileOperation.create(
      path: 'lib/src/di/${path}_registration.dart',
      content: CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.addAll([
              Directive.import(
                SpecUrls.zuraffa,
                show: ['ZfaContainer', ..._facadeShows(mechanism, sync)],
              ),
              Directive.import('../domain/entities/$path/$path.dart'),
              Directive.import(_dataSourceImport(path)),
            ])
            ..body.add(
              StoreBindingFactory.registration(entity, mechanism, sync: sync),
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
    if (sync) 'ZfaSyncOutbox',
  ];

  String _dataSourcePath(String path) =>
      'lib/src/data/datasources/store_${path}_data_source.dart';

  String _dataSourceImport(String path) =>
      '../data/datasources/store_${path}_data_source.dart';
}
