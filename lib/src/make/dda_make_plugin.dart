/// One DDA emitter as a `zfa make` step (zuraffa_codegen#1405).
///
/// The DDA compiler already owns the durable-task emitter
/// (`DurableDdaPlugin`, id `dda.durable`) and [BuildPipeline] already
/// dispatches it, but no CLI command routed to that pipeline, so a consumer
/// could not run the emitter at all. This adapter is that route: it runs the
/// shared pipeline restricted to one [DdaPlugin] over the session's source
/// tree and contributes the colocated `<task>_usecase.dart` operations to the
/// make transaction.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/compiler/plugin_discovery.dart';

/// Runs [plugin] through the DDA [BuildPipeline] as one make step.
///
/// The scan tree is the session's output directory (`lib/src` for the CLI), so
/// a declaration anywhere under the consumer's source tree is found and its
/// generated file lands beside it.
class DdaMakePlugin extends ZuraffaCodegenPlugin {
  /// Creates the step adapter for [plugin].
  DdaMakePlugin({required this.plugin})
    : _pipeline = BuildPipeline(
        discovery: PluginDiscovery(only: <String>{plugin.id}),
      );

  /// The DDA emitter this step runs.
  final DdaPlugin plugin;

  final BuildPipeline _pipeline;

  @override
  String get id => plugin.id;

  @override
  String get name => 'DDA ${plugin.id}';

  @override
  Set<Capability> get provides => const <Capability>{};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final plan = await _pipeline.plan(context);
    return GenerationPlan(
      operations: plan.operations,
      // `plan.dispatch.undispatched` is not a diagnostic here: the step runs
      // ONE emitter, so every entry is an annotation another DDA plugin owns
      // (the scanner only records the known DDA set) and a healthy consumer
      // tree would print a pile of ominous lines for nothing.
      diagnostics: <String>[
        'DDA ${plugin.id} scanned ${plan.scanned.length} declaration(s); '
            'emitted ${plan.outputs.length} file(s)',
      ],
      // A scan that finds no annotated declaration is a declared no-op, not a
      // fail-closed empty plan: the step names a tree, not one artifact.
      allowEmptyReason: plan.operations.isEmpty
          ? 'no @${plugin.annotations.join(' / @')} declaration under '
                '${context.outputDir}'
          : null,
    );
  }
}
