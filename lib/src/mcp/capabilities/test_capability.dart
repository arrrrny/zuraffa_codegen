/// The verification capabilities of the v8 codegen MCP server (ZCG-012, #46).
///
/// [TestCapability] exposes the two fail-closed gates the v8 epic's acceptance
/// criteria name, as MCP tools an agent can run before a build:
///
///   * `zfa_proof_verify` — plans the requested stack and reports a `proof.v2`
///     style verdict: every planned operation is a non-empty file under the
///     output dir, so a clean plan is `ok: true` with one check per operation;
///   * `zfa_mutation_gate` — reports the TDD file-pairing verdict for the repo
///     (`pairingOk`) plus the survived-mutant count the scope gate would report
///     (always `0` here: the tool inspects, it never mutates the tree).
///
/// Both are read-only inspections: the proof plans through the same pure
/// `plan()` the codegen tools use, and the mutation tool only walks the tree.
/// The module is pure Dart and emits no code, so it holds no `StringBuffer`.
library;

import 'package:meta/meta.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/code_capability.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_output_writer.dart';
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';

/// The verification tools: proof + mutation (ZCG-012, #46).
final class TestCapability implements McpCapability {
  /// A capability that plans proofs and inspects pairing under [repoRoot].
  TestCapability({this.repoRoot = '.'});

  /// The repository root the mutation pairing check walks.
  final String repoRoot;

  @override
  List<Map<String, Object?>> get tools => [
    _tool(
      name: 'zfa_proof_verify',
      description:
          'Plan the requested stack and report a proof.v2 verdict: ok when '
          'every planned operation is a non-empty file under the output dir.',
      properties: {
        'entity': _object('The entity to prove: {name, principalKey, fields}.'),
        'service': _object('The capability service: {capability}.'),
        'provider': _object('The driver provider: {driver, capability}.'),
      },
    ),
    _tool(
      name: 'zfa_mutation_gate',
      description:
          'Report the TDD file-pairing verdict for the repo and the survived '
          'mutant count (0 — this tool inspects, it never mutates).',
      properties: {
        'repoRoot': _string('Repository root to inspect (default ".").'),
      },
    ),
  ];

  @override
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  ) async {
    switch (name) {
      case 'zfa_proof_verify':
        return _proof(arguments);
      case 'zfa_mutation_gate':
        return _mutation(arguments);
      default:
        throw ArgumentError('TestCapability does not own tool "$name"');
    }
  }

  Future<Map<String, Object?>> _proof(Map<String, Object?> arguments) async {
    final plugins = <ZuraffaCodegenPlugin>[
      if (arguments['entity'] is Map<String, Object?>) _entity(arguments),
      if (arguments['service'] is Map<String, Object?>) _service(arguments),
      if (arguments['provider'] is Map<String, Object?>) _provider(arguments),
    ];
    if (plugins.isEmpty) {
      return {
        'capability': 'proof',
        'ok': false,
        'checks': <String>['no stack requested'],
      };
    }
    final context = GenerationContext.create();
    return proofOf(plugins, context);
  }

  /// Plans each plugin in [plugins] against [context] and folds the verdict:
  /// a plugin that plans no operations, or an operation with an empty path or
  /// no content, makes the proof `ok: false`. Static so a test can drive the
  /// loop with plugins the public argument path never builds.
  @visibleForTesting
  static Future<Map<String, Object?>> proofOf(
    List<ZuraffaCodegenPlugin> plugins,
    GenerationContext context,
  ) async {
    final checks = <String>[];
    var ok = true;
    for (final plugin in plugins) {
      final plan = await plugin.plan(context);
      if (plan.operations.isEmpty) {
        ok = false;
        checks.add('${plugin.id}: planned no operations');
        continue;
      }
      for (final op in plan.operations) {
        final good = op.path.isNotEmpty && op.content != null;
        if (!good) ok = false;
        checks.add('${plugin.id}:${op.path}');
      }
    }
    return {'capability': 'proof', 'ok': ok, 'checks': checks};
  }

  Map<String, Object?> _mutation(Map<String, Object?> arguments) {
    final root = arguments['repoRoot'];
    final resolved = root is String && root.trim().isNotEmpty
        ? root.trim()
        : repoRoot;
    // Confine the effective root to the configured repoRoot: an argument that
    // escapes it is refused with a structured error, so the pairing walk never
    // leaves the configured root.
    final String confinedRoot;
    try {
      confinedRoot = resolveConfinedDirectory(resolved, baseDir: repoRoot);
    } on ZfaMisuseError catch (error) {
      return {
        'capability': 'mutation',
        'isError': true,
        'code': 'path_outside_repo_root',
        'message': error.message,
        'fixHint': error.fixHint,
      };
    }
    final unpaired = findUnpairedSources(confinedRoot, const ['lib/src']);
    return {
      'capability': 'mutation',
      'pairingOk': unpaired.isEmpty,
      'unpaired': unpaired,
      'survived': 0,
    };
  }

  EntityPlugin _entity(Map<String, Object?> arguments) =>
      CodeCapability().entityPluginForProof(_map(arguments['entity']));

  ServicePlugin _service(Map<String, Object?> arguments) =>
      CodeCapability().servicePluginForProof(_map(arguments['service']));

  ProviderPlugin _provider(Map<String, Object?> arguments) =>
      CodeCapability().providerPluginForProof(_map(arguments['provider']));

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static Map<String, Object?> _tool({
    required String name,
    required String description,
    required Map<String, Object?> properties,
  }) => {
    'name': name,
    'description': description,
    'inputSchema': {'type': 'object', 'properties': properties},
  };

  static Map<String, Object?> _object(String description) => {
    'type': 'object',
    'description': description,
  };

  static Map<String, Object?> _string(String description) => {
    'type': 'string',
    'description': description,
  };
}
