/// The `usecase` plugin: emits one use case per requested spec, durable or
/// ephemeral.
///
/// A durable spec drives the kernel task runner (`ZfaDurableUseCase`); a
/// non-durable spec emits the matching ephemeral archetype subclass
/// (`ZfaUseCase` / `ZfaSyncUseCase` / `ZfaStreamUseCase`) over
/// `(intent, ZfaContext)`. The ephemeral shape was disabled in
/// zuraffa_codegen#123 because the old emitter extended a base whose `execute`
/// signature did not match; the v8 kernel bases now declare the same
/// `(I, ZfaContext)` entry point the emitter writes, so the shape is emitted
/// again (zuraffa_codegen#486).
///
/// Every emitted use case ships with its paired test scaffold, so a
/// generated-only consumer gets generated tests too (zuraffa_codegen#27).
library;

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
import '../../make/type_library_resolver.dart';
import '../emitter_support.dart';
import 'usecase_test_emitter.dart';

/// One use case to emit.
class UseCaseSpec {
  /// The use-case name, written with or without the `UseCase` suffix.
  ///
  /// [resolvedClassName] owns the class name and [resolvedTaskName] the task
  /// name and file stem, so both spellings of one use case emit one class, one
  /// registry helper and one file.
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
  ///
  /// A non-durable spec is emittable: it produces the ephemeral archetype
  /// subclass. Only the durable shape has structural requirements, because the
  /// kernel derives the task id from [identityFields] and checkpoints
  /// [phases].
  List<String> get problems => [
    if (durable && identityFields.isEmpty)
      '"$name" is durable but declares no identityFields',
    if (durable && phases.isEmpty) '"$name" is durable but declares no phases',
  ];
}

/// Emits durable use-case classes plus their task-registry helpers.
class UseCasePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [usecases].
  ///
  /// [root] is the consumer package the spec's type names are resolved
  /// against; when omitted (a bare plugin test) the named types are referenced
  /// without an import, the behaviour before zuraffa_codegen#349.
  UseCasePlugin({required this.usecases, this.root});

  /// The use cases to emit.
  final List<UseCaseSpec> usecases;

  /// The consumer package root, or `null` to skip type resolution.
  final String? root;

  /// Emits the paired test scaffold beside every use-case library.
  final UseCaseTestEmitter _testEmitter = const UseCaseTestEmitter();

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
            'a durable use case needs non-empty "identityFields" and "phases"; '
            'drop "durable" (or set it false) to emit the ephemeral archetype',
      );
    }

    // Two spellings of one use case now converge on one file stem, so a batch
    // that names the same use case twice would reach
    // `GenerationTransaction.validate` as a bare "duplicate operation in one
    // batch" — a message that names neither spelling. Fail here instead, where
    // both can be named (zuraffa_codegen#171).
    final byStem = <String, String>{};
    for (final spec in usecases) {
      final stem = snakeCase(spec.resolvedTaskName);
      final previous = byStem[stem];
      if (previous != null) {
        throw ZfaMisuseError(
          'use cases "$previous" and "${spec.name}" both resolve to '
          'lib/src/domain/usecases/$stem.dart (zuraffa_codegen#171)',
          fixHint:
              'declare the use case once — the `UseCase` suffix is optional, '
              'so both spellings name the same class, task and file',
        );
      }
      byStem[stem] = spec.name;
    }

    final typeImports = await _resolveTypeImports();
    final packageName = _packageName(context);
    final operations = <FileOperation>[
      for (final spec in usecases) ...[
        generatedFile(
          // The file stem is the durable task name, so a spec written with or
          // without the `UseCase` suffix lands on the same path as its sibling
          // class (zuraffa_codegen#171).
          path:
              'lib/src/domain/usecases/'
              '${snakeCase(spec.resolvedTaskName)}.dart',
          spec: spec.durable
              ? UseCaseFactory.durableUseCase(
                  name: spec.resolvedClassName,
                  inputType: spec.intentType,
                  outputType: spec.outputType,
                  version: spec.version,
                  identityFields: spec.identityFields,
                  dependencies: spec.dependencies,
                  phases: spec.phases,
                  typeImports: typeImports,
                )
              : UseCaseFactory.useCase(
                  name: spec.resolvedClassName,
                  outputType: spec.outputType,
                  intentType: spec.intentType,
                  kind: spec.kind,
                  dependencies: spec.dependencies,
                  typeImports: typeImports,
                ),
        ),
        // A codegen-mandated delivery is generated output, tests included
        // (zuraffa_codegen#27, #357): the paired scaffold pins the archetype at
        // compile time and leaves one behaviour row to wire.
        generatedFile(
          path: _testEmitter.testPathFor(
            'lib/src/domain/usecases/'
            '${snakeCase(spec.resolvedTaskName)}.dart',
          ),
          spec: _testEmitter.emitLibrary(
            useCasePath:
                'lib/src/domain/usecases/'
                '${snakeCase(spec.resolvedTaskName)}.dart',
            packageName: packageName,
            typeImports: typeImports,
            useCases: [
              UseCaseTestTarget(
                name: spec.resolvedClassName,
                intentType: spec.intentType,
                outputType: spec.outputType,
                kind: spec.kind,
                durable: spec.durable,
              ),
            ],
          ),
        ),
      ],
    ];
    return GenerationPlan(operations: operations);
  }

  /// The consumer package name, read from the session root's `pubspec.yaml`
  /// when it is there, so the emitted test imports `package:<name>/…`.
  ///
  /// A session over an in-memory tree (the unit gate) has no pubspec: the
  /// emitter then writes a relative import, which is valid from the paired
  /// test's location without guessing a package name.
  static String? _packageName(GenerationContext context) {
    final fileSystem = context.fileSystem;
    if (!fileSystem.existsSync('pubspec.yaml')) return null;
    try {
      final source = fileSystem.readSync('pubspec.yaml');
      final match = RegExp(
        r'^name:\s*([a-z_][a-z0-9_]*)\s*$',
        multiLine: true,
      ).firstMatch(source);
      return match?.group(1);
    } catch (_) {
      return null;
    }
  }

  /// Resolves every type the specs name to its library's import URI.
  ///
  /// A name that resolves to no library (or to more than one) is a typed
  /// diagnostic, never a plausible-looking file: the emitted use case would
  /// name a type it cannot import (zuraffa_codegen#349).
  Future<Map<String, String>> _resolveTypeImports() async {
    final projectRoot = root;
    if (projectRoot == null) return const <String, String>{};
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve(_referencedTypeNames());
    if (!resolution.isComplete) {
      throw UnresolvedTypeException(
        useCase: usecases.map((spec) => spec.resolvedClassName).join(', '),
        resolution: resolution,
      );
    }
    return resolution.imports;
  }

  /// Every type name the specs reference: intent, output, each phase's wire
  /// types, and each injected interface.
  Set<String> _referencedTypeNames() => <String>{
    for (final spec in usecases) ...[
      spec.intentType,
      spec.outputType,
      for (final phase in spec.phases) ...[phase.inputType, phase.outputType],
      ...spec.dependencies,
    ],
  };
}

/// A use-case spec names a type that does not resolve to exactly one library.
///
/// Extends [ZfaMisuseError], so the CLI funnel renders its `--> fix:` line and
/// no file is committed: planning aborts before the transaction.
final class UnresolvedTypeException extends ZfaMisuseError {
  /// Describes [resolution]'s unresolved and ambiguous names for [useCase].
  UnresolvedTypeException({
    required String useCase,
    required TypeImportResolution resolution,
  }) : this._(
         'usecase "$useCase" references type(s) that do not resolve to '
         'exactly one library: ${_problems(resolution)}',
         fixHint:
             'declare each named type in exactly one library under lib/, '
             'then re-run the make',
       );

  UnresolvedTypeException._(super.message, {required super.fixHint});

  static String _problems(TypeImportResolution resolution) => <String>[
    for (final name in resolution.unresolved)
      '"$name" is declared by no library',
    for (final entry in resolution.ambiguous.entries)
      '"${entry.key}" is declared by ${entry.value.join(' and ')}',
  ].join('; ');
}
