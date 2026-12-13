import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the agent-tools emitter (AGENTS.md rule 15).
///
/// The plugin suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. It cannot see that `this.executor` names no field,
/// that `Future<Object?>` is not a valid override of `Future<O>`, or that a
/// pack re-declares the executor seam. This gate plans the real emitter output
/// into a throwaway package that resolves the actual `zuraffa_core` and
/// `zorphy_annotation`, supplies the zorphy-generated parts as `part of` stubs,
/// and runs `dart analyze` over the result.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_agent_tools_compile'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test(
    'emitted agent-tool libraries compile against the real kernel',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      final testRoot = resolvedPackageRoot('test');
      if (coreRoot == null || coreVersion == null || testRoot == null) {
        markTestSkipped(
          'zuraffa_core or test not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved dependencies',
        );
        return;
      }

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

      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: agent_tools_app\n');
      final operations = (await AgentToolsPlugin(
        packs: const [pack],
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;

      final zorphy = resolvedZorphyRoots();
      if (zorphy == null) {
        fail(
          'zorphy / zorphy_annotation not resolvable from '
          'package_config.json',
        );
      }
      final files = <String, String>{
        'pubspec.yaml':
            'name: agent_tools_app\n'
            'publish_to: none\n'
            'environment:\n'
            '  sdk: ^3.13.0\n'
            'dependencies:\n'
            '  zorphy_annotation: ^3.6.0\n'
            '  zuraffa_core: $coreVersion\n'
            'dev_dependencies:\n'
            '  test:\n'
            '    path: ${testRoot.path}\n'
            'dependency_overrides:\n'
            '  zuraffa_core:\n'
            '    path: ${coreRoot.path}\n'
            // Both zorphy constraints are carets: pin the pair this checkout
            // resolved so the stubbed zorphy parts, written against it, do not
            // turn red when a newer annotation narrows the archetype bases
            // (#579).
            '  zorphy:\n'
            '    path: ${zorphy.zorphy.path}\n'
            '  zorphy_annotation:\n'
            '    path: ${zorphy.zorphyAnnotation.path}\n',
      };

      for (final operation in operations) {
        files[operation.path] = operation.content!;
        final intent = pack.tools.where(
          (tool) => operation.path == tool.intentPath,
        );
        if (intent.isNotEmpty) {
          final tool = intent.single;
          files['${operation.path.substring(0, operation.path.length - 5)}'
              '.zorphy.dart'] = _intentPart(
            tool,
          );
        }
      }

      final report = await PooledCompilesCleanGate(
        processes: const LocalZfaProcessManager(),
        workspace: temp,
        concurrency: 1,
      ).run([CompilesCleanFixture(name: 'agent_tools', files: files)]);

      final outcome = report.outcomes.single;
      expect(
        outcome.pubGet?.exitCode,
        0,
        reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
      );
      expect(
        outcome.analyze?.exitCode,
        0,
        reason:
            'emitted output does not compile:\n${outcome.analyze?.stdout}\n'
            '${outcome.analyze?.stderr}',
      );
      expect(report.passed, isTrue, reason: report.describe());
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

/// The zorphy-generated part for [tool]'s intent, stubbed as a `part of` file.
///
/// The part is zorphy's output, not this emitter's: the gate is about the
/// source the emitter writes, so the stub only has to satisfy the contract the
/// use case and the pack consume (`toWire`, `fromWire(...).getOrThrow()`), with
/// the same requirement rule zorphy applies to a non-nullable field.
String _intentPart(AgentToolSpec tool) {
  final fields = tool.arguments;
  final stem = tool.intentPath.split('/').last.replaceAll('.dart', '');
  final constructor = fields.isEmpty
      ? '  const ${tool.intentName}();'
      : '  const ${tool.intentName}({\n'
            '${[for (final field in fields) '    required this.${field.name},'].join('\n')}\n'
            '  });';
  final declarations = [
    for (final field in fields) '  final ${field.type} ${field.name};',
  ];
  final missing = [
    for (final field in fields)
      if (!_isNullable(field.type))
        "    if (!wire.containsKey('${field.name}')) {\n"
            '      return const BoundaryErr<${tool.intentName}>(\n'
            "        targetType: '${tool.intentName}',\n"
            '        violations: [\n'
            '          FieldViolation(\n'
            "            path: '/${field.name}',\n"
            "            expected: '${field.type}',\n"
            "            actual: 'missing',\n"
            '          ),\n'
            '        ],\n'
            '      );\n'
            '    }',
  ];
  final argumentList = [
    for (final field in fields)
      "${field.name}: wire['${field.name}'] as ${field.type}",
  ];
  final wireMap = [
    for (final field in fields) "'${field.name}': ${field.name}",
  ];
  return [
    "part of '$stem.dart';",
    '',
    'final class ${tool.intentName} '
        'implements \$${tool.intentName}, ZorphyIntentBase {',
    constructor,
    '',
    if (declarations.isNotEmpty) ...[declarations.join('\n\n'), ''],
    '  Map<String, Object?> toWire() => <String, Object?>{'
        '${wireMap.join(', ')}};',
    '',
    '  static ZorphyBoundaryResult<${tool.intentName}> fromWire(',
    '    Map<String, Object?> wire, {',
    '    ZorphyWireMode mode = ZorphyWireMode.strict,',
    '  }) {',
    if (missing.isNotEmpty) ...[missing.join('\n')],
    '    return BoundaryOk('
        '${tool.intentName}(${argumentList.join(', ')}));',
    '  }',
    '}',
    '',
  ].join('\n');
}

bool _isNullable(String type) {
  final trimmed = type.trim();
  return trimmed.endsWith('?') || trimmed == 'dynamic';
}
