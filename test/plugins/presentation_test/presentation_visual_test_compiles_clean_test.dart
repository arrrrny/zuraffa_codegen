import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_visual_test_emitter.dart';

/// Compiles-clean gate for the visual-test emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#698).
///
/// The unit suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. This gate writes the emitted Flutter test into a
/// real Flutter package that resolves `zuraffa_ui`, `zuraffa_core` and
/// `flutter_test`, and runs `flutter analyze --fatal-infos` under a strict
/// lint set. It is skipped (recorded, never silently dropped) on a host
/// without the Flutter SDK.
void main() {
  final flutter = Process.runSync('which', [
    'flutter',
  ]).stdout.toString().trim();
  final hasFlutter = flutter.isNotEmpty;

  test(
    'visual test emits Dart flutter analyze --fatal-infos accepts under '
    'the consumer lint set',
    () {
      final temp = Directory.systemTemp.createTempSync('zcg_visual_clean_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final app = Directory('${temp.path}/app')..createSync();
      File('${app.path}/pubspec.yaml').writeAsStringSync(_pubspec);
      File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

      const spec = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
      );

      final sourceDir = Directory('${app.path}/lib/src/presentation/dynamic_ui')
        ..createSync(recursive: true);
      File('${sourceDir.path}/agent_workspace_ui_codec_registry.dart')
          .writeAsStringSync(_registrySource);

      final testFile = File(
        '${app.path}/test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
      )..createSync(recursive: true);
      testFile.writeAsStringSync(
        const PresentationVisualTestEmitter().emit(
          spec,
          packageName: 'zcg_presentation_visual_test',
        ),
      );

      final get = Process.runSync(flutter, [
        'pub',
        'get',
      ], workingDirectory: app.path);
      expect(get.exitCode, 0, reason: 'flutter pub get failed:\n${get.stderr}');

      final analyze = Process.runSync(flutter, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted visual test is not clean:\n'
            '${analyze.stdout}\n${analyze.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
    skip: hasFlutter ? null : 'no Flutter SDK on this host',
  );
}

/// The consumer's analysis gate: lints recommended plus the extra rule the
/// `zuraffa_agent` checkout enables, over strict type checking.
const _strictLints = '''
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    - avoid_redundant_argument_values
''';

/// The zuraffa_ui / zuraffa_core line the Flutter host resolves.
const _pubspec = '''
name: zcg_presentation_visual_test
publish_to: none
environment:
  sdk: ^3.14.0
  flutter: ">=3.47.0"
dependencies:
  flutter:
    sdk: flutter
  zorphy_annotation: any
  zuraffa_core: 8.0.0-dev.20
  zuraffa_ui: 8.0.0-dev.27
dev_dependencies:
  flutter_test:
    sdk: flutter
  lints: any
''';

/// The codec registry the emitted test imports.
const _registrySource = '''
class AgentWorkspaceUiCodecRegistry {
  static const String schemaVersion = 'v8';
  static const String screenId = 'agent_workspace';
  static const Map<String, String> codecs = <String, String>{};
}
''';
