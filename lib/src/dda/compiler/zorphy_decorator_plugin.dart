/// The DDA pipeline as a `ZuraffaCodegenPlugin` (ZCG-008 / issue #42).
///
/// This is the seam that lets the 6-stage [BuildPipeline] run inside the
/// kernel's plugin lifecycle: [plan] contributes the generated-file operations
/// to the run's atomic transaction (it never writes), and [verify] confirms the
/// committed tree is present.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_lifecycle.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';

/// Bridges the DDA [BuildPipeline] into the plugin system.
class ZorphyDecoratorPlugin extends ZuraffaCodegenPlugin {
  ZorphyDecoratorPlugin({BuildPipeline? pipeline})
    : _pipeline = pipeline ?? BuildPipeline();

  final BuildPipeline _pipeline;

  @override
  String get id => 'dda.zorphy.decorator';

  @override
  String get name => 'Zorphy Decorator DDA';

  @override
  Set<Capability> get provides => <Capability>{Capability.di};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final plan = await _pipeline.plan(context);
    return GenerationPlan(
      operations: plan.operations,
      diagnostics: <String>[
        'DDA scanned ${plan.scanned.length} declaration(s); '
            'emitted ${plan.outputs.length} file(s)',
        for (final annotation in plan.dispatch.undispatched)
          'undispatched DDA annotation: $annotation',
      ],
    );
  }

  @override
  Future<ValidationResult> verify(GenerationContext context) async {
    final plan = await _pipeline.plan(context);
    final missing = <String>[];
    for (final path in plan.operations.map((op) => op.path)) {
      if (!await context.fileSystem.exists(path)) missing.add(path);
    }
    if (missing.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(
      missing.map((path) => 'missing generated file: $path').toList(),
    );
  }
}
