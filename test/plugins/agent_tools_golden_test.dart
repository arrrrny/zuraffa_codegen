import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the agent-tools plugin (issue #2099).
///
/// The agent-tools plugin emits a tool pack (library + test) per
/// `AgentToolPackSpec` through its real `plan` path. Two cases: a two-tool pack
/// (happy) and a single replay-safe tool (edge — the replaySafe annotation).
void main() {
  const pack = AgentToolPackSpec(
    name: 'ZuraffaBrowserToolPack',
    agent: 'zuraffa_browser',
    description: 'The neutral browser tool pack.',
    tools: [
      AgentToolSpec(
        name: 'browser_open',
        description: 'Open a URL in a new tab.',
        arguments: [PatternField(name: 'url', type: 'String')],
        outputType: 'String',
      ),
      AgentToolSpec(
        name: 'browser_snapshot',
        description: 'Read the page as text.',
      ),
    ],
  );

  const replayable = AgentToolPackSpec(
    name: 'Pack',
    agent: 'agent',
    description: 'd',
    tools: [
      AgentToolSpec(name: 'ping', description: 'Ping.', replaySafe: true),
    ],
  );

  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — two-tool pack emits the library and its test', () async {
    await recordGoldenPlan(
      plugin: 'agent_tools',
      caseName: 'happy',
      emit: () async =>
          (await AgentToolsPlugin(packs: const [pack]).plan(context()))
              .operations,
    );
  });

  test('edge — a single replay-safe tool emits with replaySafe set', () async {
    await recordGoldenPlan(
      plugin: 'agent_tools',
      caseName: 'edge',
      emit: () async =>
          (await AgentToolsPlugin(packs: const [replayable]).plan(context()))
              .operations,
    );
  });
}
