/// The one seam behind the `zfa make` verb.
///
/// A make is **atomic and chainable**: every step is planned first, the whole
/// chain is ordered by capability, and a single [GenerationTransaction] commits
/// it — so a failing `usecase` step cannot leave an `entity` file behind
/// (zuraffa_codegen#124).
///
/// Capability closure is the default: `make state:Product --with-deps` pulls
/// the entity and use case it depends on and says so, because the registry
/// otherwise refuses with `MissingCapabilityException` and the operator has to
/// discover the graph by trial and error.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../cli/cli_runner.dart';
import '../core/builder/shared/naming.dart';
import '../core/context/file_system.dart';
import '../core/generation/generation_context.dart';
import '../core/plugin_system/capability.dart';
import '../core/plugin_system/default_registry.dart';
import '../core/plugin_system/plugin_registry.dart';
import '../core/transaction/file_operation.dart';
import '../core/transaction/generation_transaction.dart';
import '../core/transaction/pre_commit_pipeline.dart' show EmptyPlanException;
import 'check_sandbox.dart';
import 'make_step.dart';
import 'plugin_from_step.dart';

/// What one `zfa make` run produced.
class MakeOutcome {
  const MakeOutcome({
    required this.exitCode,
    required this.lines,
    this.operations = const [],
    this.diagnostics = const [],
  });

  /// The exit code the CLI maps straight onto the process.
  final int exitCode;

  /// Human-readable report lines (empty under `--json`).
  final List<String> lines;

  /// The planned operations, in commit order.
  final List<FileOperation> operations;

  /// `info:`-grade notes: synthesized dependencies, empty plans.
  final List<String> diagnostics;
}

/// Runs [steps] against [root].
Future<MakeOutcome> runMake({
  required List<MakeStep> steps,
  required String root,
  bool withDeps = true,
  bool check = false,
  bool dryRun = false,
  bool keepSandbox = false,
}) async {
  if (steps.isEmpty) {
    throw CliUsageException('no make steps given');
  }
  final registry = zfaDefaultRegistry();
  final diagnostics = <String>[];

  final closure = _withCapabilityClosure(
    steps,
    registry: registry,
    withDeps: withDeps,
    diagnostics: diagnostics,
    root: root,
  );
  final ordered = _order(closure.steps, registry: registry);

  final context = GenerationContext.create(
    root: root,
    options: GenerationOptions(dryRun: dryRun),
  );
  final transaction = GenerationTransaction(dryRun: dryRun);
  final operations = <FileOperation>[];

  for (final step in ordered) {
    // Publish what this run has already planned: a plugin plans before the
    // transaction commits, so a sibling step's file is not on disk yet
    // (zuraffa_codegen#500).
    context.store.set(plannedOutputPathsKey, <String>{
      for (final operation in operations) operation.path,
    });
    final plugin = pluginFromStep(step, root: root);
    final plan = await plugin.plan(context);
    // A closure-synthesized step exists only to satisfy a capability. When its
    // planned creates already exist on disk the capability is satisfied, so the
    // step is a no-op: re-planning it would make the atomic transaction roll
    // the whole run back on a conflict (zuraffa_codegen#540). An operator-named
    // step keeps the conflict semantics — an existing file there is an error.
    if (closure.synthesized.contains(step.plugin)) {
      final existing = _existingCreateTargets(
        plan.operations,
        context.fileSystem,
      );
      if (existing.isNotEmpty) {
        diagnostics.add(
          'reused existing ${step.label} '
          '(${existing.join(', ')} already on disk)',
        );
        continue;
      }
    }
    // Gate 1 — non-empty plan (zuraffa_codegen#126). A 0-op plan without a
    // per-plugin opt-in is a fail-closed misuse, not a silent success: the
    // typed EmptyPlanException carries the fix line the CLI funnel renders.
    if (plan.operations.isEmpty && plan.allowEmptyReason == null) {
      throw EmptyPlanException(pluginLabel: step.label);
    }
    if (plan.allowEmptyReason != null) {
      diagnostics.add(
        'plugin "${step.label}" emitted nothing: ${plan.allowEmptyReason}',
      );
    }
    for (final note in plan.diagnostics) {
      diagnostics.add('${step.label}: $note');
    }
    operations.addAll(plan.operations);
    for (final operation in plan.operations) {
      transaction.add(operation);
    }
  }

  if (check) {
    final outcome = await runCheckSandbox(
      root: root,
      operations: operations,
      keepSandbox: keepSandbox,
    );
    return MakeOutcome(
      exitCode: outcome.ok ? 0 : 1,
      lines: _checkLines(outcome, ordered: ordered, operations: operations),
      operations: operations,
      diagnostics: diagnostics,
    );
  }

  if (dryRun) {
    return MakeOutcome(
      exitCode: 0,
      lines: _planLines(ordered, operations, dryRun: true),
      operations: operations,
      diagnostics: diagnostics,
    );
  }

  final result = await transaction.commit(context.fileSystem);
  final lines = _planLines(ordered, result.operations, dryRun: false);
  for (final conflict in result.conflicts) {
    lines.add('conflict: $conflict');
  }
  for (final error in result.errors) {
    lines.add('error: $error');
  }
  return MakeOutcome(
    exitCode: result.success ? 0 : 1,
    lines: lines,
    operations: result.operations,
    diagnostics: diagnostics,
  );
}

List<String> _checkLines(
  CheckOutcome outcome, {
  required List<MakeStep> ordered,
  required List<FileOperation> operations,
}) => [
  'make --check: ${ordered.map((s) => s.label).join(' → ')}',
  '  ${operations.length} file(s) staged in a sandbox',
  if (outcome.sandboxPath != null) '  sandbox kept at ${outcome.sandboxPath}',
  outcome.ok ? 'check: OK' : 'check: FAILED',
  ...outcome.report.split('\n'),
];

List<String> _planLines(
  List<MakeStep> ordered,
  List<FileOperation> operations, {
  required bool dryRun,
}) {
  final lines = <String>[
    'make${dryRun ? ' --dry-run' : ''}: '
        '${ordered.map((s) => s.label).join(' → ')}',
  ];
  for (final operation in operations) {
    lines.add('  ${dryRun ? 'would write' : 'wrote'} ${operation.path}');
  }
  lines.add('${operations.length} file(s) ${dryRun ? 'planned' : 'written'}');
  return lines;
}

/// Adds the transitive capability closure of [steps].
///
/// The returned [synthesized] set names the plugins the closure added (never an
/// operator-named one), so the runner can treat an already-satisfied dependency
/// as a no-op instead of re-planning it (zuraffa_codegen#540).
({List<MakeStep> steps, Set<String> synthesized}) _withCapabilityClosure(
  List<MakeStep> steps, {
  required PluginRegistry registry,
  required bool withDeps,
  required List<String> diagnostics,
  String? root,
}) {
  if (!withDeps) {
    return (steps: steps, synthesized: const <String>{});
  }
  final providerByCapability = <Capability, String>{};
  final dependsById = <String, Set<Capability>>{};
  for (final plugin in registry.plugins) {
    dependsById[plugin.id] = plugin.dependsOn;
    for (final capability in plugin.provides) {
      providerByCapability[capability] = plugin.id;
    }
  }

  final byPlugin = {for (final step in steps) step.plugin: step};
  final synthesized = <String>[];
  final synthesizedPlugins = <String>{};
  final queue = [...steps];
  while (queue.isNotEmpty) {
    final step = queue.removeLast();
    for (final capability in dependsById[step.plugin] ?? const <Capability>{}) {
      final provider = providerByCapability[capability];
      if (provider == null || byPlugin.containsKey(provider)) continue;
      final target = dependencyTargetFor(providerId: provider, step: step);
      // A dependency whose artifact already exists is reused, never re-planned:
      // re-emitting it conflicts with the existing declaration and rolls the
      // whole atomic step back (arrrrny/zuraffa_codegen#540).
      if (root != null && target != null && _artifactExists(provider, target, root)) {
        diagnostics.add('reused existing $provider:$target (--with-deps)');
        continue;
      }
      final added = MakeStep(plugin: provider, target: target);
      byPlugin[provider] = MakeStep(
        plugin: added.plugin,
        target: added.target,
        spec: synthesizedSpecFor(added),
      );
      synthesized.add(added.label);
      synthesizedPlugins.add(provider);
      queue.add(byPlugin[provider]!);
    }
  }
  if (synthesized.isNotEmpty) {
    diagnostics.add(
      'added transitive dependency ${synthesized.join(', ')} (--with-deps)',
    );
  }
  return (steps: [...byPlugin.values], synthesized: synthesizedPlugins);
}

/// The planned create targets of [operations] that already exist on disk.
///
/// Only `create` operations count: an `update`/`append`/`delete` was planned
/// from a file the planner already read, so it is not a conflict.
List<String> _existingCreateTargets(
  List<FileOperation> operations,
  FileSystem fileSystem,
) => [
  for (final operation in operations)
    if (operation.type == FileOperationType.create &&
        fileSystem.existsSync(operation.path))
      operation.path,
];

/// Whether the artifact a synthesized [plugin] step for [target] would emit is
/// already on disk under [root].
bool _artifactExists(String plugin, String target, String root) {
  if (plugin != 'entity') return false;
  final snake = snakeCase(target);
  return File(
    p.join(root, 'lib', 'src', 'domain', 'entities', snake, '$snake.dart'),
  ).existsSync();
}

/// Orders [steps] by the registry's topological order.
List<MakeStep> _order(
  List<MakeStep> steps, {
  required PluginRegistry registry,
}) {
  final rank = <String, int>{};
  final ordered = registry.ordered();
  for (var i = 0; i < ordered.length; i++) {
    rank[ordered[i].id] = i;
  }
  final indexed = [
    for (var i = 0; i < steps.length; i++) (index: i, step: steps[i]),
  ];
  indexed.sort((a, b) {
    final ra = rank[a.step.plugin] ?? 1 << 20;
    final rb = rank[b.step.plugin] ?? 1 << 20;
    if (ra != rb) return ra.compareTo(rb);
    return a.index.compareTo(b.index);
  });
  return [for (final entry in indexed) entry.step];
}

/// The remediation hint for a failed make, shared by the text and `--json`
/// paths so machine output carries the same fix line a human sees.
String makeFixLine({required bool check}) => check
    ? 'fix the emitter so the emitted slice compiles '
          '(zuraffa_codegen#121, #122, #123)'
    : 'inspect the errors above and re-run `zfa make --dry-run`';

/// Renders a [MakeOutcome] as the machine-readable `--json` payload.
String makeOutcomeJson(MakeOutcome outcome, {required bool check}) =>
    const JsonEncoder.withIndent('  ').convert({
      'success': outcome.exitCode == 0,
      'exitCode': outcome.exitCode,
      'operations': [
        for (final operation in outcome.operations) operation.path,
      ],
      'diagnostics': outcome.diagnostics,
      'report': outcome.lines,
      if (outcome.exitCode != 0) 'fix': makeFixLine(check: check),
    });
