/// The `usecase` plugin: emits one durable use case per requested spec.
///
/// A use case is **durable or nothing**. The ephemeral shape the plugin used to
/// emit extended a kernel base whose `execute` returns `Future<O>` while the
/// emitted override returned `Result<O, AppFailure>` — non-compiling output with
/// an `UnimplementedError` body, which is exactly the landmine tracked in
/// zuraffa_codegen#123. Until the kernel grows a `Result`-returning ephemeral
/// base, the plugin refuses instead of emitting it.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/usecase_factory.dart';
import '../../core/builder/patterns/usecase_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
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
  ///
  /// Retained so existing specs and the `make` slice keep compiling; a durable
  /// use case drives the kernel task runner rather than an archetype.
  final UseCaseKind kind;

  /// The `*Repository` / `*Service` interfaces injected through the constructor.
  final List<String> dependencies;

  /// Whether this use case runs as a durable task.
  final bool durable;

  /// The task schema version. Bumping it invalidates prior-version memos and
  /// checkpoints (ZFC-022).
  final int version;

  /// The input fields that form the task's structural identity.
  ///
  /// Required when [durable]: the kernel derives `taskId` from these values, so
  /// a per-run trace or span id can never leak into a task's identity
  /// (ZFA009). Empty for an ephemeral spec.
  final List<String> identityFields;

  /// The ordered checkpointed phases of a durable task.
  final List<DurablePhase> phases;

  /// Creates a use-case spec.
  const UseCaseSpec({
    required this.name,
    required this.outputType,
    required this.intentType,
    required this.kind,
    required this.dependencies,
    this.durable = false,
    this.version = 1,
    this.identityFields = const [],
    this.phases = const [],
  });

  /// The emitted class name: [name] with exactly one `UseCase` suffix.
  ///
  /// Shares [useCaseClassName] with the AST emitter and the `code_builder`
  /// factory, so every spelling of the same use case resolves one class
  /// (zuraffa_codegen#171).
  String get resolvedClassName => useCaseClassName(name);

  /// The durable task name behind [name]: [resolvedClassName] without its
  /// `UseCase` suffix, and the stem the emitted file is named after.
  String get resolvedTaskName => useCaseTaskName(name);

  /// Every reason this spec cannot be emitted, in the order checked.
  List<String> get problems => [
    if (!durable)
      '"$name" is not durable: ephemeral use-case emission is disabled '
          '(zuraffa_codegen#123)',
    if (durable && identityFields.isEmpty)
      '"$name" is durable but declares no identityFields',
    if (durable && phases.isEmpty) '"$name" is durable but declares no phases',
  ];
}

/// Emits durable use-case classes plus their task-registry helpers.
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
  Future<ValidationResult> validate(PluginContext context) async {
    final reasons = [for (final spec in usecases) ...spec.problems];
    if (reasons.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(
      reasons,
      '${reasons.length} use-case spec problem(s)',
    );
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Fail closed even when a caller skipped `validate`: a plugin that planned
    // nothing would look like a successful no-op, which is the defect this wave
    // exists to remove.
    final reasons = [for (final spec in usecases) ...spec.problems];
    if (reasons.isNotEmpty) {
      throw ZfaMisuseError(
        reasons.join('; '),
        fixHint:
            'set "durable": true with non-empty "identityFields" and "phases", '
            'or stop requesting a use case for this target',
      );
    }

    final operations = <FileOperation>[
      for (final spec in usecases)
        FileOperation.create(
          // The file stem is the durable task name, so a spec written with or
          // without the `UseCase` suffix lands on the same path as its sibling
          // class (zuraffa_codegen#171).
          path:
              'lib/src/domain/usecases/'
              '${snakeCase(spec.resolvedTaskName)}.dart',
          content: CodeBuilderFactory.emit(
            UseCaseFactory.durableUseCase(
              name: spec.resolvedClassName,
              inputType: spec.intentType,
              outputType: spec.outputType,
              version: spec.version,
              identityFields: spec.identityFields,
              dependencies: spec.dependencies,
              phases: spec.phases,
            ),
          ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }
}
