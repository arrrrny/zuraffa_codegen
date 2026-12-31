/// The `repository` plugin: emits the `<Entity>Repository` persistence contract
/// for each requested entity, and — per the store axes — the store-bound
/// implementation of it plus its DI registration (zuraffa_codegen#231).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/factories/store_binding_factory.dart';
import '../../core/builder/shared/entity_key.dart';
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../../make/type_library_resolver.dart';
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
  ///
  /// [root] is the project directory whose package graph resolves the
  /// entity and principal-key imports (zuraffa_codegen#944). Without it the
  /// emitters keep the package-local relative imports they have always
  /// written.
  RepositoryPlugin({
    required this.entities,
    this.store = false,
    this.persistence,
    this.sync = false,
    this.key = const EntityKey.scalar(),
    this.root,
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

  /// The project root whose package graph the imports resolve through, or
  /// `null` when no graph is available.
  final String? root;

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
    final rootPackage = GenerationContext.packageNameOf(context.pubspec);
    final coreVersion = context.lockedCoreVersion;
    final imports = await _importsByEntity();
    final operations = <FileOperation>[
      for (final entity in entities)
        ..._operations(
          entity,
          mechanism,
          storeBound,
          imports[entity] ?? _EntityImports.unresolved(entity),
          rootPackage,
          coreVersion,
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The operations one entity contributes, in commit order.
  Iterable<FileOperation> _operations(
    String entity,
    StorePersistence? mechanism,
    bool storeBound,
    _EntityImports imports,
    String? rootPackage,
    String? coreVersion,
  ) sync* {
    final path = snakeCase(entity);
    // The default entity package URI: the package-local relative fallback is
    // only valid for this exact location (zuraffa_codegen#2164).
    final defaultEntityUri = rootPackage == null
        ? null
        : 'package:$rootPackage/src/domain/entities/$path/$path.dart';
    yield generatedFile(
      path: 'lib/src/domain/repositories/${path}_repository.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            Directive.import(
              imports.entityDirective(
                '../entities/$path/$path.dart',
                defaultPackageUri: defaultEntityUri,
              ),
            ),
            ..._directives(imports.keyTypeDirectives()),
          ])
          ..body.add(
            RepositoryFactory.repositoryInterface(
              entity,
              key: key,
              coreVersion: coreVersion,
            ),
          ),
      ),
      coreVersion: coreVersion,
    );
    if (!storeBound) return;
    yield generatedFile(
      path: _dataSourcePath(path),
      spec: Library(
        (b) => b
          ..directives.addAll([
            Directive.import('dart:async'),
            Directive.import(SpecUrls.zuraffaCore),
            Directive.import(
              imports.entityDirective(
                '../../domain/entities/$path/$path.dart',
                defaultPackageUri: defaultEntityUri,
              ),
            ),
            Directive.import(
              '../../domain/repositories/${path}_repository.dart',
            ),
            ..._directives(imports.keyTypeDirectives()),
          ])
          ..body.add(
            const StoreBindingFactory().dataSource(
              entity,
              sync: sync,
              key: key,
              coreVersion: coreVersion,
            ),
          ),
      ),
      coreVersion: coreVersion,
    );
    if (sync) {
      yield generatedFile(
        path: 'lib/src/sync/${path}_outbox_codec.dart',
        spec: Library(
          (b) => b
            ..directives.addAll([
              if (!kernelReexportsZorphyAnnotation(coreVersion))
                Directive.import(SpecUrls.zorphyAnnotation),
              Directive.import(SpecUrls.zuraffaCore),
              Directive.import(
                imports.entityDirective(
                  '../domain/entities/$path/$path.dart',
                  defaultPackageUri: defaultEntityUri,
                ),
              ),
              ..._directives(imports.keyTypeDirectives()),
            ])
            ..body.add(const StoreBindingFactory().outboxCodec(entity, key)),
        ),
        coreVersion: coreVersion,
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
            Directive.import(
              imports.entityDirective(
                '../domain/entities/$path/$path.dart',
                defaultPackageUri: defaultEntityUri,
              ),
            ),
            if (sync) Directive.import('../sync/${path}_outbox_codec.dart'),
            // The registration names the key type only on the sync axis.
            if (sync) ..._directives(imports.keyTypeDirectives()),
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
      coreVersion: coreVersion,
    );
  }

  /// One import directive per URI, in the given (sorted) order.
  static Iterable<Directive> _directives(List<String> uris) => [
    for (final uri in uris) Directive.import(uri),
  ];

  /// Resolves each entity's referenced names through the app's package graph.
  ///
  /// The entity, its generated patch (and key record), and every type the
  /// principal key names are what the emitted files reference; resolving them
  /// together means a dependency-hosted entity gets its owning package import
  /// instead of a path under the app's own `lib/` (zuraffa_codegen#944).
  Future<Map<String, _EntityImports>> _importsByEntity() async {
    final projectRoot = root;
    if (projectRoot == null) {
      return {
        for (final entity in entities)
          entity: _EntityImports.unresolved(entity),
      };
    }
    final keyTypeNames = _typeIdentifiers(key.type);
    final requested = <String>{
      for (final entity in entities) ...[
        entity,
        '${entity}Patch',
        if (key.composite) '${entity}Key',
        ...keyTypeNames,
      ],
    };
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve(requested);
    for (final entry in resolution.ambiguous.entries) {
      throw ZfaMisuseError(
        '"${entry.key}" is declared by ${entry.value.length} libraries in '
        'the app package graph: ${entry.value.join(', ')}',
        fixHint:
            'keep one declaration of "${entry.key}" reachable from the app, '
            'or alias the import you mean',
      );
    }
    return {
      for (final entity in entities)
        entity: _EntityImports(
          entity: entity,
          imports: resolution.imports,
          keyTypeNames: keyTypeNames,
        ),
    };
  }

  static final RegExp _typeName = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');

  /// The type identifiers [type] names (`ZfaMoney?`, `Map<String, Money>`).
  static Set<String> _typeIdentifiers(String type) => {
    for (final match in _typeName.allMatches(type))
      if (_isTypeName(match.group(0)!)) match.group(0)!,
  };

  /// Whether [name] is a type identifier: Dart type names are capitalized,
  /// so `int`, `bool` and `dynamic` never enter the resolution request.
  static bool _isTypeName(String name) {
    final code = name.codeUnitAt(0);
    return code >= 0x41 && code <= 0x5A;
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

/// The import URIs one entity's emitted files need, resolved through the app's
/// package graph (zuraffa_codegen#944).
///
/// A type a dependency package declares resolves to that package's URI. A type
/// the app's own package declares keeps the package-local relative import the
/// emitters have always written — but ONLY when it sits at the default
/// `src/domain/entities/<path>/<path>.dart` location. An entity at a
/// caller-chosen path keeps its resolved package URI; falling back to the
/// default relative path there would emit an import that does not exist
/// (zuraffa_codegen#2164).
final class _EntityImports {
  /// Creates the imports for [entity] from the graph [imports] and the type
  /// names its principal key references.
  const _EntityImports({
    required this.entity,
    required this.imports,
    required this.keyTypeNames,
  });

  /// The imports when no package graph was available: every directive keeps
  /// its package-local relative form.
  const _EntityImports.unresolved(this.entity)
    : imports = const <String, String>{},
      keyTypeNames = const <String>{};

  /// The entity type this slice is emitted for.
  final String entity;

  /// Type name -> the import URI whose library declares it.
  final Map<String, String> imports;

  /// The type names the principal key's Dart type references.
  final Set<String> keyTypeNames;

  /// The entity import for a library that would otherwise write [local],
  /// falling back to [local] only when the resolved URI is [defaultPackageUri]
  /// — the entity's default `src/domain/entities/<path>/<path>.dart` location.
  ///
  /// A custom-path entity inside the app package, or a dependency-hosted one,
  /// keeps its resolved package URI; emitting the default relative path there
  /// would name a library that does not exist (zuraffa_codegen#2164).
  String entityDirective(String local, {required String? defaultPackageUri}) {
    final uri = imports[entity];
    if (uri == null) return local;
    if (defaultPackageUri != null && uri == defaultPackageUri) return local;
    return uri;
  }

  /// The extra imports the principal-key type needs in a library.
  ///
  /// The entity's own library already carries `<Entity>Key` and the generated
  /// patch, so a URI equal to the entity's is skipped.
  List<String> keyTypeDirectives() {
    final entityUri = imports[entity];
    final uris = <String>{
      for (final name in keyTypeNames)
        if (imports[name] case final uri? when uri != entityUri) uri,
    };
    return uris.toList()..sort();
  }
}
