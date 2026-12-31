/// The `datasource` plugin: emits a concrete `<Mechanism><Entity>DataSource`
/// implementation of the repository contract for each requested pairing.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/shared/emitter_imports.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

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
        FileOperation.create(
          path: _path(spec),
          content: useImports
              ? emitEmitterClass(
                  RepositoryFactory.dataSource(
                    spec.entityType,
                    spec.mechanism,
                    coreVersion: coreVersion,
                  ),
                  _referencedTypesFor(spec),
                  imports,
                  usesAsync: true,
                  coreVersion: coreVersion,
                )
              : CodeBuilderFactory.emit(
                  RepositoryFactory.dataSource(
                    spec.entityType,
                    spec.mechanism,
                    coreVersion: coreVersion,
                  ),
                ),
        ),
    ];
    return GenerationPlan(operations: operations);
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
