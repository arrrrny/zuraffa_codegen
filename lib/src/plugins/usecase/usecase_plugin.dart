/// The `usecase` plugin: emits one concrete use case per requested orchestration
/// spec, extending the matching kernel archetype.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/usecase_factory.dart';
import '../../core/builder/patterns/usecase_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One use case to emit.
class UseCaseSpec {
  /// The use-case class name.
  final String name;

  /// The success output type `O`.
  final String outputType;

  /// The intent type `I`.
  final String intentType;

  /// Which archetype the use case implements.
  final UseCaseKind kind;

  /// The `*Repository` / `*Service` interfaces injected through the constructor.
  final List<String> dependencies;

  /// Creates a use-case spec.
  const UseCaseSpec({
    required this.name,
    required this.outputType,
    required this.intentType,
    required this.kind,
    required this.dependencies,
  });
}

/// Emits concrete use-case classes.
class UseCasePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [usecases].
  UseCasePlugin({required this.usecases});

  /// The use cases to emit.
  final List<UseCaseSpec> usecases;

  @override
  String get id => 'usecase';

  @override
  String get name => 'UseCase Plugin';

  @override
  Set<Capability> get provides => {Capability.usecase};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final spec in usecases)
        FileOperation.create(
          path: 'lib/src/domain/usecases/${snakeCase(spec.name)}.dart',
          content: CodeBuilderFactory.emit(
            UseCaseFactory.useCase(
              name: spec.name,
              outputType: spec.outputType,
              intentType: spec.intentType,
              kind: spec.kind,
              dependencies: spec.dependencies,
            ),
          ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }
}
