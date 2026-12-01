/// What a plugin is handed when it is validated: the run's config plus the
/// capability set it can expect to be satisfied.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';

import 'capability.dart';

/// The context passed to [ZuraffaCodegenPlugin.validate].
///
/// Carries the generation context plus the capabilities the registry
/// resolved for this run, so a plugin can reject a missing dependency at
/// validation time instead of failing halfway through `plan`.
class PluginContext {
  const PluginContext({required this.generation, required this.capabilities});

  /// The session being generated.
  final GenerationContext generation;

  /// Every capability provided by a plugin registered for this run.
  final Set<Capability> capabilities;

  /// Whether [capability] is provided by some registered plugin.
  bool provides(Capability capability) => capabilities.contains(capability);
}
