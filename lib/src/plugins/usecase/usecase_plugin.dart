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
import 'usecase_test_emitter.dart';

part 'usecase_spec.dart';

/// Which test harness the paired use-case test imports.
///
/// [auto] follows the consumer package: a Flutter package gets
/// `flutter_test`, every other package the standalone `test` package. A
/// consumer whose `test/` tree is pure Dart can force [dart] even when the app
/// package itself depends on Flutter (zuraffa_codegen#1249).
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

    final typeImports = await _resolveTypeImports();
    final pubspec = context.pubspec;
    final packageName = GenerationContext.packageNameOf(pubspec);
    final flutter = GenerationContext.isFlutterPackage(pubspec);
    final operations = <FileOperation>[
      for (final spec in usecases) ...[
        generatedFile(
          // The default file stem is the durable task name, so a spec written
          // with or without the `UseCase` suffix lands on the same path as its
          // sibling class (zuraffa_codegen#171); a consumer-declared layout
          // overrides the whole path (zuraffa_codegen#1249).
          path: spec.resolvedOutputPath,
          spec: _library(spec, typeImports: typeImports),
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
  Spec _library(UseCaseSpec spec, {required Map<String, String> typeImports}) {
    final Spec useCase = spec.durable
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
          );
    if (!spec.bodyExtension) return useCase;
    return Library(
      (b) => b
        ..directives.add(
          Directive.part('${_fileStem(spec.resolvedOutputPath)}.body.dart'),
        )
        ..body.add(useCase),
    );
  }

  /// The consumer-owned scaffold for [spec]'s body part.
  ///
  /// Every type is referenced bare: a part file carries no imports of its own,
  /// it sees the owning library's.
  String _bodyScaffold(UseCaseSpec spec) {
    final library = Library(
      (b) => b
        ..directives.add(
          Directive.partOf('${_fileStem(spec.resolvedOutputPath)}.dart'),
        )
        ..body.add(
          Method(
            (f) => f
              ..name = useCaseBodyFunctionName(spec.name)
              ..returns = UseCasePatterns.returnType(spec.outputType, spec.kind)
              ..requiredParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'intent'
                    ..type = refer(spec.intentType),
                ),
                Parameter(
                  (p) => p
                    ..name = 'ctx'
                    ..type = refer('ZfaContext'),
                ),
              ])
              ..body = Code(
                "throw UnimplementedError('wire the ${spec.intentType} body');",
              ),
          ),
        ),
    );
    return '// Consumer-owned body for ${spec.resolvedClassName}.\n'
        '// zfa make creates this file once and never rewrites it.\n'
        '${CodeBuilderFactory.emit(library)}';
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
      if (spec.storeFreshness?.storeType case final String storeType) storeType,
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
