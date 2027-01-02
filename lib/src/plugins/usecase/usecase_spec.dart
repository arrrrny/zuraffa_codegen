/// The use-case spec model: the declarative input the `usecase` plugin turns
/// into emitted libraries and paired tests.
///
/// Split out of `usecase_plugin.dart` so the spec's validation grammar is one
/// readable module; the plugin re-exports it, so existing imports of the
/// plugin keep resolving these types.
library;

import '../../core/builder/factories/durable_specs.dart';
import '../../core/builder/factories/usecase_emission_spec.dart';
import '../../core/builder/factories/usecase_template_specs.dart';
import '../../core/builder/patterns/usecase_patterns.dart';
import '../../core/builder/shared/naming.dart';

/// Which test harness the paired use-case test imports.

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

  /// A generated input intent for the `--params` field-declaration form
  /// (`"Type name"` pairs), emitted beside the use case (issue #2758).
  final String? inputIntentName;

  /// The fields of [inputIntentName], in declaration order.
  final List<({String name, String type})>? inputIntentFields;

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
    this.inputIntentName,
    this.inputIntentFields,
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
      // Issue 2211 validation hardening: reject the inputs that would otherwise
      // slip through to a raw RangeError or emit a concrete *DataSource/*Provider
      // dependency, which ZFA005 forbids (a use case depends on the
      // *Repository/*Service interface, never the concrete side).
      if (name.trim().isEmpty) 'a use case must have a non-empty name',
      for (final dependency in dependencies)
        if (dependency.trim().isEmpty) '"$name" has an empty dependency entry',
      for (final dependency in dependencies)
        if (dependency.endsWith('DataSource'))
          '"$name" depends on "$dependency", a *DataSource; depend on the '
              '*Repository interface instead (ZFA005)',
      for (final dependency in dependencies)
        if (dependency.endsWith('Provider'))
          '"$name" depends on "$dependency", a *Provider; depend on the '
              '*Service interface instead (ZFA005)',
      // Issue 2211: a durable spec's shell fields are refused, not silently
      // dropped — the durable factory (out of scope) does not accept a shell,
      // so the fields cannot be threaded; imports/parts still merge.
      if (durable && shell?.fields.isNotEmpty == true)
        '"$name" declares "shell.fields" on a durable use case: the durable '
            'emitter does not apply shell fields',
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
