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
    ),
  ],
);

Future<List<FileOperation>> _operations() async =>
    (await AgentToolsPlugin(packs: const [_pack])
            .plan(GenerationContext.create(fileSystem: InMemoryFileSystem())))
        .operations;

FileOperation _file(List<FileOperation> operations, String path) =>
    operations.firstWhere((operation) => operation.path == path);

/// Pairing test for the test-scaffold emitters (AGENTS.md rule 11): the
/// scaffolds are asserted here, so a drift fails on their emitter.
void main() {
  test('the use-case scaffold proves the archetype is non-empty', () async {
    final scaffold = _file(
      await _operations(),
      'test/domain/usecases/browser_open_use_case_test.dart',
    );
    expect(scaffold.content, contains('expect(proof, isNotEmpty);'));
    expect(
      scaffold.content,
      contains('implements ZfaAgentToolExecutor<String>'),
    );
    expect(
      scaffold.content,
      contains(
        '// TODO: construct BrowserOpenUseCase with a fake '
        'ZfaAgentToolExecutor',
      ),
    );
    expect(
      scaffold.content,
      contains("skip: 'scaffold: wire the generated use-case body'"),
    );
  });

  test('the pack scaffold decodes every tool it declares', () async {
    final scaffold = _file(
      await _operations(),
      'test/domain/agent_tools/pack_test.dart',
    );
    expect(scaffold.content, contains("'declares one descriptor per tool'"));
    expect(
      scaffold.content,
      contains("'decodes the browser_open wire arguments'"),
    );
    expect(scaffold.content, contains("descriptor.name == 'browser_open'"));
    expect(scaffold.content, contains('tool.decode(const {})'));
  });
}
