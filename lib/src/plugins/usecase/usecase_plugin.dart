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

  /// Wraps a Class in a Library carrying [shell]'s imports/parts/body part.
  Library _wrapShell(Spec generated, UseCaseShellSpec shell, UseCaseSpec spec) {
    return Library(
      (b) => b
        ..directives.addAll([
          for (final uri in shell.imports) Directive.import(uri),
        ])
        ..directives.addAll([
          if (spec.bodyExtension)
            Directive.part('${_fileStem(spec.resolvedOutputPath)}.body.dart'),
          for (final part in shell.parts) Directive.part(part),
        ])
        ..body.add(generated),
    );
  }

  /// The durable factory Library with [shell]'s imports/parts merged in
  /// (zuraffa_codegen#2211).
  ///
  /// The durable factory does not accept a shell and returns a directive-free
  /// Library, so the shell's directives are the only ones merged here; the body
  /// — the task class and its registry helper — passes through unchanged.
  /// Flattening into one Library is what fixes the nested-library duplicate
  /// imports and `import`-after-`part` errors. Shell FIELDS on a durable spec
  /// are rejected in [UseCaseSpec.problems] (the factory that would apply them
  /// is out of scope), so this never sees them — they are refused loudly, never
  /// silently dropped (zuraffa_codegen#2211).
  Library _durableShell(
    Library factory,
    UseCaseShellSpec shell,
    UseCaseSpec spec,
    Map<String, String> typeImports,
  ) {
    return Library(
      (b) => b
        ..directives.addAll(factory.directives)
        ..directives.addAll([
          for (final uri in shell.imports) Directive.import(uri),
          for (final part in shell.parts) Directive.part(part),
        ])
        ..body.addAll(factory.body),
    );
  }

  /// The consumer-owned scaffold for [spec]'s body part.
  ///
  /// Every type is referenced bare: a part file carries no imports of its
  /// own, it sees the owning library's. Allocating an import here would put an
  /// `import` directive in a part, which Dart rejects.
  String _bodyScaffold(UseCaseSpec spec) {
    final entry = spec.shell?.entry;
    final instance = Parameter(
      (p) => p
        ..name = 'useCase'
        ..type = refer(spec.resolvedClassName),
    );
    final method = Method((f) {
      f
        ..name = useCaseBodyFunctionName(spec.name)
        ..requiredParameters.add(instance)
        ..body = Code(
          "throw UnimplementedError('wire the ${spec.resolvedClassName} body');",
        );
      if (entry == null) {
        f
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
          ]);
        return;
      }
      f.returns = UseCasePatterns.typeReference(
        entry.returnType,
        const <String, String>{},
      );
      for (final parameter in entry.parameters) {
        final built = Parameter((p) {
          p
            ..name = parameter.name
            ..type = UseCasePatterns.typeReference(
              parameter.type,
              const <String, String>{},
            );
          if (parameter.named) {
            p
              ..named = true
              ..required = parameter.required;
          }
          if (parameter.defaultValue != null) {
            p.defaultTo = Code(parameter.defaultValue!);
          }
        });
        if (parameter.named) {
          f.optionalParameters.add(built);
        } else {
          f.requiredParameters.add(built);
        }
      }
    });
    final library = Library(
      (b) => b
        ..directives.add(
          Directive.partOf('${_fileStem(spec.resolvedOutputPath)}.dart'),
        )
        ..body.add(method),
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
  Future<Map<String, String>> _resolveTypeImports({
    required String? packageName,
  }) async {
    final projectRoot = root;
    // A shell names types declared outside the consumer package (kernel types
    // the analyzer cannot find under lib/) with their import URI; they are
    // taken as given and merged after the resolved ones.
    final declared = <String, String>{
      for (final spec in usecases) ...?spec.shell?.typeImports,
    };
    // Composite tokens (`List<Product>`, `String?`) resolve through their named
    // parts (zuraffa_codegen#2211): the resolver sees `Product`, never the whole
    // token as one unresolvable name.
    final names = _referencedTypeNames().difference(declared.keys.toSet());
    // A type the use case's own library declares (a zorphy part beside the
    // shell, a type the body part declares) needs no import: importing itself
    // is a cycle. The resolver answers the owning library for a part
    // declaration, so its URI is filtered here. Only a `lib/`-prefixed path is
    // a package-internal library; any other path is not one to filter
    // (zuraffa_codegen#2211).
    final ownLibraries = <String>{
      if (packageName != null)
        for (final spec in usecases)
          if (spec.resolvedOutputPath.startsWith('lib/'))
            'package:$packageName/${spec.resolvedOutputPath.substring('lib/'.length)}',
    };
    if (projectRoot == null) return declared;
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve(names);
    if (!resolution.isComplete) {
      throw UnresolvedTypeException(
        useCase: usecases.map((spec) => spec.resolvedClassName).join(', '),
        resolution: resolution,
      );
    }
    final resolved = <String, String>{
      for (final entry in resolution.imports.entries)
        if (!ownLibraries.contains(entry.value)) entry.key: entry.value,
    };
    // The emitter references the full token (`List<Product>`), so the map needs
    // the token too, pointing at the library that declares one of its named
    // parts (zuraffa_codegen#2211). A token whose named parts are all dart:core
    // needs no import and is left out.
    for (final spec in usecases) {
      for (final token in _fullTypeTokens(spec)) {
        if (resolved.containsKey(token) || declared.containsKey(token)) {
          continue;
        }
        for (final named in UseCasePatterns.namedTypesIn(token)) {
          final uri = resolved[named] ?? declared[named];
          if (uri != null) {
            resolved[token] = uri;
            break;
          }
        }
      }
    }
    return {...resolved, ...declared};
  }

  /// The intent-field problems of every spec, resolved from the consumer root.
  ///
  /// Empty without a root: the intent's declared fields are only knowable from
  /// its source, and a bare plugin test has no package to read.
  Future<List<String>> _intentFieldProblems() async {
    final projectRoot = root;
    if (projectRoot == null) return const [];
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve({for (final spec in usecases) spec.intentType});
    return [
      for (final spec in usecases)
        ...IntentFieldAudit.problemsFor(
          spec,
          typeImports: resolution.imports,
          projectRoot: projectRoot,
        ),
    ];
  }

  /// Every full type token [spec] names, composites included, for emission:
  /// the factory references the token as written, so the map needs the token
  /// alongside its resolved named parts (zuraffa_codegen#2211).
  Iterable<String> _fullTypeTokens(UseCaseSpec spec) => [
    spec.intentType,
    spec.outputType,
    for (final phase in spec.phases) ...[phase.inputType, phase.outputType],
    if (spec.storeFreshness?.storeType case final String storeType) storeType,
    for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
      field.type,
    if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
      entry.returnType,
      for (final parameter in entry.parameters) parameter.type,
    ],
  ];

  /// Every type name the specs reference: the named parts of intent, output,
  /// each phase's wire types and store type, plus each injected interface.
  /// Composites contribute their named parts, never the raw token
  /// (zuraffa_codegen#2211).
  Set<String> _referencedTypeNames() => <String>{
    for (final spec in usecases) ...[
      ...UseCasePatterns.namedTypesIn(spec.intentType),
      ...UseCasePatterns.namedTypesIn(spec.outputType),
      for (final phase in spec.phases) ...[
        ...UseCasePatterns.namedTypesIn(phase.inputType),
        ...UseCasePatterns.namedTypesIn(phase.outputType),
      ],
      ...spec.dependencies,
      if (spec.storeFreshness?.storeType case final String storeType)
        ...UseCasePatterns.namedTypesIn(storeType),
      for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
        ...UseCasePatterns.namedTypesIn(field.type),
      if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
        ...UseCasePatterns.namedTypesIn(entry.returnType),
        for (final parameter in entry.parameters)
          ...UseCasePatterns.namedTypesIn(parameter.type),
      ],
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
