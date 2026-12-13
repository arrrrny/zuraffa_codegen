import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_spec.dart';

/// `DynamicUiPlugin` emits the `UiScreenDocument` JSON and its codec registry
/// (zuraffa_codegen#637).
void main() {
  const spec = DynamicUiSpec(
    screenId: 'agent.workspace',
    title: 'Agent Workspace',
    directory: 'lib/src/presentation/dynamic_ui',
    root: {
      'nodeType': 'zfa_column_node',
      'key': 'workspace',
      'children': [
        {'nodeType': 'zfa_text_node', 'key': 'prompt', 'text': 'Ask'},
      ],
    },
  );

  group('DynamicUiPlugin', () {
    test('declares its catalog identity', () {
      final plugin = DynamicUiPlugin();
      expect(plugin.id, 'dynamic_ui');
      expect(plugin.provides, isEmpty);
    });

    test('the catalog-only entry plans nothing', () async {
      final plan = await DynamicUiPlugin().plan(
        GenerationContext.create(root: '/tmp/unused'),
      );
      expect(plan.operations, isEmpty);
    });

    test('plans the screen JSON and the codec registry', () async {
      final plan = await DynamicUiPlugin(spec: spec)
          .plan(GenerationContext.create(root: '/tmp/unused'));
      expect(plan.operations.map((o) => o.path), [
        'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      ]);
    });

    test('the registry is a valid, deterministic compilation unit', () {
      final plugin = DynamicUiPlugin(spec: spec);
      final source = plugin.emitCodecRegistry(spec);
      expect(source, plugin.emitCodecRegistry(spec));
      expect(parseString(content: source).errors, isEmpty);
      expect(source, contains('final class AgentWorkspaceUiCodecRegistry'));
      expect(source, contains('static const int schemaVersion = 8;'));
      expect(source, contains('static const String screenId ='));
      expect(
        source,
        contains("'agent.workspace.workspace.prompt': 'zfa_text_node',"),
      );
      expect(source, contains('Set<String> get contractIds'));
      expect(source, contains('return codecs.keys.toSet();'));
    });
  });
}
