import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';

/// Pairing test for the agent-tool specs (AGENTS.md rule 11): the names,
/// paths and validation problems every emitter derives from are asserted
/// here, so a drift fails on the spec instead of on an emitted golden.
void main() {
  test('a tool derives its names and paths from its wire name', () {
    const tool = AgentToolSpec(name: 'browser_open', description: 'Open.');
    expect(tool.intentName, 'BrowserOpenIntent');
    expect(tool.useCaseName, 'BrowserOpenUseCase');
    expect(tool.intentPath, 'lib/src/domain/intents/browser_open_intent.dart');
    expect(
      tool.useCasePath,
      'lib/src/domain/usecases/browser_open_use_case.dart',
    );
  });

  test('a tool already ending in UseCase keeps one suffix', () {
    const tool = AgentToolSpec(
      name: 'browser_open_use_case',
      description: 'Open.',
    );
    expect(tool.useCaseName, 'BrowserOpenUseCase');
    expect(
      tool.useCasePath,
      'lib/src/domain/usecases/browser_open_use_case.dart',
    );
  });

  test('a valid tool reports no problems', () {
    const tool = AgentToolSpec(
      name: 'browser_open',
      description: 'Open.',
      arguments: [PatternField(name: 'url', type: 'String')],
    );
    expect(tool.problems, isEmpty);
  });

  test('every invalid name, description, argument and type is reported', () {
    const tool = AgentToolSpec(
      name: 'bad name',
      description: ' ',
      arguments: [
        PatternField(name: 'user-id', type: 'String'),
        PatternField(name: 'query', type: ' '),
      ],
    );
    expect(tool.problems, [
      '"bad name" is not a valid tool name (expected a letter followed by '
          'letters, digits or "_")',
      '"bad name" declares no description',
      '"bad name" declares argument "user-id", which is not a valid '
          'identifier',
      '"bad name" declares argument "query" with no type',
    ]);
  });

  test('a pack derives its path and names a duplicated tool', () {
    const pack = AgentToolPackSpec(
      name: 'ZuraffaBrowserToolPack',
      agent: 'zuraffa_browser',
      description: 'd',
      tools: [
        AgentToolSpec(name: 'dup', description: 'one'),
        AgentToolSpec(name: 'dup', description: 'two'),
      ],
    );
    expect(
      pack.path,
      'lib/src/domain/agent_tools/zuraffa_browser_tool_pack.dart',
    );
    expect(
      pack.problems,
      contains(
        'pack "ZuraffaBrowserToolPack" declares tool "dup" more than once',
      ),
    );
  });

  test('an empty pack with an invalid agent id reports every problem', () {
    const pack = AgentToolPackSpec(
      name: 'Pack',
      agent: 'bad agent',
      description: '',
    );
    expect(pack.problems, [
      'pack "Pack" declares agent id "bad agent", which is not a valid '
          'identifier',
      'pack "Pack" declares no description',
      'pack "Pack" declares no tools',
    ]);
  });

  test('an empty outputType is a problem', () {
    const tool = AgentToolSpec(
      name: 'open',
      description: 'Open.',
      outputType: '   ',
    );
    expect(tool.problems, contains('"open" declares outputType with no type'));
  });

  test('a reserved-word argument name is a problem', () {
    const tool = AgentToolSpec(
      name: 'open',
      description: 'Open.',
      arguments: [PatternField(name: 'class', type: 'String')],
    );
    expect(
      tool.problems,
      contains(
        '"open" declares argument "class", which is a Dart reserved word',
      ),
    );
  });

  test('duplicate argument names are a problem', () {
    const tool = AgentToolSpec(
      name: 'open',
      description: 'Open.',
      arguments: [
        PatternField(name: 'url', type: 'String'),
        PatternField(name: 'url', type: 'Int'),
      ],
    );
    expect(
      tool.problems,
      contains('"open" declares argument "url" more than once'),
    );
  });

  test('a normalized tool-name collision within a pack is a problem', () {
    const pack = AgentToolPackSpec(
      name: 'Pack',
      agent: 'agent',
      description: 'd',
      tools: [
        AgentToolSpec(name: 'browser_open', description: 'Open.'),
        AgentToolSpec(name: 'browserOpen', description: 'Open again.'),
      ],
    );
    expect(
      pack.problems,
      contains(
        'pack "Pack" declares tools "browser_open" and "browserOpen" '
        'with the same intent BrowserOpenIntent',
      ),
    );
  });

  test('a useCase-name collision within a pack is a problem', () {
    const pack = AgentToolPackSpec(
      name: 'Pack',
      agent: 'agent',
      description: 'd',
      tools: [
        AgentToolSpec(name: 'Foo', description: 'One'),
        AgentToolSpec(name: 'FooUseCase', description: 'Two'),
      ],
    );
    expect(
      pack.problems,
      contains(
        'pack "Pack" declares tools "Foo" and "FooUseCase" '
        'with the same use case FooUseCase',
      ),
    );
  });
}
