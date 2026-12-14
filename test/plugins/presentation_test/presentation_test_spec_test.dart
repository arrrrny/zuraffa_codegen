import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// `PresentationTestSpec` derives the generated test path and its registry
/// import (zuraffa_codegen#637).
void main() {
  const spec = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
  );

  group('PresentationTestSpec', () {
    test('mirrors the screen path under test/', () {
      expect(
        spec.resolvedOutputPath,
        'test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
      );
    });

    test('an explicit output path wins', () {
      const explicit = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        outputPath: 'test/presentation/custom_test.dart',
      );
      expect(explicit.resolvedOutputPath, 'test/presentation/custom_test.dart');
    });

    test('imports the registry relative to the test file', () {
      expect(
        spec.registryImport(),
        '../../../lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      );
    });

    test('a known package name imports the registry through package:', () {
      expect(
        spec.registryImport(packageName: 'zuraffa_agent'),
        'package:zuraffa_agent/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      );
    });

    test('an explicit registry import overrides every derivation', () {
      const bridged = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        registryImportOverride: '../../../lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      );
      expect(
        bridged.registryImport(packageName: 'zuraffa_agent'),
        '../../../lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      );
    });

    test(
      'the visual suite is off by default and the golden mirrors the test',
      () {
        expect(spec.visual, isFalse);
        expect(
          spec.goldenPath,
          'test/presentation/dynamic_ui/goldens/agent_workspace_ui_test.png',
        );
      },
    );

    test('an explicit golden directory wins', () {
      const explicit = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        goldenDirectory: 'test/visual_baselines',
      );
      expect(
        explicit.goldenPath,
        'test/visual_baselines/agent_workspace_ui_test.png',
      );
    });
  });
}
