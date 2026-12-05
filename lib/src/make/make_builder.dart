/// The `build.yaml` adapter over the one `MakeRunner` seam.
///
/// `dart run build_runner build` is the third thin adapter (with `bin/zfa` and
/// the `zuraffa_make` MCP tool) over [runMake] — not a second implementation.
/// The builder reads a saved chain (a `*.chain.yaml` input, or the
/// `chainFile`/`chain` option) and runs the make against the package root, so
/// the files land exactly as `zfa make --all --from chain.yaml` writes them
/// (zuraffa_codegen#124).
library;

import 'dart:io';

import 'package:build/build.dart';

import 'chain_file.dart';
import 'make_runner.dart';
import 'make_step.dart';

/// The signature the builder drives — [runMake] by default, injectable so a
/// test proves the seam is invoked without touching the disk.
typedef MakeRunnerCall =
    Future<MakeOutcome> Function({
      required List<MakeStep> steps,
      required String root,
      bool withDeps,
      bool check,
      bool dryRun,
      bool keepSandbox,
    });

/// A `build_runner` builder that runs one saved make chain.
class MakeBuilder implements Builder {
  /// Creates a builder for [steps], run against [root] through [runner].
  MakeBuilder({required this.steps, this.root = '.', MakeRunnerCall? runner})
    : _runner = runner ?? runMake;

  final List<MakeStep> steps;
  final String root;
  final MakeRunnerCall _runner;

  @override
  Map<String, List<String>> get buildExtensions => const {
    '.yaml': ['.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    // Drive the one MakeRunner seam for real. `build_to: cache` keeps
    // build_runner from tracking the generated tree as source outputs, so the
    // make writes the files into the consumer's own `lib/` exactly as
    // `zfa make --all --from` does.
    await _runner(steps: steps, root: root);
  }
}

/// The `BuilderFactory` `build.yaml` names: it reads the chain from the
/// builder options and returns a [MakeBuilder].
///
/// `chainFile` is resolved against the process working directory (the package
/// root `build_runner` runs in) and its directory becomes the make root, so a
/// `build_to: cache` builder still writes the generated files into the
/// consumer's own `lib/` — exactly where `zfa make --all --from` puts them.
Builder makeBuilder(BuilderOptions options) {
  final rootOpt = options.config['root'];
  final chainFile = options.config['chainFile'];
  final inline = options.config['chain'];
  final List<MakeStep> steps;
  String root;
  if (chainFile is String && chainFile.isNotEmpty) {
    final file = File(chainFile).absolute;
    if (!file.existsSync()) {
      throw ArgumentError('chainFile not found: $chainFile');
    }
    steps = parseChainYaml(file.readAsStringSync());
    root = file.parent.path;
  } else if (inline is List) {
    steps = [for (final raw in inline) _stepFromInline(raw)];
    root = '.';
  } else {
    throw ArgumentError('makeBuilder needs a "chainFile" or "chain" option');
  }
  if (rootOpt is String && rootOpt.isNotEmpty) root = rootOpt;
  return MakeBuilder(steps: steps, root: root);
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
