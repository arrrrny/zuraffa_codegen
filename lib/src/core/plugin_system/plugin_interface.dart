/// The typed plugin contract: capabilities in, [GenerationPlan] out.
///
/// A plugin never writes to disk. It declares the capabilities it provides
/// and needs, then produces a plan of [FileOperation]s; the
/// [GenerationTransaction] owns the write. That split is what makes a
/// generation run atomic and a plugin testable without a temp directory.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

import 'capability.dart';
import 'plugin_context.dart';
import 'plugin_lifecycle.dart';

/// What one plugin contributes to a generation run: the files it wants to
/// write, plus any diagnostics it wants surfaced.
class GenerationPlan {
  const GenerationPlan({
    this.operations = const [],
    this.diagnostics = const [],
    this.allowEmptyReason,
  });

  /// The staged file mutations this plugin contributes.
  final List<FileOperation> operations;

  /// Human-readable notes (warnings, skipped inputs) for the run report.
  final List<String> diagnostics;

  /// The reason this plugin legitimately emits nothing (Gate 1 opt-in,
  /// zuraffa_codegen#126). When non-null, an empty [operations] list is a
  /// declared no-op rather than a fail-closed misuse; the reason lands in the
  /// run report. When null, an empty plan is refused with
  /// [EmptyPlanException].
  final String? allowEmptyReason;
}

/// The contract every generation plugin implements.
///
/// [plan] is pure: it reads the tree through the session's `FileSystem` and
/// returns operations, but never writes. [generate] runs after the atomic
/// commit, for work that must observe the committed tree. [verify] runs
/// last and reports problems as a [ValidationResult] — a failed verify is a
/// red run, not a silent pass.
abstract class ZuraffaCodegenPlugin {
  /// Stable identifier, unique within a registry.
  String get id;

  /// Human-readable name, for reports.
  String get name;

  /// Capabilities this plugin provides to the plugins after it.
  Set<Capability> get provides;

  /// Capabilities that must be planned before this plugin's `plan` runs.
  Set<Capability> get dependsOn => const {};

  /// Validate the plugin's configuration against [context].
  Future<ValidationResult> validate(PluginContext context) async =>
      ValidationResult.success();

  /// Produce the file operations this plugin contributes.
  Future<GenerationPlan> plan(GenerationContext context) async =>
      const GenerationPlan();

  /// Observe the committed tree; a failure here is a red run.
  Future<void> generate(GenerationContext context) async {}

  /// Assert the committed tree matches what the plugin intended.
  Future<ValidationResult> verify(GenerationContext context) async =>
      ValidationResult.success();
}
