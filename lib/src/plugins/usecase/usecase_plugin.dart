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

import 'package:code_builder/code_builder.dart';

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
import '../../make/type_library_resolver.dart';
import '../emitter_support.dart';
import 'intent_field_audit.dart';
import 'usecase_spec.dart';
import 'usecase_test_emitter.dart';

export 'usecase_spec.dart';

/// Emits durable use-case classes plus their task-registry helpers.
part 'usecase_plugin_helpers.dart';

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
    final reasons = [
      for (final spec in usecases) ...spec.problems,
      ...await _intentFieldProblems(),
    ];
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
            'an ephemeral use case wires a chain of phases where the first '
            'consumes its intent, each later one the previous output, and the '
            'last produces its output',
      );
    }

    // Two spellings of one use case now converge on one file stem, so a batch
    // that names the same use case twice would reach
    // `GenerationTransaction.validate` as a bare "duplicate operation in one
    // batch" — a message that names neither spelling. Fail here instead, where
    // both can be named (zuraffa_codegen#171).
    final byPath = <String, String>{};
    for (final spec in usecases) {
      final path = spec.resolvedOutputPath;
      final previous = byPath[path];
      if (previous != null) {
        throw ZfaMisuseError(
          'use cases "$previous" and "${spec.name}" both resolve to '
          '$path (zuraffa_codegen#171)',
          fixHint:
              'declare the use case once — the `UseCase` suffix is optional, '
              'so both spellings name the same class, task and file',
        );
      }
      byPath[path] = spec.name;
    }

    final pubspec = context.pubspec;
    final packageName = GenerationContext.packageNameOf(pubspec);
    final coreVersion = context.lockedCoreVersion;
    final typeImports = await _resolveTypeImports(packageName: packageName);
    final ignoredIntentFields = root == null
        ? const <String>[]
        : [
            for (final spec in usecases)
              ...IntentFieldAudit.problemsFor(
                spec,
                typeImports: typeImports,
                projectRoot: root!,
              ),
          ];
    if (ignoredIntentFields.isNotEmpty) {
      // zuraffa_codegen#1338: an intent field the mapping never reads is
      // accepted and silently ignored. Refuse it before a file is committed.
      throw ZfaMisuseError(
        ignoredIntentFields.join('; '),
        fixHint:
            'pass each intent field in a phase "arguments" entry '
            '(e.g. intent.<field>) or remove it from the intent',
      );
    }
    final flutter = GenerationContext.isFlutterPackage(pubspec);
    final operations = <FileOperation>[
      for (final spec in usecases) ...[
        generatedFile(
          // The default file stem is the durable task name, so a spec written
          // with or without the `UseCase` suffix lands on the same path as its
          // sibling class (zuraffa_codegen#171); a consumer-declared layout
          // overrides the whole path (zuraffa_codegen#1249).
          path: spec.resolvedOutputPath,
          spec: _library(
            spec,
            typeImports: typeImports,
            coreVersion: coreVersion,
          ),
          coreVersion: coreVersion,
        ),
        if (spec.bodyExtension &&
            !context.fileSystem.existsSync(
              _bodyPartPath(spec.resolvedOutputPath),
            ))
          FileOperation.create(
            path: _bodyPartPath(spec.resolvedOutputPath),
            content: _bodyScaffold(spec),
          ),
        // A codegen-mandated delivery is generated output, tests included
        // (zuraffa_codegen#27, #357): the paired scaffold pins the archetype at
        // compile time and leaves one behaviour row to wire.
        generatedFile(
          path: _testEmitter.testPathFor(
            spec.resolvedOutputPath,
            testRoot: spec.resolvedTestRoot,
          ),
          spec: _testEmitter.emitLibrary(
            useCasePath: spec.resolvedOutputPath,
            testRoot: spec.resolvedTestRoot,
            packageName: packageName,
            flutter: switch (spec.testRunner) {
              UseCaseTestRunner.auto => flutter,
              UseCaseTestRunner.dart => false,
              UseCaseTestRunner.flutter => true,
            },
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

  /// The generator-owned library for [spec].
  ///
  /// With [UseCaseSpec.bodyExtension] the class delegates to a function in the
  /// paired `<stem>.body.dart` part, so the part is consumer-owned while this
  /// library is regenerated on every run (zuraffa_codegen#1249).
  ///
  /// An ephemeral spec goes through `UseCaseFactory.useCase`, which applies the
  /// shell's fields to the class it returns; the shell's imports/parts are then
  /// wrapped around that Class in one Library (never nested — the factory
  /// returns a Class, not a Library). A durable spec goes through
  /// `UseCaseFactory.durableUseCase`, which returns a Library and does not
  /// accept a shell, so [_durableShell] unwraps that Library and merges the
  /// shell's imports/parts into it; shell FIELDS on a durable spec are refused
  /// in [UseCaseSpec.problems] (the factory that would apply them is out of
  /// scope) rather than silently dropped (zuraffa_codegen#2211).
  Spec _library(
    UseCaseSpec spec, {
    required Map<String, String> typeImports,
    String? coreVersion,
  }) {
    final shell = spec.shell;
    final Spec generated = spec.durable
        ? UseCaseFactory.durableUseCase(
            name: spec.resolvedClassName,
            inputType: spec.intentType,
            outputType: spec.outputType,
            version: spec.version,
            identityFields: spec.identityFields,
            dependencies: spec.dependencies,
            phases: spec.phases,
            typeImports: typeImports,
            durableGuard: spec.durableGuard,
            coreVersion: coreVersion,
          )
        : UseCaseFactory.useCase(
            name: spec.resolvedClassName,
            outputType: spec.outputType,
            intentType: spec.intentType,
            kind: spec.kind,
            dependencies: spec.dependencies,
            phases: spec.phases,
            typeImports: typeImports,
            streaming: spec.streaming,
            storeFreshness: spec.storeFreshness,
            bodyExtension: spec.bodyExtension,
            shell: shell,
          );
    if (shell == null) {
      // #2758: a `--params` field list generates an input intent class beside
      // the use case, which references it as its execute input.
      if (!spec.durable && spec.inputIntentFields != null) {
        return Library(
          (b) => b
            ..directives.addAll([
              for (final uri in typeImports.values) Directive.import(uri),
            ])
            ..body.addAll([generated as Class, _inputIntentClass(spec)]),
        );
      }
      // A body-extension spec still needs the body part directive even with no
      // shell (zuraffa_codegen#2211); a durable spec with no shell is just the
      // factory Library.
      if (spec.durable || !spec.bodyExtension) return generated;
      return _wrapShell(generated, const UseCaseShellSpec(), spec);
    }
    if (!spec.durable) {
      // The ephemeral factory returned a Class with the shell fields already
      // applied. Wrap it in a Library only for the shell's own directives; the
      // factory returned a Class, never a Library, so this cannot nest.
      if (!spec.bodyExtension && shell.imports.isEmpty && shell.parts.isEmpty) {
        return generated;
      }
      return _wrapShell(generated, shell, spec);
    }
    // Durable: the factory returned a Library with no shell applied. Unwrap it
    // and merge the shell's imports/parts directives; shell FIELDS are refused
    // in UseCaseSpec.problems and never applied (zuraffa_codegen#2211).
    return _durableShell(generated as Library, shell, spec, typeImports);
  }


  /// The file stem of [path]: `lib/src/usecases/fetch_listing.dart` ->
  /// `fetch_listing`.
  static String _fileStem(String path) {
    final name = path.substring(path.lastIndexOf('/') + 1);
    return name.endsWith('.dart')
        ? name.substring(0, name.length - '.dart'.length)
        : name;
  }

  /// The body part beside [path]: `<dir>/<stem>.body.dart`.
  static String _bodyPartPath(String path) {
    final index = path.lastIndexOf('/');
    final directory = index < 0 ? '' : path.substring(0, index + 1);
    return '$directory${_fileStem(path)}.body.dart';
  }

}
