import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_visual_test_emitter.dart';

/// `PresentationVisualTestEmitter` emits the Flutter widget/visual
/// verification suite for a dynamic-UI presentation (zuraffa_codegen#698).
void main() {
  const spec = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
    visual: true,
  );

  const emitter = PresentationVisualTestEmitter();

  group('PresentationVisualTestEmitter', () {
    test('emits a valid, deterministic compilation unit', () {
      final source = emitter.emit(spec);
      expect(source, emitter.emit(spec));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('imports the Flutter test and renderer surfaces', () {
      final source = emitter.emit(spec);
      expect(
        source,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(source, contains("import 'package:zuraffa_ui/zfa.dart';"));
      expect(source, isNot(contains('package:zuraffa_ui_testing/')));
      expect(source, contains('Finder _byContractId(String contractId)'));
      expect(source, contains('Future<void> _pumpUiScreen('));
      expect(source, contains('void _expectContractVisible('));
    });

    test('imports the registry through package: when the package is known', () {
      final source = emitter.emit(spec, packageName: 'zuraffa_agent');
      expect(
        source,
        contains(
          "import 'package:zuraffa_agent/src/presentation/dynamic_ui/"
          "agent_workspace_ui_codec_registry.dart';",
        ),
      );
    });

    test('an explicit registry import overrides the package URI', () {
      const bridged = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
        registryImportOverride:
            '../../../lib/src/presentation/dynamic_ui/'
            'agent_workspace_ui_codec_registry.dart',
      );
      final source = emitter.emit(bridged, packageName: 'zuraffa_agent');
      expect(
        source,
        contains(
          "import '../../../lib/src/presentation/dynamic_ui/"
          "agent_workspace_ui_codec_registry.dart';",
        ),
      );
    });

    test('covers rendering, semantics, RTL, text scale, frames and golden', () {
      final source = emitter.emit(spec);
      expect(source, contains('renders through the real renderer'));
      expect(source, contains('exposes its text to the screen reader'));
      expect(source, contains('renders right-to-left without overflow'));
      expect(source, contains('renders at 2.0x text scale without overflow'));
      expect(source, contains('settles within 8 frames'));
      expect(source, contains('a settled frame rebuilds no widgets'));
      expect(source, contains('the rendered surface matches its golden'));
      expect(
        source,
        contains(
          'test/presentation/dynamic_ui/goldens/agent_workspace_ui_test.png',
        ),
      );
    });

    test('covers the boundary error, recovery and socket synchronization', () {
      final source = emitter.emit(spec);
      expect(source, contains('renders the boundary error and recovers'));
      expect(source, contains('UiBoundaryErrorCard'));
      expect(source, contains('SocketZfaLink<Object>'));
      expect(source, contains('stay synchronized across a reconnect'));
    });

    test('records every unrun host check as an explicit skip', () {
      final source = emitter.emit(spec);
      expect(source, contains('token bursts'));
      expect(source, contains('approvals'));
      expect(source, contains('browser slots'));
      expect(source, contains('localized strings'));
      expect(source, contains('keyboard traversal'));
      expect(source, contains('cost and tool timelines'));
      expect(source, contains('session lock'));
      expect(source, contains('skip:'));
    });

    test('honours the configured text scale, frame budget and golden path', () {
      const configured = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
        largeTextScale: 3,
        frameBudget: 4,
        goldenDirectory: 'test/visual_baselines',
      );
      final source = emitter.emit(configured);
      expect(source, contains('renders at 3.0x text scale'));
      expect(source, contains('settles within 4 frames'));
      expect(
        source,
        contains('test/visual_baselines/agent_workspace_ui_test.png'),
      );
    });

    test('records a golden only behind the explicit update flag', () {
      final source = emitter.emit(spec);
      expect(source, contains("Platform.environment['UPDATE_GOLDENS'] != '1'"));
      expect(source, contains('missing golden'));
      expect(source, contains('run with UPDATE_GOLDENS=1 to record it'));
    });

    test('resets the rebuild hook even when the pump throws', () {
      final source = emitter.emit(spec);
      expect(
        source,
        contains(
          'try {\n'
          '        await tester.pump();\n'
          '      } finally {',
        ),
      );
    });

    test(
      'captures the golden from the real viewport, not a cast root layer',
      () {
        final source = emitter.emit(spec);
        expect(source, isNot(contains('as OffsetLayer')));
        expect(source, contains('if (layer is! OffsetLayer)'));
        expect(source, contains('tester.view.physicalSize'));
        expect(source, isNot(contains('Rect.fromLTWH(0, 0, 480, 4000)')));
      },
    );

    test(
      'guards the semantics read with a disposed ensureSemantics handle',
      () {
        final source = emitter.emit(spec);
        final guardStart = source.indexOf('tester.ensureSemantics()');
        final readIdx = source.indexOf('tester.getSemantics(rendered.first)');
        final disposeIdx = source.indexOf('semanticsHandle.dispose();');
        expect(
          guardStart,
          greaterThan(-1),
          reason:
              'the emitted suite never calls tester.ensureSemantics(), '
              'so the semantics read throws StateError on an unguarded tree',
        );
        expect(
          readIdx,
          greaterThan(guardStart),
          reason: 'the semantics read is outside the ensureSemantics guard',
        );
        expect(
          disposeIdx,
          greaterThan(readIdx),
          reason: 'the semantics handle is never disposed after the read',
        );
      },
    );

    test('refuses a registry class that is not a Dart identifier', () {
      const malformed = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry<T>',
        visual: true,
      );
      expect(() => emitter.emit(malformed), throwsArgumentError);
      expect(
        () => emitter.emit(malformed),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'registryClass',
          ),
        ),
      );
    });

    test('escapes line breaks in a string literal', () {
      const multiline = PresentationTestSpec(
        groupName: 'Agent\nWorkspace',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
      );
      final source = emitter.emit(multiline);
      expect(source, contains(r"group('Agent\nWorkspace'"));
      expect(parseString(content: source).errors, isEmpty);
    });
  });
}
