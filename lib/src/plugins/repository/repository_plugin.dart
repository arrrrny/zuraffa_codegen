/// The `repository` plugin: emits the `<Entity>Repository` persistence contract
/// for each requested entity.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/repository_factory.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits abstract repository contracts.
class RepositoryPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for the given entity [entities] (type names).
  RepositoryPlugin({required this.entities});

  /// The entity type names to emit repositories for.
  final List<String> entities;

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
    final operations = <FileOperation>[
      for (final entity in entities)
        FileOperation.create(
          path:
              'lib/src/domain/repositories/'
              '${snakeCase(entity)}_repository.dart',
          content: CodeBuilderFactory.emit(
            Library(
              (b) => b
                ..directives.add(
                  Directive.import(
                    '../entities/${snakeCase(entity)}/${snakeCase(entity)}.dart',
                  ),
                )
                ..body.add(RepositoryFactory.repositoryInterface(entity)),
            ),
          ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }
}
