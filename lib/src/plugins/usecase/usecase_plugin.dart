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

/// Which test harness the paired use-case test imports.
///
/// [auto] follows the consumer package: a Flutter package gets
/// `flutter_test`, every other package the standalone `test` package. A
/// consumer whose `test/` tree is pure Dart can force [dart] even when the app
/// package itself depends on Flutter (zuraffa_codegen#1249).
enum UseCaseTestRunner {
  /// Derive the harness from the consumer package's pubspec.
  auto,

  /// Always import `package:test/test.dart`.
  dart,

  /// Always import `package:flutter_test/flutter_test.dart`.
  flutter,
}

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

  /// The ordered phases of the use case.
  ///
  /// A durable use case checkpoints every phase. An ephemeral use case
  /// (`durable: false`) may declare exactly one phase: it names the port call
  /// the generated `execute` body wires, since the ephemeral archetype has no
  /// checkpoint graph (zuraffa_codegen#574). Empty means the body stays the
  /// signposted stub.
  final List<DurablePhase> phases;

  /// The pooled-stream template, when declared (zuraffa_codegen#1167).
  final UseCaseStreamingSpec? streaming;

  /// The WAL + idempotency guard template, when declared.
  final UseCaseDurableGuardSpec? durableGuard;

  /// The store-freshness template, when declared.
  final UseCaseStoreFreshnessSpec? storeFreshness;

  /// The package-relative path of the emitted use-case library, or `null` for
  /// `lib/src/domain/usecases/<task>.dart`.
  ///
  /// A consumer that keeps its v8 tree flat (`lib/src/usecases/`) declares the
  /// real path here instead of accepting the generator's default layout
  /// (zuraffa_codegen#1249).
  final String? outputPath;

  /// The package-relative root of the paired test, or `null` for `test`.
  ///
  /// The test mirrors [outputPath] below this root, minus its `lib/` (or
  /// `lib/src/`) prefix.
  final String? testRoot;

  /// The harness the paired test imports.
  final UseCaseTestRunner testRunner;

  /// Whether the body is delegated to a consumer-owned `part` file.
  ///
  /// The extension point for a shape the phase grammar cannot express: the
  /// generator owns and regenerates the use case library, while the
  /// `<stem>.body.dart` part beside it is created once and then owned by the
  /// consumer (zuraffa_codegen#1249). The body functions receive the generated
  /// instance, so the part can reach every field the shell injected
  /// (zuraffa_codegen#1326).
  final bool bodyExtension;

  /// The consumer-owned surface the generated shell exposes, or `null`.
  ///
  /// Extra imports and parts, extra fields (with their constructor wiring),
  /// and an entry-signature override: what a consumer's public surface needs
  /// beyond "constructor dependencies + execute" (zuraffa_codegen#1326).
  final UseCaseShellSpec? shell;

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
    this.streaming,
    this.durableGuard,
    this.storeFreshness,
    this.outputPath,
    this.testRoot,
    this.testRunner = UseCaseTestRunner.auto,
    this.bodyExtension = false,
    this.shell,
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

  /// The library path this use case is written to.
  String get resolvedOutputPath =>
      outputPath ??
      'lib/src/domain/usecases/${snakeCase(resolvedTaskName)}.dart';

  /// The root the paired test is written under, without a trailing slash.
  String get resolvedTestRoot {
    final root = testRoot?.trim();
    if (root == null || root.isEmpty) return 'test';
    return root.endsWith('/') ? root.substring(0, root.length - 1) : root;
  }

  /// Every reason this spec cannot be emitted, in the order checked.
  ///
  /// A durable spec needs [identityFields] (the kernel derives the task id
  /// from them) and [phases] (it checkpoints them). A non-durable spec emits
  /// the ephemeral archetype subclass, whose one `execute(Intent, ZfaContext)`
  /// can wire at most one phase: the phase must be `kind: use`, consume
  /// [intentType], produce [outputType], and avoid the durable-only
  /// [DurablePhaseCall.phaseRuntime] convention (zuraffa_codegen#574, #576).
  List<String> get problems {
    final found = <String>[
      if (durable && identityFields.isEmpty)
        '"$name" is durable but declares no identityFields',
      if (durable && phases.isEmpty)
        '"$name" is durable but declares no phases',
      ..._pathProblems(),
    ];
    if (!durable && phases.isNotEmpty) {
      if (kind != UseCaseKind.use && kind != UseCaseKind.sync) {
        found.add(
          '"$name" wires phases but kind "${kind.name}" is not "use" or '
          '"sync"',
        );
      }
      // The ephemeral body is a sequential chain: phase 1 consumes the
      // intent, every later phase consumes the previous phase's output, and
      // the last one produces the use case output (zuraffa_codegen#1249).
      for (var index = 0; index < phases.length; index++) {
        final phase = phases[index];
        final expectedInput = index == 0
            ? intentType
            : phases[index - 1].outputType;
        if (phase.inputType != expectedInput) {
          found.add(
            '"$name" has ephemeral phase ${index + 1} "${phase.name}" whose '
            'inputType (${phase.inputType}) is not '
            '${index == 0 ? 'the use case intentType' : 'the previous phase outputType'} '
            '($expectedInput)',
          );
        }
        if (phase.call == DurablePhaseCall.phaseRuntime) {
          found.add(
            '"$name" has an ephemeral phase "${phase.name}" with '
            '"call": "phaseRuntime", which needs the durable runtime',
          );
        }
      }
      if (phases.last.outputType != outputType) {
        found.add(
          '"$name" has a last ephemeral phase whose outputType '
          '(${phases.last.outputType}) is not the use case outputType '
          '($outputType)',
        );
      }
    }
    final templates = [
      if (streaming != null) 'streaming',
      if (durableGuard != null) 'durableGuard',
      if (storeFreshness != null) 'storeFreshness',
    ];
    if (templates.length > 1) {
      found.add(
        '"$name" declares ${templates.join(' and ')}: one template per '
        'use case',
      );
    }
    final streamingSpec = streaming;
    if (streamingSpec != null) {
      if (durable) {
        found.add('"$name" declares "streaming" on a durable use case');
      }
      if (kind != UseCaseKind.watch) {
        found.add(
          '"$name" declares "streaming" but kind is "${kind.name}": '
          'the pooled stream is the watch archetype',
        );
      }
      if (phases.isNotEmpty) {
        found.add(
          '"$name" declares "streaming" and "phases": the streaming block '
          'owns its port calls',
        );
      }
      _checkTemplateField(
        found,
        name,
        dependencies,
        streamingSpec.serviceField,
      );
    }
    final freshness = storeFreshness;
    if (freshness != null) {
      if (durable) {
        found.add('"$name" declares "storeFreshness" on a durable use case');
      }
      if (kind != UseCaseKind.use) {
        found.add(
          '"$name" declares "storeFreshness" but kind is "${kind.name}": '
          'the short-circuit awaits the refresh port',
        );
      }
      if (phases.isNotEmpty) {
        found.add(
          '"$name" declares "storeFreshness" and "phases": the freshness '
          'block owns its port call',
        );
      }
      _checkTemplateField(found, name, dependencies, freshness.serviceField);
    }
    if (durableGuard != null && !durable) {
      found.add(
        '"$name" declares "durableGuard" but is not durable: the guard wraps '
        'checkpointed phases',
      );
    }
    if (bodyExtension) {
      if (durable) {
        found.add('"$name" declares "bodyExtension" on a durable use case');
      }
      if (phases.isNotEmpty) {
        found.add(
          '"$name" declares "bodyExtension" and "phases": the extension point '
          'owns the body',
        );
      }
      if (templates.isNotEmpty) {
        found.add(
          '"$name" declares "bodyExtension" and ${templates.join(' and ')}: '
          'the extension point owns the body',
        );
      }
    }
    if (durable &&
        (kind == UseCaseKind.plain || kind == UseCaseKind.background)) {
      found.add(
        '"$name" is durable but kind "${kind.name}" names an ephemeral '
        'archetype',
      );
    }
    final shellSpec = shell;
    if (shellSpec != null) {
      final fieldNames = <String>{
        for (final dependency in dependencies) dependencyFieldName(dependency),
      };
      for (final field in shellSpec.fields) {
        if (!fieldNames.add(field.name)) {
          found.add('"$name" declares two fields named "${field.name}"');
        }
        if (field.type.trim().isEmpty) {
          found.add('"$name" has a shell field "${field.name}" with no type');
        }
        if (field.isConst && !field.isStatic) {
          found.add(
            '"$name" has shell field "${field.name}" that is const but not '
            'static',
          );
        }
        if (field.isStatic && field.initializer == null) {
          found.add(
            '"$name" has static shell field "${field.name}" with no '
            'initializer',
          );
        }
        if (!field.isStatic &&
            field.parameter == UseCaseFieldParameter.none &&
            field.initializer == null) {
          found.add(
            '"$name" has shell field "${field.name}" with neither a '
            'constructor parameter nor an initializer',
          );
        }
        if (field.parameter != UseCaseFieldParameter.none &&
            field.initializer != null) {
          found.add(
            '"$name" has shell field "${field.name}" with both a constructor '
            'parameter and an initializer',
          );
        }
        if (field.defaultValue != null &&
            field.parameter != UseCaseFieldParameter.optionalNamed) {
          found.add(
            '"$name" has shell field "${field.name}" with a default but no '
            'optional named parameter',
          );
        }
      }
      if (shellSpec.entry != null && !bodyExtension) {
        found.add(
          '"$name" declares "shell.entry" without "bodyExtension": the entry '
          'delegates to the body part',
        );
      }
      if (shellSpec.entry != null && durable) {
        found.add('"$name" declares "shell.entry" on a durable use case');
      }
      for (final parameter
          in shellSpec.entry?.parameters ?? const <UseCaseShellParameter>[]) {
        if (!parameter.named && parameter.defaultValue != null) {
          found.add(
            '"$name" has a shell entry parameter "${parameter.name}" with a '
            'default but no named parameter',
          );
        }
      }
    }
    return found;
  }

  /// Rejects an output/test path that could escape the consumer package.
  ///
  /// The CLI grammar validates the same shape, but [UseCaseSpec] is public API:
  /// a path is joined into a filesystem path by the plugin, so a leading `/`
  /// or a `..` segment must fail here too.
  List<String> _pathProblems() {
    final found = <String>[];
    for (final (label, value, requireDart) in [
      ('outputPath', outputPath, true),
      // A trailing slash on a directory root is normalized, not rejected.
      ('testRoot', testRoot == null ? null : resolvedTestRoot, false),
    ]) {
      if (value == null) continue;
      final trimmed = value.trim();
      final segments = trimmed.split(RegExp(r'[/\\]'));
      if (trimmed.isEmpty ||
          trimmed.startsWith('/') ||
          trimmed.startsWith(r'\') ||
          segments.any(
            (segment) =>
                segment.isEmpty ||
                segment == '.' ||
                segment == '..' ||
                RegExp(r'^[A-Za-z]:').hasMatch(segment),
          )) {
        found.add(
          '"$name" has $label "$value", which is not a safe package-relative '
          'path',
        );
        continue;
      }
      if (requireDart && !trimmed.endsWith('.dart')) {
        found.add('"$name" has $label "$value", which does not end with .dart');
      }
    }
    return found;
  }

  /// Reports [field] when it names no injected dependency of [name].
  static void _checkTemplateField(
    List<String> found,
    String name,
    List<String> dependencies,
    String field,
  ) {
    final derived = {for (final dep in dependencies) dependencyFieldName(dep)};
    if (derived.contains(field)) return;
    found.add(
      '"$name" has a template calling "$field", which names no injected '
      'dependency (${derived.isEmpty ? 'none declared' : derived.join(', ')})',
    );
  }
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
    final typeImports = await _resolveTypeImports(packageName: packageName);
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
    final shell = spec.shell;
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
            shell: shell,
          );
    final extraImports = shell?.imports ?? const <String>[];
    final extraParts = shell?.parts ?? const <String>[];
    if (!spec.bodyExtension && extraImports.isEmpty && extraParts.isEmpty) {
      return useCase;
    }
    return Library(
      (b) => b
        ..directives.addAll([
          for (final uri in extraImports) Directive.import(uri),
        ])
        ..directives.addAll([
          if (spec.bodyExtension)
            Directive.part('${_fileStem(spec.resolvedOutputPath)}.body.dart'),
          for (final part in extraParts) Directive.part(part),
        ])
        ..body.add(useCase),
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
    final names = _referencedTypeNames().difference(declared.keys.toSet());
    // A type the use case's own library declares (a zorphy part beside the
    // shell, a type the body part declares) needs no import: importing itself
    // is a cycle. The resolver answers the owning library for a part
    // declaration, so its URI is filtered here.
    final ownLibraries = <String>{
      if (packageName != null)
        for (final spec in usecases)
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
    return {
      for (final entry in resolution.imports.entries)
        if (!ownLibraries.contains(entry.value)) entry.key: entry.value,
      ...declared,
    };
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
