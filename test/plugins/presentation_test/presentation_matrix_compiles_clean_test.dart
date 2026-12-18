import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_test_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean and run gate for the matrix emitter (AGENTS.md rules 4 and
/// 15 / arrrrny/zuraffa_codegen#741).
///
/// The unit suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. This gate writes the emitted Flutter test into a
/// real Flutter package that resolves `zuraffa_ui`, `zuraffa_ui_testing`,
/// `zuraffa_core` and `flutter_test`, runs `flutter analyze --fatal-infos`
/// under a strict lint set, and then RUNS the suite on a trivial
/// `UiScreenDocument` + codec registry: a matrix that compiles but cannot
/// render is the defect this gate exists for (#980). It is skipped (recorded,
/// never silently dropped) on a host without the Flutter SDK or a cached
/// `zuraffa_ui_testing` on the kernel's major line.
void main() {
  final flutter = Process.runSync('which', [
    'flutter',
  ]).stdout.toString().trim();
  final hasFlutter = flutter.isNotEmpty;

  test(
    'matrix test emits Dart flutter analyze --fatal-infos accepts and runs '
    'green under the consumer lint set',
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
      final uiTestingRoot = _cachedZuraffaUiTestingRoot();
      if (uiTestingRoot == null) {
        markTestSkipped(
          'zuraffa_ui_testing is not in the pub cache on zuraffa_core '
          '${zuraffaCoreVersion() ?? "?"}\'s major line',
        );
        return;
      }

      final temp = Directory.systemTemp.createTempSync('zcg_matrix_clean_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final app = Directory('${temp.path}/app')..createSync();
      File('${app.path}/pubspec.yaml').writeAsStringSync(
        _pubspec(
          coreRoot: coreRoot!,
          zorphyAnnotationRoot: zorphyAnnotationRoot!,
          lintsRoot: lintsRoot!,
          uiTestingRoot: uiTestingRoot,
        ),
      );
      File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

      const presentation = PresentationTestSpec(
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
      File('${sourceDir.path}/agent_workspace_screen.json')
          .writeAsStringSync(_screenSource);

      final testFile = File(
        '${app.path}/test/presentation/dynamic_ui/agent_workspace_matrix_test.dart',
      )..createSync(recursive: true);
      testFile.writeAsStringSync(
        const PresentationMatrixTestEmitter().emit(
          // Two cells (one LTR, one RTL) keep the run gate fast while still
          // exercising the direction axis the suite asserts on.
          const PresentationMatrixSpec(
            test: presentation,
            locales: [
              MatrixLocale('en-US'),
              MatrixLocale('ar-SA', direction: MatrixTextDirection.rtl),
            ],
            viewports: [MatrixViewport('mobile_narrow', 320, 640)],
            brightnesses: [MatrixBrightness.light],
            animationModes: [false],
          ),
          packageName: 'zcg_presentation_matrix_test',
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

      final analyze = Process.runSync(flutter, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted matrix test is not clean:\n'
            '${analyze.stdout}\n${analyze.stderr}',
      );

      final run = Process.runSync(flutter, [
        'test',
        '--concurrency=2',
        'test/presentation/dynamic_ui/agent_workspace_matrix_test.dart',
      ], workingDirectory: app.path);
      expect(
        run.exitCode,
        0,
        reason:
            'emitted matrix test does not run green:\n'
            '${run.stdout}\n${run.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 10)),
    skip: hasFlutter ? null : 'no Flutter SDK on this host',
  );
}

/// The newest cached `zuraffa_ui_testing` on the major line
/// [zuraffaCoreVersion] resolves, or `null` when the pub cache holds none.
///
/// The testing harness moved out of `zuraffa_ui` (`8.0.0-dev.37` retired
/// `testing.dart`) into `zuraffa_ui_testing`; the emitted suite imports that
/// package's barrel. This package is pure Dart and cannot declare the Flutter
/// renderer, so `package_config.json` has no entry for either: the pub cache
/// is the one declared location the gate can read them from.
Directory? _cachedZuraffaUiTestingRoot() {
  final coreVersion = zuraffaCoreVersion();
  if (coreVersion == null) return null;
  final major = Version.parse(coreVersion).major;
  final cache =
      Platform.environment['PUB_CACHE'] ??
      p.join(Platform.environment['HOME'] ?? '', '.pub-cache');
  final hosted = Directory(p.join(cache, 'hosted', 'pub.dev'));
  if (!hosted.existsSync()) return null;

  Version? best;
  Directory? bestRoot;
  for (final entry in hosted.listSync().whereType<Directory>()) {
    final name = p.basename(entry.path);
    if (!name.startsWith('zuraffa_ui_testing-')) continue;
    final Version version;
    try {
      version = Version.parse(name.substring('zuraffa_ui_testing-'.length));
    } on FormatException {
      continue;
    }
    if (version.major != major) continue;
    if (best == null || version > best) {
      best = version;
      bestRoot = entry;
    }
  }
  return bestRoot;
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

/// The Flutter host package the emitted test is analyzed and run in.
///
/// `zuraffa_ui` and `zuraffa_ui_testing` are hosted constraints at the cached
/// harness version (the fleet releases them in lockstep); the packages this
/// checkout already resolves are path overrides, so the gate certifies the
/// line this repository runs instead of a stale pin.
String _pubspec({
  required Directory coreRoot,
  required Directory zorphyAnnotationRoot,
  required Directory lintsRoot,
  required Directory uiTestingRoot,
}) =>
    '''
name: zcg_presentation_matrix_test
publish_to: none
environment:
  sdk: ^3.14.0
  flutter: ">=3.47.0"
dependencies:
  flutter:
    sdk: flutter
  zorphy_annotation: ${_constraintOf(zorphyAnnotationRoot)}
  zuraffa_core: ${_constraintOf(coreRoot)}
  zuraffa_ui: ${_constraintOf(uiTestingRoot)}
  zuraffa_ui_testing: ${_constraintOf(uiTestingRoot)}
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

/// The codec registry the emitted test imports: one codec per contract id in
/// [_screenSource], which the matrix asserts is rendered in every cell.
const _registrySource = '''
class AgentWorkspaceUiCodecRegistry {
  static const String schemaVersion = '8';
  static const String screenId = 'agent_workspace';
  static const Map<String, String> codecs = <String, String>{
    'agent_workspace.greeting': 'zfa_text_node',
  };
}
''';

/// The trivial `UiScreenDocument` the matrix renders: one text node, so the
/// gate proves the emitted suite runs without needing a host app's widgets.
const _screenSource = '''
{
  "screenId": "agent_workspace",
  "title": "Agent Workspace",
  "schemaVersion": 8,
  "initialLocalParams": {},
  "root": {
    "nodeType": "zfa_text_node",
    "contractId": "agent_workspace.greeting",
    "text": "Hello matrix"
  }
}
''';
