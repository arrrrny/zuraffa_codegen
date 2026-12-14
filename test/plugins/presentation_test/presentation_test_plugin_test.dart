import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// `PresentationTestPlugin` emits the generated test for a dynamic-UI
/// presentation (zuraffa_codegen#637).
void main() {
  const spec = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
  );

  group('PresentationTestPlugin', () {
    test('declares its catalog identity', () {
      final plugin = PresentationTestPlugin();
      expect(plugin.id, 'test');
      expect(plugin.provides, isEmpty);
    });

    test('the catalog-only entry plans nothing', () async {
      final plan = await PresentationTestPlugin().plan(
        GenerationContext.create(root: '/tmp/unused'),
      );
      expect(plan.operations, isEmpty);
    });

    test('plans the mirrored test file', () async {
      final plan = await PresentationTestPlugin(spec: spec)
          .plan(GenerationContext.create(root: '/tmp/unused'));
      expect(
        plan.operations.single.path,
        'test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
      );
    });

    test('the emitted test is a valid, deterministic compilation unit', () {
      final plugin = PresentationTestPlugin(spec: spec);
      final source = plugin.emitTest(spec);
      expect(source, plugin.emitTest(spec));
      expect(parseString(content: source).errors, isEmpty);
      expect(source, contains("group('AgentWorkspaceUi'"));
      expect(source, contains('AgentWorkspaceUiCodecRegistry.schemaVersion'));
      expect(source, contains('AgentWorkspaceUiCodecRegistry.screenId'));
      expect(source, contains('AgentWorkspaceUiCodecRegistry.codecs'));
      expect(
        source,
        contains(
          "File('lib/src/presentation/dynamic_ui/agent_workspace_screen.json')",
        ),
      );
      expect(source, contains('every node carries a unique contractId'));
    });

    test('the contractId walk asserts only on node maps', () {
      final source = PresentationTestPlugin(spec: spec).emitTest(spec);
      expect(source, contains("final nodeType = node['nodeType'];"));
      expect(source, contains('if (nodeType is String) {'));
    });

    test('splices paths and group names as escaped Dart literals', () {
      const quoted = PresentationTestSpec(
        groupName: "Agent's \$Ui",
        screenPath: "lib/src/a\$b/c's_screen.json",
        registryPath:
            'lib/src/presentation/dynamic_ui/agent_ui_codec_registry.dart',
        registryClass: 'AgentUiCodecRegistry',
      );
      final source = PresentationTestPlugin(spec: quoted).emitTest(quoted);
      expect(parseString(content: source).errors, isEmpty);
      expect(source, contains(r"group('Agent\'s \$Ui'"));
      expect(source, contains(r"File('lib/src/a\$b/c\'s_screen.json')"));
    });

    test('imports the registry through package: when the package is known', () {
      final source = PresentationTestPlugin(spec: spec)
          .emitTest(spec, packageName: 'zuraffa_agent');
      expect(
        source,
        contains(
          "import 'package:zuraffa_agent/src/presentation/dynamic_ui/"
          "agent_workspace_ui_codec_registry.dart';",
        ),
      );
    });

    test('a visual spec emits the Flutter verification suite', () {
      const visual = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
      );
      final source = PresentationTestPlugin(spec: visual).emitTest(visual);
      expect(parseString(content: source).errors, isEmpty);
      expect(
        source,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(source, contains('SocketZfaLink<Object>'));
      expect(source, isNot(contains("test('is a v8 UiScreenDocument'")));
    });

    test('names no raw generic type (strict-raw-types)', () {
      final source = PresentationTestPlugin(spec: spec).emitTest(spec);
      expect(source, contains('Map<Object?, Object?>'));
      expect(source, contains('List<Object?>'));
      expect(source, isNot(contains('is! Map)')));
      expect(source, isNot(contains('is List)')));
      expect(source, isNot(contains('isA<Map>()')));
    });
  });
}
