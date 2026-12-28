/// The `datasource` plugin: emits a concrete `<Mechanism><Entity>DataSource`
/// implementation of the repository contract for each requested pairing.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/repository_factory.dart';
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
    final operations = <FileOperation>[
      for (final spec in dataSources)
        FileOperation.create(
          path:
              'lib/src/data/datasources/'
              '${snakeCase('${spec.mechanism}${spec.entityType}DataSource')}.dart',
          content: CodeBuilderFactory.emit(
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
}
