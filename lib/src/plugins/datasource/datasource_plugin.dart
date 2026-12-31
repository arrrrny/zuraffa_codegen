/// The `datasource` plugin: emits a concrete `<Mechanism><Entity>DataSource`
/// implementation of the repository contract for each requested pairing.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/shared/emitter_imports.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';

/// One data source to emit: an entity type and the mechanism that implements it.
class DataSourceSpec {
  /// The entity type name.
  final String entityType;

  /// The mechanism (`Remote`, `Local`, `InMemory`).
  final String mechanism;

  /// Creates a data-source spec.
  const DataSourceSpec({required this.entityType, required this.mechanism});
}

/// Emits concrete data-source implementations.
class DataSourcePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [dataSources].
  DataSourcePlugin({required this.dataSources});

  /// The data sources to emit.
  final List<DataSourceSpec> dataSources;

  @override
  String get id => 'datasource';

  @override
  String get name => 'DataSource Plugin';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.repository};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final coreVersion = context.lockedCoreVersion;
    // The project root lets the emitter resolve the app-defined types its
    // classes name (zuraffa_codegen#2476). An unrooted filesystem (unit/in-memory
    // contexts) has none, so the emission keeps its historical bare-class form.
    final root = context.fileSystem.projectRoot;
    final packageName = root == null
        ? null
        : GenerationContext.packageNameOf(context.pubspec);
    final useImports = root != null && packageName != null;
    final imports = useImports
        ? await resolveEmitterImports(
            root: root,
            packageName: packageName,
            emittingDirRelativeToLib: _dataSourceDir,
            typeNames: _referencedTypes(dataSources),
            conventionalRelativeFiles: _conventional(dataSources),
          )
        : const <String, String>{};
    final operations = <FileOperation>[
      for (final spec in dataSources)
        generatedFile(
          path: _path(spec),
          spec: useImports
              ? _dataSourceLibraryWithResolvedImports(spec, imports)
              : _dataSourceLibrary(spec),
          coreVersion: coreVersion,
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The emitted file as a library with resolved imports merged in.
  Library _dataSourceLibraryWithResolvedImports(
    DataSourceSpec spec,
    Map<String, String> imports,
  ) {
    final directives = <Directive>[
      Directive.import(SpecUrls.zuraffaCore),
      Directive.import('dart:async'),
      for (final name in _referencedTypesFor(spec))
        Directive.import(imports[name]!),
    ];
    return Library(
      (b) => b
        ..directives.addAll(directives)
        ..body.add(
          RepositoryFactory.dataSource(spec.entityType, spec.mechanism),
        ),
    );
  }

  /// The emitted file as a whole library: the data source class plus the
  /// imports its bodies reference — the consumer's entity and repository
  /// siblings (reached relatively, as the sqlite emitter does), the consumer's
  /// `<Mechanism>Backend` (`lib/src/data/backends/<mechanism>_backend.dart`,
  /// reached relatively as `../backends/…`), and the kernel barrel that owns
  /// `Result`/`AppFailure`/the context and query types and the zorphy boundary
  /// surface. Emitting a bare `Class` left the file with no imports, so it did
  /// not compile on its own and failed ZFA015 (#2152); omitting the backend
  /// left the generated file naming `<Mechanism>Backend` with no import, so it
  /// still did not compile standalone (review of #2380).
  Library _dataSourceLibrary(DataSourceSpec spec) {
    final entity = snakeCase(spec.entityType);
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import('../../domain/entities/$entity/$entity.dart'),
          Directive.import(
            '../../domain/repositories/${entity}_repository.dart',
          ),
          // The app-authored backend seam (`<Mechanism>Backend`) is imported by
          // its conventional relative location so the emitted file compiles
          // standalone (review of #2380). The factory's bare reference carries
          // no URI, so the allocator cannot infer this import.
          Directive.import(
            '../backends/${snakeCase('${spec.mechanism}Backend')}.dart',
          ),
          Directive.import(SpecUrls.zuraffaCore),
        ])
        ..body.add(
          RepositoryFactory.dataSource(spec.entityType, spec.mechanism),
        ),
    );
  }

  /// The lib-relative directory the data sources emit to.
  static const _dataSourceDir = 'src/data/datasources';

  /// The file one data source emits to.
  static String _path(DataSourceSpec spec) =>
      'lib/src/data/datasources/'
      '${snakeCase('${spec.mechanism}${spec.entityType}DataSource')}.dart';

  /// The app-defined types one data source references: the entity, its
  /// repository contract and the injected driver backend.
  static List<String> _referencedTypesFor(DataSourceSpec spec) => [
    spec.entityType,
    '${spec.entityType}Repository',
    '${spec.mechanism}Backend',
  ];

  /// The union of [specs]' referenced types.
  static Set<String> _referencedTypes(List<DataSourceSpec> specs) => {
    for (final spec in specs) ..._referencedTypesFor(spec),
  };

  /// The conventional home of each type the same run may still be generating:
  /// the entity under `domain/entities` and its contract under
  /// `domain/repositories`. The backend is consumer code and always on disk, so
  /// it is resolved, never faked.
  static Map<String, String> _conventional(List<DataSourceSpec> specs) {
    final conventional = <String, String>{};
    for (final spec in specs) {
      final snake = snakeCase(spec.entityType);
      conventional[spec.entityType] = 'src/domain/entities/$snake/$snake.dart';
      conventional['${spec.entityType}Repository'] =
          'src/domain/repositories/${snake}_repository.dart';
    }
    return conventional;
  }
}
