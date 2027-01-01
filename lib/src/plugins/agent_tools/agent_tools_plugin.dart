/// The `agent_tools` plugin: emits the `@ZorphyIntent` command class, the
/// ephemeral `(Intent, ZfaContext)` use case, the paired test scaffold and the
/// neutral tool-pack descriptor for every tool an agent can mount.
///
/// The issue this plugin answers (`arrrrny/zuraffa_codegen#532`) is the gap
/// behind `arrrrny/zuraffa_browser_core#20`: `@ZorphyIntent` commands existed
/// only as `VpcIntent` descriptors consumed by the controller/presenter
/// forwarders, and nothing emitted the command classes as source or composed a
/// tool pack an agent host could mount. The emitted pack is deliberately
/// NEUTRAL: it names each tool, decodes the LLM's JSON arguments through the
/// intent's generated `fromWire` (the validation the issue asks for), and hands
/// execution to a `ZfaAgentToolExecutor` seam the host implements with its own
/// `ZfaContext`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../emitter_support.dart';
import '../../core/dart_reserved_words.dart';

part 'agent_tools_specs.dart';
part 'agent_tool_emitter_support.dart';
part 'agent_tool_command_emitters.dart';
part 'agent_tool_test_emitters.dart';

/// Emits intent commands, use cases, test scaffolds and pack descriptors.
class AgentToolsPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [packs].
  AgentToolsPlugin({required this.packs});

  /// The packs to emit.
  final List<AgentToolPackSpec> packs;

  /// Every problem across [packs]: per-pack problems plus cross-pack pack
  /// name/path and tool intent/use-case collisions.
  List<String> get _problems => [
    ...packs.expand((pack) => pack.problems),
    ...crossPackProblems(packs),
  ];

  @override
  String get id => 'agent_tools';

  @override
  String get name => 'Agent Tools Plugin';

  @override
  Set<Capability> get provides => {Capability.agentTools};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    final reasons = _problems;
    if (reasons.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(
      reasons,
      '${reasons.length} agent-tool pack problem(s)',
    );
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Fail closed even when a caller skipped `validate`: a plugin that planned
    // nothing would look like a successful no-op.
    final reasons = _problems;
    if (reasons.isNotEmpty) {
      throw ZfaMisuseError(
        reasons.join('; '),
        fixHint:
            'give every tool a unique identifier name and a description, and '
            'every pack at least one tool',
      );
    }

    final packageName = GenerationContext.packageNameOf(context.pubspec);
    final emitter = _AgentToolEmitter(
      packageName: packageName,
      coreVersion: context.lockedCoreVersion,
    );
    return GenerationPlan(
      operations: [
        if (packs.isNotEmpty)
          generatedFile(path: emitter.seamPath, spec: emitter.seamLibrary()),
        for (final pack in packs) ...[
          for (final tool in pack.tools) ...[
            generatedFile(
              path: tool.intentPath,
              spec: emitter.intentLibrary(tool),
            ),
            generatedFile(
              path: tool.useCasePath,
              spec: emitter.useCaseLibrary(pack, tool),
            ),
            generatedFile(
              path: emitter.useCaseTestPath(tool),
              spec: emitter.useCaseTestLibrary(pack, tool),
            ),
          ],
          generatedFile(path: pack.path, spec: emitter.packLibrary(pack)),
          generatedFile(
            path: emitter.packTestPath(pack),
            spec: emitter.packTestLibrary(pack),
          ),
        ],
      ],
    );
  }
}

/// Emits the libraries and test scaffolds an agent-tool pack is made of.
class _AgentToolEmitter {
  const _AgentToolEmitter({required this.packageName, this.coreVersion});

  final _PackageName packageName;

  /// The consumer's pinned `zuraffa_core` version, when known.
  final String? coreVersion;

  /// The pack-independent seam library every pack and use case shares.
  ///
  /// It is emitted once per plan: a package with two packs would otherwise
  /// declare `ZfaAgentToolExecutor` twice, and the two declarations are
  /// different types that cannot be passed to each other's use cases.
  String get seamPath => 'lib/src/domain/agent_tools/zfa_agent_tool.dart';
}
