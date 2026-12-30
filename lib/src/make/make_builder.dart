/// The `build.yaml` adapter over the one `MakeRunner` seam.
///
/// `dart run build_runner build` is the third thin adapter (with `bin/zfa` and
/// the `zuraffa_make` MCP tool) over [runMake] — not a second implementation.
/// The builder reads a saved chain (a `*.chain.yaml` input, or the
/// `chainFile`/`chain` option) and runs the make against the package root, so
/// the files land exactly as `zfa make --all --from chain.yaml` writes them
/// (zuraffa_codegen#124). When the chain arrives as the build input — the
/// `.chain.yaml` → `.zfa_make.stamp` extension — [build] reads it through the
/// [BuildStep] so `build_runner` tracks it as a true graph input
/// (zuraffa_codegen#2044).
library;

import 'dart:io';

import 'package:build/build.dart';

import '../core/errors/zfa_misuse_error.dart';
import 'chain_file.dart';
import 'make_runner.dart';
import 'make_step.dart';

/// The signature the builder drives — [runMake] by default, injectable so a
/// test proves the seam is invoked without touching the disk.
typedef MakeRunnerCall = Future<MakeOutcome> Function({
  required List<MakeStep> steps,
  required String root,
  bool withDeps,
  bool check,
  bool dryRun,
  bool force,
  bool keepSandbox,
});

/// A `build_runner` builder that runs one saved make chain.
class MakeBuilder implements Builder {
  /// Creates a builder for [steps], run against [root] through [runner].
  ///
  /// [preBoundChain] is true when [steps] were resolved from the `chainFile`
  /// or `chain` option; when false, [build] reads the chain from
  /// [BuildStep.inputId] instead, so `build_runner` owns the input tracking.
  MakeBuilder({
    required this.steps,
    this.root = '.',
    this.preBoundChain = false,
    this.withDeps = true,
    this.check = false,
    this.dryRun = false,
    this.force = false,
    MakeRunnerCall? runner,
  }) : _runner = runner ?? runMake;

  final List<MakeStep> steps;
  final String root;
  final bool preBoundChain;
  final bool withDeps;
  final bool check;
  final bool dryRun;
  final bool force;
  final MakeRunnerCall _runner;

  @override
  Map<String, List<String>> get buildExtensions => const {
    '.chain.yaml': ['.zfa_make.stamp'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    // The chain is the build input when the factory did not pre-bind it from
    // the `chainFile`/`chain` option: reading it through the [BuildStep] makes
    // `build_runner` track the chain file and re-run when it changes
    // (zuraffa_codegen#2044).
    final effectiveSteps = preBoundChain
        ? steps
        : parseChainYaml(await buildStep.readAsString(buildStep.inputId));
    final outcome = await _runner(
      steps: effectiveSteps,
      root: root,
      withDeps: withDeps,
      check: check,
      dryRun: dryRun,
      force: force,
      keepSandbox: false,
    );
    // A non-zero make must fail the build instead of reporting success
    // (zuraffa_codegen#2044).
    if (outcome.exitCode != 0) {
      throw ZfaMisuseError(
        'make failed (exit ${outcome.exitCode}): '
        '${outcome.lines.join('\n')}',
        fixHint:
            'fix the make chain so it exits 0, then re-run '
            '`dart run build_runner build`',
      );
    }
    // Deterministic stamp: the sorted written paths, one per line.
    final paths = [for (final operation in outcome.operations) operation.path]
      ..sort();
    await buildStep.writeAsString(
      buildStep.allowedOutputs.single,
      paths.join('\n'),
    );
  }
}

/// The `BuilderFactory` `build.yaml` names: it reads the chain from the
/// builder options and returns a [MakeBuilder].
///
/// `chainFile`/`chain` pre-bind the steps (the example consumer path). When
/// neither is given — the `.chain.yaml` → `.zfa_make.stamp` extension — the
/// builder reads the chain from the build input in [MakeBuilder.build], so
/// `build_runner` owns the input tracking (zuraffa_codegen#2044).
///
/// `chainFile` is resolved against the process working directory (the package
/// root `build_runner` runs in) and its directory becomes the make root, so a
/// `build_to: cache` builder still writes the generated files into the
/// consumer's own `lib/` — exactly where `zfa make --all --from` puts them.
Builder makeBuilder(BuilderOptions options) {
  final rootOpt = options.config['root'];
  final chainFile = options.config['chainFile'];
  final inline = options.config['chain'];
  final withDeps = _boolOption(options.config['withDeps'], true);
  final check = _boolOption(options.config['check'], false);
  final dryRun = _boolOption(options.config['dryRun'], false);
  final force = _boolOption(options.config['force'], false);
  final List<MakeStep> steps;
  String root;
  bool preBoundChain;
  if (chainFile is String && chainFile.isNotEmpty) {
    final file = File(chainFile).absolute;
    if (!file.existsSync()) {
      throw ArgumentError('chainFile not found: $chainFile');
    }
    steps = parseChainYaml(file.readAsStringSync());
    root = file.parent.path;
    preBoundChain = true;
  } else if (inline is List) {
    steps = [for (final raw in inline) _stepFromInline(raw)];
    root = '.';
    preBoundChain = true;
  } else {
    // The chain arrives as the build input (the `.chain.yaml` extension);
    // [MakeBuilder.build] reads it through the [BuildStep].
    steps = const <MakeStep>[];
    root = '.';
    preBoundChain = false;
  }
  if (rootOpt is String && rootOpt.isNotEmpty) root = rootOpt;
  return MakeBuilder(
    steps: steps,
    root: root,
    preBoundChain: preBoundChain,
    withDeps: withDeps,
    check: check,
    dryRun: dryRun,
    force: force,
  );
}

/// Reads a boolean builder option, accepting both a real bool and the string
/// `build_runner` YAML yields for `true`/`false`.
bool _boolOption(Object? value, bool fallback) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

/// Builds one inline `chain` step, preserving its `spec` payload.
///
/// The inline `chain` option carries the same `{plugin, target, spec}` maps the
/// `zuraffa_make` MCP tool's `_stepFrom` reads — parsing them through
/// [parseStepToken] would drop `spec`, so a spec-bearing step (a `usecase`
/// needing `identityFields`/`phases`, a `di` payload, …) silently lost its
/// payload (zuraffa_codegen#124).
MakeStep _stepFromInline(Object? raw) {
  if (raw is! Map) {
    throw ArgumentError('each inline chain step must be a mapping');
  }
  final plugin = raw['plugin'];
  if (plugin is! String || plugin.isEmpty) {
    throw ArgumentError('an inline chain step needs a "plugin" id');
  }
  final target = raw['target'];
  if (target is! String && target != null) {
    throw ArgumentError('an inline chain step "target" must be a string');
  }
  final spec = raw['spec'];
  return MakeStep(
    plugin: plugin,
    target: target is String && target.isNotEmpty ? target : null,
    spec: spec is Map
        ? {for (final entry in spec.entries) '${entry.key}': entry.value}
        : const {},
  );
}
