import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';

const _pack = AgentToolPackSpec(
  name: 'Pack',
  agent: 'agent',
  description: 'd',
  tools: [
    AgentToolSpec(
      name: 'browser_open',
      description: 'Open a URL.',
      arguments: [PatternField(name: 'url', type: 'String')],
      outputType: 'String',
      replaySafe: true,
    ),
  ],
);

Future<List<FileOperation>> _operations() async =>
    (await AgentToolsPlugin(packs: const [_pack])
            .plan(GenerationContext.create(fileSystem: InMemoryFileSystem())))
        .operations;

FileOperation _file(List<FileOperation> operations, String path) =>
    operations.firstWhere((operation) => operation.path == path);

/// Whitespace-stripped [source], so assertions do not depend on the emitter's
/// line wrapping of a long generated call.
String _compact(String? source) =>
    (source ?? '').replaceAll(RegExp(r'\s+'), '');

/// Pairing test for the command emitters (AGENTS.md rule 11): each emitted
/// library is asserted here directly, so a drift fails on its emitter instead
/// of on the plugin's integration test.
void main() {
  test(
    'the intent library is a @ZorphyIntent archetype with its part',
    () async {
      final intent = _file(
        await _operations(),
        'lib/src/domain/intents/browser_open_intent.dart',
      );
      expect(
        intent.content,
        contains("part 'browser_open_intent.zorphy.dart';"),
      );
      expect(intent.content, contains('@ZorphyIntent(replaySafe: true)'));
      expect(intent.content, contains('abstract class \$BrowserOpenIntent {'));
      expect(intent.content, contains('String get url;'));
    },
  );

  test('the use case extends ZfaUseCase and forwards the tool name', () async {
    final useCase = _file(
      await _operations(),
      'lib/src/domain/usecases/browser_open_use_case.dart',
    );
    expect(
      useCase.content,
      contains(
        'final class BrowserOpenUseCase extends '
        'ZfaUseCase<BrowserOpenIntent, String>',
      ),
    );
    expect(
      useCase.content,
      contains('final ZfaAgentToolExecutor<String> _executor;'),
    );
    expect(useCase.content, contains('BrowserOpenUseCase(this._executor);'));
    expect(useCase.content, contains('Future<String> execute('));
    expect(
      useCase.content,
      contains(
        "return _executor.execute('browser_open', intent.toWire(), ctx);",
      ),
    );
  });

  test('the executor seam is emitted once, outside every pack', () async {
    final seams = (await _operations())
        .where(
          (operation) =>
              operation.path ==
              'lib/src/domain/agent_tools/zfa_agent_tool.dart',
        )
        .toList();
    expect(seams, hasLength(1));
    expect(
      seams.single.content,
      contains('abstract interface class ZfaAgentToolExecutor<O> {'),
    );
    expect(
      seams.single.content,
      contains('final class ZfaAgentToolDescriptor {'),
    );
    expect(
      seams.single.content,
      contains('final ZorphyIntentBase Function(Map<String, Object?>) decode;'),
    );
  });

  test('the pack declares the descriptors and is a namespace', () async {
    final pack = _file(
      await _operations(),
      'lib/src/domain/agent_tools/pack.dart',
    );
    expect(pack.content, contains('abstract final class Pack {'));
    expect(pack.content, isNot(contains('class ZfaAgentToolExecutor')));
    expect(pack.content, isNot(contains('class ZfaAgentToolDescriptor')));
    expect(pack.content, contains("static const String name = 'agent';"));
    expect(
      _compact(pack.content),
      contains(
        'BrowserOpenIntent.fromWire(arguments,mode:ZorphyWireMode.strict',
      ),
    );
  });

  test('the pack escapes descriptions and decodes strictly', () async {
    const tricky = AgentToolPackSpec(
      name: 'Pack',
      agent: 'agent',
      description: r'Cost is $5 and C:\temp',
      tools: [
        AgentToolSpec(
          name: 'open',
          description: r'A $B and C:\path',
          arguments: [PatternField(name: 'url', type: 'String')],
        ),
      ],
    );
    final operations = (await AgentToolsPlugin(packs: const [tricky]).plan(
      GenerationContext.create(fileSystem: InMemoryFileSystem()),
    )).operations;
    final pack = _file(operations, 'lib/src/domain/agent_tools/pack.dart');
    // `$` and `\` reach the emitted source escaped, so a description can
    // never interpolate or terminate the emitted literal.
    expect(pack.content, contains(r'Cost is \$5 and C:\\temp'));
    expect(pack.content, contains(r'A \$B and C:\\path'));
    // Strict wire decoding: hallucinated LLM keys are rejected, not dropped.
    expect(
      _compact(pack.content),
      contains('OpenIntent.fromWire(arguments,mode:ZorphyWireMode.strict'),
    );
    expect(
      pack.content,
      contains('package:zorphy_annotation/zorphy_annotation.dart'),
    );
  });

  test('the pack imports the annotation umbrella when the locked core re-exports it', () async {
    final files = InMemoryFileSystem()
      ..seed(
        'pubspec.lock',
        'packages:\n  zuraffa_core:\n    version: "8.0.0-dev.70"\n',
      );
    final operations = (await AgentToolsPlugin(
      packs: const [_pack],
    ).plan(GenerationContext.create(fileSystem: files))).operations;
    final pack = _file(operations, 'lib/src/domain/agent_tools/pack.dart');
    // dev.68+ re-exports the annotation surface from the umbrella, so the
    // pack imports it there instead of the always-direct package:zorphy_annotation
    // (the finding: an unconditional direct import pulls a transitive, undeclared
    // package into a consumer's emitted pack).
    expect(pack.content, contains('package:zuraffa_core/zuraffa_core.dart'));
    expect(
      pack.content,
      isNot(contains('package:zorphy_annotation/zorphy_annotation.dart')),
    );
  });
}
