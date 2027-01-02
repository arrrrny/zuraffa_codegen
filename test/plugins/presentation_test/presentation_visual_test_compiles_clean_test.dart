import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_visual_test_emitter.dart';

import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the visual-test emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#698).
///
/// The unit suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. This gate writes the emitted Flutter test into a
/// real Flutter package that resolves `zuraffa_ui`, `zuraffa_core` and
/// `flutter_test`, and runs `flutter analyze --fatal-infos`
/// under a strict lint set. It is skipped (recorded, never silently dropped)
/// on a host without the Flutter SDK, or when the renderer and its harness
/// cannot be resolved offline or online.
///
/// The package versions are resolved from this checkout rather than pinned:
/// `zuraffa_core`, `zorphy_annotation` and `lints` come from
/// `package_config.json`, and the renderer + its testing harness share the
/// kernel's version on the v8 line. A hard-coded dev pin analyzes the emitted
/// test against a line the rest of the suite no longer runs.
void main() {
  final flutter = Process.runSync('which', [
    'flutter',
  ]).stdout.toString().trim();
  final hasFlutter = flutter.isNotEmpty;

  test(
    'visual test emits Dart flutter analyze --fatal-infos accepts under '
    'the consumer lint set',
    () {
      final coreRoot = zuraffaCorePackageRoot();
      expect(
        coreRoot,
        isNotNull,
        reason:
            'zuraffa_core package root not resolvable from package_config.json '
            '— the compiles-clean gate needs the resolved kernel dependency',
      );
      final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
      expect(
        zorphyAnnotationRoot,
        isNotNull,
        reason:
            'zorphy_annotation package root not resolvable from '
            'package_config.json',
      );
      final lintsRoot = resolvedPackageRoot('lints');
      expect(
        lintsRoot,
        isNotNull,
        reason: 'lints package root not resolvable from package_config.json',
      );

      final temp = Directory.systemTemp.createTempSync('zcg_visual_clean_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final app = Directory('${temp.path}/app')..createSync();
      File('${app.path}/pubspec.yaml').writeAsStringSync(
        _pubspec(
          coreRoot: coreRoot!,
          zorphyAnnotationRoot: zorphyAnnotationRoot!,
          lintsRoot: lintsRoot!,
        ),
      );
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

      // Offline, so a flaky or disconnected host records a skip instead of
      // failing a unit test on the network.
      final get = Process.runSync(flutter, [
        'pub',
        'get',
        '--offline',
      ], workingDirectory: app.path);
      if (get.exitCode != 0) {
        markTestSkipped(
          'flutter pub get could not resolve offline: ${get.stderr}',
        );
        return;
      }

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

  test(
    'the emitted visual suite runs green against a trivial screen',
    () {
      final coreRoot = zuraffaCorePackageRoot();
      expect(
        coreRoot,
        isNotNull,
        reason:
            'zuraffa_core package root not resolvable from package_config.json '
            '— the compiles-clean gate needs the resolved kernel dependency',
      );
      final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
      expect(
        zorphyAnnotationRoot,
        isNotNull,
        reason:
            'zorphy_annotation package root not resolvable from '
            'package_config.json',
      );
      final lintsRoot = resolvedPackageRoot('lints');
      expect(
        lintsRoot,
        isNotNull,
        reason: 'lints package root not resolvable from package_config.json',
      );

      final temp = Directory.systemTemp.createTempSync('zcg_visual_run_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final app = Directory('${temp.path}/app')..createSync();
      File('${app.path}/pubspec.yaml').writeAsStringSync(
        _pubspec(
          coreRoot: coreRoot!,
          zorphyAnnotationRoot: zorphyAnnotationRoot!,
          lintsRoot: lintsRoot!,
        ),
      );
      File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

      final sourceDir = Directory('${app.path}/lib/src/presentation/dynamic_ui')
        ..createSync(recursive: true);
      File('${sourceDir.path}/agent_workspace_ui_codec_registry.dart')
          .writeAsStringSync(_runRegistrySource);
      File('${sourceDir.path}/agent_workspace_screen.json')
          .writeAsStringSync(_runScreenSource);

      final testFile = File(
        '${app.path}/test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
      )..createSync(recursive: true);
      testFile.writeAsStringSync(
        const PresentationVisualTestEmitter().emit(
          const PresentationTestSpec(
            groupName: 'AgentWorkspaceUi',
            screenPath:
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            registryClass: 'AgentWorkspaceUiCodecRegistry',
            visual: true,
          ),
          packageName: 'zcg_presentation_visual_test',
        ),
      );

      // Offline first, so a flaky or disconnected host records a skip instead
      // of failing a unit test on the network; a connected CI runner then
      // resolves the published renderer and harness instead of skipping the
      // gate entirely.
      var get = Process.runSync(flutter, [
        'pub',
        'get',
        '--offline',
      ], workingDirectory: app.path);
      if (get.exitCode != 0) {
        get = Process.runSync(flutter, [
          'pub',
          'get',
        ], workingDirectory: app.path);
      }
      if (get.exitCode != 0) {
        markTestSkipped(
          'flutter pub get could not resolve: '
          '${get.stderr}',
        );
        return;
      }

      // UPDATE_GOLDENS records the surface golden instead of failing on the
      // missing baseline; the semantics test under test does not touch it.
      final run = Process.runSync(
        flutter,
        [
          'test',
          '--concurrency=2',
          'test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
        ],
        workingDirectory: app.path,
        environment: {...Platform.environment, 'UPDATE_GOLDENS': '1'},
      );
      expect(
        run.exitCode,
        0,
        reason:
            'emitted visual test does not run green:\n'
            '${run.stdout}\n${run.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 10)),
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

/// The Flutter host package the emitted test is analyzed in.
///
/// `zuraffa_ui` is a separate package that lags `zuraffa_core` on the v8 line
/// (dev.72 while the checkout's core is dev.75, and dev.75 is not published),
/// so it is pinned to its OWN resolvable line (`^8.0.0-dev.72`, whose caret
/// covers future dev.N) rather than copying core's dev.75 — copying core's
/// version onto zuraffa_ui would not resolve. The packages this checkout
/// already resolves are path overrides.
String _pubspec({
  required Directory coreRoot,
  required Directory zorphyAnnotationRoot,
  required Directory lintsRoot,
}) =>
    '''
name: zcg_presentation_visual_test
publish_to: none
environment:
  sdk: ^3.14.0
  flutter: ">=3.47.0"
dependencies:
  flutter:
    sdk: flutter
  zorphy_annotation: ${_constraintOf(zorphyAnnotationRoot)}
  zuraffa_core: ${_constraintOf(coreRoot)}
  zuraffa_ui: ^8.0.0-dev.72
dev_dependencies:
  flutter_test:
    sdk: flutter
  lints: ${_constraintOf(lintsRoot)}
dependency_overrides:
  lints:
    path: ${lintsRoot.path}
  zorphy_annotation:
    path: ${zorphyAnnotationRoot.path}
  zuraffa_core:
    path: ${coreRoot.path}
''';

/// The `^<version>` constraint [root]'s own `pubspec.yaml` declares.
String _constraintOf(Directory root) {
  final version = _versionOf(root);
  return version == 'any' ? version : '^$version';
}

/// The `version` [root]'s own `pubspec.yaml` declares.
String _versionOf(Directory root) {
  final pubspec = File(p.join(root.path, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return 'any';
  for (final line in pubspec.readAsLinesSync()) {
    if (!line.startsWith('version:')) continue;
    final value = line.substring('version:'.length).trim();
    if (value.isNotEmpty) return value;
  }
  return 'any';
}

/// The codec registry the emitted test imports.
const _registrySource = '''
class AgentWorkspaceUiCodecRegistry {
  static const String schemaVersion = 'v8';
  static const String screenId = 'agent_workspace';
  static const Map<String, String> codecs = <String, String>{};
}
''';

/// The registry the run gate renders: one codec per contract id in
/// [_runScreenSource], which the suite asserts covers every rendered id.
/// schemaVersion is the number the boundary parser accepts and the parsed
/// type the suite compares against (int, as in the matrix gate).
const _runRegistrySource = '''
class AgentWorkspaceUiCodecRegistry {
  static const int schemaVersion = 8;
  static const String screenId = 'agent_workspace';
  static const Map<String, String> codecs = <String, String>{
    'agent_workspace.greeting': 'zfa_text_node',
  };
}
''';

/// The trivial `UiScreenDocument` the run gate renders: one text node, so the
/// gate proves the emitted suite runs without needing a host app's widgets.
const _runScreenSource = '''
{
  "screenId": "agent_workspace",
  "title": "Agent Workspace",
  "schemaVersion": 8,
  "initialLocalParams": {},
  "root": {
    "nodeType": "zfa_text_node",
    "contractId": "agent_workspace.greeting",
    "text": "Hello visual"
  }
}
''';
