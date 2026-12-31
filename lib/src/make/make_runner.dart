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

import '../cli/cli_runner.dart';
import '../cli/exit_protocol.dart';
import '../core/context/file_system.dart';
import '../core/generation/generation_context.dart';
import '../core/plugin_system/capability.dart';
import '../core/plugin_system/default_registry.dart';
import '../core/plugin_system/plugin_interface.dart';
import '../core/plugin_system/plugin_registry.dart';
import '../core/transaction/file_operation.dart';
import '../core/transaction/generation_transaction.dart';
import '../core/transaction/pre_commit_pipeline.dart' show EmptyPlanException;
import '../plugins/mock/port_spec.dart';
import '../proof/receipt_verifier.dart';
import 'check_sandbox.dart';
import 'make_step.dart';
import 'plugin_from_step.dart';
import 'port_spec_resolver.dart';
import 'type_library_resolver.dart';

export 'make_step.dart' show MakeOutcome, makeFixLine, makeOutcomeJson;

/// Resolves the plugin for one make step.
///
/// The default is [pluginFromStep]; a test injects a stub to pin runner
/// behaviour (reuse, diagnostics) that the real registry cannot produce in a
/// single scenario.
typedef MakePluginResolver = ZuraffaCodegenPlugin Function(
  MakeStep step, {
  String? root,
  Map<String, PortSpec> ports,
});

/// Runs [steps] against [root].
///
/// [force] re-emits over files that already exist: a planned create whose
/// target is on disk becomes an update pinned to the current content
/// (zuraffa_codegen#731), so re-running a generator repairs an existing
/// artifact instead of conflicting with it.
Future<MakeOutcome> runMake({
  required List<MakeStep> steps,
  required String root,
  bool withDeps = true,
  bool check = false,
  bool dryRun = false,
  bool keepSandbox = false,
  bool force = false,
  MakePluginResolver pluginResolver = pluginFromStep,
}) async {
  if (steps.isEmpty) {
    throw CliUsageException('no make steps given');
  }
  final registry = zfaDefaultRegistry();
  final diagnostics = <String>[];

  final context = GenerationContext.create(
    root: root,
    options: GenerationOptions(dryRun: dryRun, force: force),
  );
  // Resolve capability ports once: the closure and the wiring both read the
  // verdict (a port must not synthesize an entity dependency).
  final ports = await resolveMockPorts(
    targets: [
      for (final step in steps)
        if (step.plugin == 'mock' && step.target != null) step.target!,
    ],
    root: root,
  );
  final closure = await _withCapabilityClosure(
    steps,
    registry: registry,
    withDeps: withDeps,
    root: root,
    ports: ports,
  );
  final ordered = _order(closure.steps, registry: registry);
  final packageName = GenerationContext.packageNameOf(context.pubspec);

  final transaction = GenerationTransaction(
    dryRun: dryRun,
    extensionPlanner: ReceiptWriter.plan,
  );
  final operations = <FileOperation>[];

  for (final step in ordered) {
    // Publish what this run has already planned: a plugin plans before the
    // transaction commits, so a sibling step's file is not on disk yet
    // (zuraffa_codegen#500).
    context.store.set(plannedOutputPathsKey, <String>{
      for (final operation in operations) operation.path,
    });
    final plugin = pluginResolver(step, root: root, ports: ports);
    final plan = await plugin.plan(context);
    // A closure-synthesized step exists only to satisfy a capability. Its
    // planned creates that already exist on disk are dropped operation by
    // operation: re-emitting one would make the atomic transaction roll the
    // whole run back on a conflict (zuraffa_codegen#540), while the remaining
    // operations still repair a half-generated artifact. An operator-named
    // step keeps the conflict semantics — an existing file there is an error.
    var plannedOperations = plan.operations;
    var fullyReused = false;
    if (closure.synthesized.contains(step.plugin)) {
      // A synthesized entity the consumer already declares elsewhere in its
      // tree is a reference, not a second declaration: skip the step entirely.
      // When the declaration IS the library this step would write, the step
      // stays so a half-generated entity still gets its missing paired test
      // (zuraffa_codegen#1249, #543).
      final declaredUri = step.plugin == 'entity'
          ? closure.declaredTypes[step.target]
          : null;
      if (declaredUri != null &&
          !_plansDeclaredLibrary(plannedOperations, declaredUri, packageName)) {
        diagnostics.add(
          'reused existing entity:${step.target} declared at $declaredUri '
          '(--with-deps)',
        );
        continue;
      }
      final existing = _existingCreateTargets(
        plannedOperations,
        context.fileSystem,
      );
      if (existing.isNotEmpty) {
        diagnostics.add('reused existing ${step.label} (--with-deps)');
        // Reuse is per artifact, never per step (zuraffa_codegen#543): an
        // entity library that exists while its paired test does not must
        // still emit the test. Drop only the creates already on disk, and
        // keep the plan's other operations and diagnostics.
        plannedOperations = [
          for (final operation in plannedOperations)
            if (!(operation.type == FileOperationType.create &&
                existing.contains(operation.path)))
              operation,
        ];
        fullyReused = plannedOperations.isEmpty;
      } else {
        diagnostics.add(
          'added transitive dependency ${step.label} (--with-deps)',
        );
      }
    }
    // Gate 1 — non-empty plan (zuraffa_codegen#126). A 0-op plan without a
    // per-plugin opt-in is a fail-closed misuse, not a silent success: the
    // typed EmptyPlanException carries the fix line the CLI funnel renders.
    // A fully-reused closure step is the runner's own declared no-op: its
    // artifacts exist, so it is not an empty plan (zuraffa_codegen#547).
    if (!fullyReused &&
        plannedOperations.isEmpty &&
        plan.allowEmptyReason == null) {
      throw EmptyPlanException(pluginLabel: step.label);
    }
    if (!fullyReused && plan.allowEmptyReason != null) {
      diagnostics.add(
        'plugin "${step.label}" emitted nothing: ${plan.allowEmptyReason}',
      );
    }
    for (final note in plan.diagnostics) {
      diagnostics.add('${step.label}: $note');
    }
    // `--force` turns the conflict an existing artifact would raise into the
    // update it means: re-emit the file over what is on disk (#731).
    final staged = force
        ? await _forceExistingCreates(plannedOperations, context.fileSystem)
        : plannedOperations;
    operations.addAll(staged);
  }

  // A plugin may supersede an operation it staged in an earlier step of this
  // same run (the DI composition: step 1 creates it, step 2 merges into it;
  // the batch commits once, so the runner swaps the staged operation for the
  // fully merged content before the transaction validates — a second operation
  // on the path would be a duplicate it rejects). Applies per-run from the
  // store; a run with no pending replacements is a no-op.
  _applyPendingReplacements(context, operations);
  for (final operation in operations) {
    transaction.add(operation);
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
    exitCode: result.success
        ? ExitProtocol.success
        : result.conflicts.isNotEmpty && result.errors.isEmpty
        ? ExitProtocol.conflict
        : ExitProtocol.failure,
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
/// operator-named one), so the runner can decide from the step's own planned
/// operations whether a dependency is already satisfied instead of re-planning
/// it (zuraffa_codegen#540).
Future<
  ({
    List<MakeStep> steps,
    Set<String> synthesized,
    Map<String, String> declaredTypes,
  })
>
_withCapabilityClosure(
  List<MakeStep> steps, {
  required PluginRegistry registry,
  required bool withDeps,
  required String root,
  Map<String, PortSpec> ports = const <String, PortSpec>{},
}) async {
  if (!withDeps) {
    return (
      steps: steps,
      synthesized: const <String>{},
      declaredTypes: const <String, String>{},
    );
  }
  final providerByCapability = <Capability, String>{};
  final dependsById = <String, Set<Capability>>{};
  for (final plugin in registry.plugins) {
    dependsById[plugin.id] = plugin.dependsOn;
    for (final capability in plugin.provides) {
      // A shared capability (ui) has several providers and they compose for
      // ordering, but a synthesized dependency is ONE concrete step: the
      // first registered provider is the primary one (controller before
      // tui), so a view's closure keeps its controller -> state -> entity
      // chain instead of being hijacked by the last ui provider.
      providerByCapability.putIfAbsent(capability, () => plugin.id);
    }
  }

  // Keep every caller-supplied step in input order: keying the closure by
  // plugin id silently dropped an earlier step whenever a chain declared the
  // same plugin twice (two `entity:` steps, two `usecase:` steps,
  // zuraffa_codegen#2030). Synthesized dependencies are appended, never
  // substituted for an explicit step.
  final orderedSteps = <MakeStep>[...steps];
  // Explicit providers: never synthesize over a plugin the operator named.
  final presentPlugins = <String>{for (final step in steps) step.plugin};
  // Every supplied dependency key (explicit or synthesized), so one
  // (plugin, target) is emitted once even when several capabilities resolve to
  // it.
  final presentKeys = <(String, String?)>{
    for (final step in steps) (step.plugin, step.target),
  };
  final synthesizedPlugins = <String>{};
  final declaredTypes = <String, String>{};
  final queue = [...steps];
  while (queue.isNotEmpty) {
    final step = queue.removeLast();
    for (final capability in dependsById[step.plugin] ?? const <Capability>{}) {
      final provider = providerByCapability[capability];
      // An operator-named provider is never replaced by a synthesized one;
      // synthesized providers live in presentKeys (per target), not here, so a
      // chain needing two different entities still synthesizes both
      // (zuraffa_codegen#2030).
      if (provider == null || presentPlugins.contains(provider)) continue;
      // A port is not an entity: never synthesize `entity:<Port>` for it.
      if (provider == 'entity' &&
          step.plugin == 'mock' &&
          step.target != null &&
          ports.containsKey(step.target)) {
        continue;
      }
      final target = dependencyTargetFor(providerId: provider, step: step);
      if (presentKeys.contains((provider, target))) continue;
      // The consumer's own tree decides whether the entity dependency is
      // already satisfied: a type it declares is referenced by the generated
      // use case, never re-emitted under the generator's default path
      // (zuraffa_codegen#1249).
      final declaredPayload = <String, Object?>{};
      if (provider == 'entity' && target != null) {
        final declared = (await TypeLibraryResolver(
          root: root,
        ).resolve([target])).imports[target];
        if (declared != null) {
          declaredTypes[target] = declared;
          // The synthesized step would otherwise carry the `id` defaults, and
          // the paired test kept for a reused entity (#543) would pin `id` on
          // an entity that declares another principal key (arrrrny/zuraffa#2558).
          declaredPayload.addAll(declaredEntityPayload(root, declared, target));
        }
      }
      final added = MakeStep(plugin: provider, target: target);
      // Path-shaping keys are the operator's intent for the whole feature
      // directory, so a synthesized sibling lands beside the artifact that
      // pulled it in instead of drifting back to the default layout
      // (zuraffa_codegen#637).
      final carried = <String, Object?>{
        for (final key in const [
          'outputRoot',
          'feature',
          'entityPath',
          'intentsPath',
          'usecaseRoot',
        ])
          if (step.spec.containsKey(key)) key: step.spec[key],
        // `intents` means something different per plugin: the VPC intent
        // schema only on a `state` step, entity intents everywhere else, so
        // carrying it into every synthesized dependency would leak the VPC
        // schema into an `entity:` step (zuraffa_codegen#641).
        if (provider == 'state' && step.spec.containsKey('intents'))
          'intents': step.spec['intents'],
      };
      final synthesized = MakeStep(
        plugin: added.plugin,
        target: added.target,
        spec: {
          ...synthesizedSpecFor(added),
          if (provider == 'entity') ...declaredPayload,
          // The operator's own principalKey/fields are the entity's real
          // surface when nothing was declared to recover; forwarding them keeps
          // a closure-synthesized entity the one the operator described instead
          // of the `id` defaults (issue #2215: the closure dropped them).
          if (provider == 'entity' && declaredPayload.isEmpty)
            ..._forwardedEntityPayload(step),
          ...carried,
        },
      );
      orderedSteps.add(synthesized);
      presentKeys.add((provider, target));
      synthesizedPlugins.add(provider);
      queue.add(synthesized);
    }
  }
  return (
    steps: orderedSteps,
    synthesized: synthesizedPlugins,
    declaredTypes: declaredTypes,
  );
}

/// The `principalKey`/`fields` an operator-named step declares for the entity
/// its capability closure synthesizes, or an empty map when the step declares
/// neither (the entity plugin's `id` defaults then apply). Forwarded only when
/// no declaration was recovered, so an existing entity's real surface wins
/// (issue #2215).
Map<String, Object?> _forwardedEntityPayload(MakeStep step) {
  final forwarded = <String, Object?>{};
  final principalKey = step.spec['principalKey'];
  final fields = step.spec['fields'];
  if (principalKey != null) forwarded['principalKey'] = principalKey;
  if (fields != null) forwarded['fields'] = fields;
  return forwarded;
}

/// Whether [operations] write the library [declaredUri] names.
///
/// The URI is a `package:` URI of the consumer's own package ([packageName]),
/// so the library is `lib/<path after the package name>`.
bool _plansDeclaredLibrary(
  List<FileOperation> operations,
  String declaredUri,
  String? packageName,
) {
  if (packageName == null) return false;
  for (final operation in operations) {
    if (operation.type != FileOperationType.create) continue;
    if (!operation.path.startsWith('lib/')) continue;
    if (declaredUri == 'package:$packageName/${operation.path.substring(4)}') {
      return true;
    }
  }
  return false;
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

/// Re-targets every planned create whose file already exists as an update.
///
/// `--force` means "re-emit over what is there" (#731), and an update is the
/// operation that says so: it carries the content it found as
/// [FileOperation.previousContent], so a failed batch rolls back to the old
/// file. A forced create would commit the new bytes but its rollback deletes
/// the path, destroying the artifact it just overwrote. A path that does not
/// exist (or is a directory, which the old conflict report named) keeps its
/// create.
Future<List<FileOperation>> _forceExistingCreates(
  List<FileOperation> operations,
  FileSystem fileSystem,
) async {
  final forced = <FileOperation>[];
  for (final operation in operations) {
    if (operation.type == FileOperationType.create &&
        !fileSystem.isDirectorySync(operation.path) &&
        await fileSystem.exists(operation.path)) {
      forced.add(
        FileOperation.update(
          path: operation.path,
          content: operation.content ?? '',
          previousContent: await fileSystem.read(operation.path),
          force: true,
        ),
      );
    } else {
      forced.add(operation);
    }
  }
  return forced;
}

/// Replaces each staged operation the store registered as superseded, keeping
/// the operation's position and type: a pending create becomes a create with
/// the merged content, a pending update an update with the same rollback
/// baseline. A path with no staged operation gets the content as a create.
/// This is what lets the DI composition merge into the single staged create
/// the batch commits (review finding 1 on PR 2563).
void _applyPendingReplacements(
  GenerationContext context,
  List<FileOperation> operations,
) {
  final replacements = context.store.getOrNull<Map<String, String>>(
    pendingPathReplacementsKey,
  );
  if (replacements == null || replacements.isEmpty) return;
  for (final entry in replacements.entries) {
    final index = operations.indexWhere((op) => op.path == entry.key);
    if (index == -1) {
      operations.add(
        FileOperation.create(path: entry.key, content: entry.value),
      );
      continue;
    }
    final existing = operations[index];
    operations[index] = switch (existing.type) {
      FileOperationType.create => FileOperation.create(
        path: entry.key,
        content: entry.value,
      ),
      FileOperationType.update => FileOperation.update(
        path: entry.key,
        content: entry.value,
        // Every update op carries a non-null previousContent by construction
        // (the factory requires it), so this is a sound downcast: the
        // replacement keeps the same rollback baseline.
        previousContent: existing.previousContent!,
      ),
      FileOperationType.append => existing,
      FileOperationType.delete => existing,
    };
  }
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
