import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the presentation-test emitter (AGENTS.md rules 4
/// and 15 / arrrrny/zuraffa_codegen#643).
///
/// The unit suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. This gate writes the emitted test beside the codec
/// registry and screen it names, into a package that resolves the facade this
/// generator emits, and runs `dart analyze --fatal-infos` under the consuming
/// app's strict lint set: lints recommended, `avoid_redundant_argument_values`
/// and strict raw types.
void main() {
  test('presentation test emits Dart dart analyze --fatal-infos accepts '
      'under the consumer lint set', () {
    final coreRoot = zuraffaCorePackageRoot();
    expect(
      coreRoot,
      isNotNull,
      reason:
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved kernel dependency',
    );

    final temp = Directory.systemTemp.createTempSync('zcg_test_clean_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot!);
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_presentation_test', emitted: emitted, coreRoot: coreRoot)}\n'
      'dev_dependencies:\n'
      '  lints: any\n'
      '  test: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

    const spec = PresentationTestSpec(
      groupName: 'AgentWorkspaceUi',
      screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
      registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      registryClass: 'AgentWorkspaceUiCodecRegistry',
    );

    final sourceDir = Directory('${app.path}/lib/src/presentation/dynamic_ui')
      ..createSync(recursive: true);
    File('${sourceDir.path}/agent_workspace_ui_codec_registry.dart')
        .writeAsStringSync(_registrySource);
    File('${sourceDir.path}/agent_workspace_screen.json')
        .writeAsStringSync(_screenJson);

    final testFile = File(
      '${app.path}/test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
    )..createSync(recursive: true);
    testFile.writeAsStringSync(
      PresentationTestPlugin(spec: spec)
          .emitTest(spec, packageName: 'zcg_presentation_test'),
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted test is not clean:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );
  });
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

/// The codec registry the emitted test imports, addressed through a
/// `package:` URI.
const _registrySource = '''
class AgentWorkspaceUiCodecRegistry {
  static const String schemaVersion = 'v8';
  static const String screenId = 'agent_workspace';
  static const Map<String, String> codecs = <String, String>{};
}
''';

/// A minimal `UiScreenDocument` wire form the test decodes.
const _screenJson = '''
{
  "schemaVersion": "v8",
  "screenId": "agent_workspace",
  "root": {
    "nodeType": "column",
    "contractId": "root",
    "children": []
  }
}
''';
