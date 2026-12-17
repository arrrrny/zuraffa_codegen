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
  tools: [AgentToolSpec(name: 'open', description: 'Open.')],
);

GenerationContext _context({String? packageName}) {
  final files = InMemoryFileSystem();
  if (packageName != null) files.seed('pubspec.yaml', 'name: $packageName\n');
  return GenerationContext.create(fileSystem: files);
}

Future<List<FileOperation>> _operations({
  String? packageName,
  List<AgentToolPackSpec> packs = const [_pack],
}) async =>
    (await AgentToolsPlugin(packs: packs)
            .plan(_context(packageName: packageName)))
        .operations;

FileOperation _file(List<FileOperation> operations, String path) =>
    operations.firstWhere((operation) => operation.path == path);

/// Pairing test for the emitter support (AGENTS.md rule 11): the URI and
/// test-path derivations are asserted through the plugin's emitted output,
/// the only surface a part of the library exposes.
void main() {
  test(
    'a known package name turns every emitted import into a package URI',
    () async {
      final useCase = _file(
        await _operations(packageName: 'shopper'),
        'lib/src/domain/usecases/open_use_case.dart',
      );
      expect(
        useCase.content,
        contains(
          "import 'package:shopper/src/domain/agent_tools/"
          "zfa_agent_tool.dart';",
        ),
      );
      expect(
        useCase.content,
        contains(
          "import 'package:shopper/src/domain/intents/open_intent.dart';",
        ),
      );
    },
  );

  test(
    'without a package name the imports stay relative to the consumer',
    () async {
      final useCase = _file(
        await _operations(),
        'lib/src/domain/usecases/open_use_case.dart',
      );
      expect(
        useCase.content,
        contains("import '../agent_tools/zfa_agent_tool.dart';"),
      );
      expect(
        useCase.content,
        contains("import '../intents/open_intent.dart';"),
      );
    },
  );

  test('the paired test paths mirror the emitted source paths', () async {
    final paths = (await _operations()).map((operation) => operation.path);
    expect(
      paths,
      containsAll([
        'test/domain/usecases/open_use_case_test.dart',
        'test/domain/agent_tools/pack_test.dart',
      ]),
    );
  });

  test('the empty-map decode is decided from argument nullability', () async {
    const nullable = AgentToolPackSpec(
      name: 'NullablePack',
      agent: 'agent',
      description: 'd',
      tools: [
        AgentToolSpec(
          name: 'search',
          description: 'Search.',
          arguments: [PatternField(name: 'query', type: 'String?')],
        ),
      ],
    );
    const required = AgentToolPackSpec(
      name: 'RequiredPack',
      agent: 'agent',
      description: 'd',
      tools: [
        AgentToolSpec(
          name: 'open',
          description: 'Open.',
          arguments: [PatternField(name: 'url', type: 'String')],
        ),
      ],
    );

    final nullableTest = _file(
      await _operations(packs: const [nullable]),
      'test/domain/agent_tools/nullable_pack_test.dart',
    );
    expect(nullableTest.content, contains('isA<SearchIntent>()'));
    expect(nullableTest.content, isNot(contains('throwsStateError')));

    final requiredTest = _file(
      await _operations(packs: const [required]),
      'test/domain/agent_tools/required_pack_test.dart',
    );
    expect(requiredTest.content, contains('throwsStateError'));
  });
}
