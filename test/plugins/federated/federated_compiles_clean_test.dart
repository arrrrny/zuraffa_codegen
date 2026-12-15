import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';

/// Compiles-clean gate for the federated workspace emitter (AGENTS.md rule 15).
///
/// The per-emitter suite asserts what the emitter *says*; this gate proves a
/// consumer can resolve and analyze what it *emits*. It materializes a
/// pure-Dart federated workspace, rewrites the hosted version constraints to
/// path dependencies, and runs `dart pub get` + `dart analyze --fatal-infos`
/// over the platform interface, the app-facing module and one OS package.
///
/// **Scope.** The Flutter artifacts are excluded: `flutter` and
/// `flutter_test` cannot resolve in this pure-Dart package, the same exclusion
/// the platform emitter's gate documents. Their bytes are pinned by the
/// emitter suite instead.
void main() {
  const spec = FederatedPluginSpec(
    name: 'ffi_bridge',
    flutter: false,
    platforms: [FederatedPlatform.linux, FederatedPlatform.web],
  );

  test('the emitted pure-Dart workspace analyzes clean', () async {
    final temp = Directory.systemTemp.createTempSync('zcg_federated_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final plan = const FederatedWorkspaceEmitter(spec: spec).plan();
    final root = temp.path;

    void materialize(String packageDir) {
      for (final operation in plan) {
        if (!operation.path.startsWith('packages/$packageDir/')) continue;
        final relative = operation.path.substring(
          'packages/$packageDir/'.length,
        );
        final file = File('$root/$packageDir/$relative');
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(operation.content!);
      }
    }

    for (final platform in spec.platforms) {
      materialize(spec.platformPackage(platform));
    }
    materialize(spec.interfacePackage);
    materialize(spec.packageName);

    // Rewrite the hosted member constraints of the emitted pubspecs to path
    // dependencies: `^0.1.0` names packages that only exist in this workspace.
    void rewritePubspec(String packageDir, List<String> overrides) {
      final file = File('$root/$packageDir/pubspec.yaml');
      final member = RegExp(r'^\s+ffi_bridge\w*: \^0\.1\.0$');
      final lines = file.readAsLinesSync().where(
        (line) => !member.hasMatch(line),
      );
      file.writeAsStringSync(
        '${lines.join('\n')}\n'
        '${overrides.isEmpty ? '' : 'dependency_overrides:\n${overrides.join('\n')}\n'}',
      );
    }

    final interface = '../${spec.interfacePackage}';
    rewritePubspec(spec.interfacePackage, const []);
    rewritePubspec(spec.packageName, [
      '  ${spec.interfacePackage}:',
      '    path: $interface',
      for (final platform in spec.platforms) ...[
        '  ${spec.platformPackage(platform)}:',
        '    path: ../${spec.platformPackage(platform)}',
      ],
    ]);
    rewritePubspec(spec.platformPackage(FederatedPlatform.linux), [
      '  ${spec.interfacePackage}:',
      '    path: $interface',
    ]);

    for (final packageDir in [
      spec.interfacePackage,
      spec.platformPackage(FederatedPlatform.linux),
      spec.packageName,
    ]) {
      final get = Process.runSync(Platform.resolvedExecutable, [
        'pub',
        'get',
      ], workingDirectory: '$root/$packageDir');
      expect(
        get.exitCode,
        0,
        reason: 'dart pub get failed in $packageDir:\n${get.stderr}',
      );

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: '$root/$packageDir');
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted $packageDir does not compile:\n'
            '${analyze.stdout}${analyze.stderr}',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 4)));
}
