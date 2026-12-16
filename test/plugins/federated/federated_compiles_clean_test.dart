import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';

/// Compiles-clean gate for the federated workspace emitter (AGENTS.md rule 15).
///
/// The per-emitter suite asserts what the emitter *says*; this gate proves a
/// consumer can resolve and analyze what it *emits*. It materializes a
/// pure-Dart federated workspace in full and runs `dart pub get` at the
/// workspace root, then `dart analyze --fatal-infos` over the platform
/// interface, the app-facing module and one OS package.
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

    // The whole workspace is materialized: the root pubspec declares every
    // member, and a member's `resolution: workspace` is only valid under it.
    for (final operation in plan) {
      final file = File('$root/${operation.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(operation.content!);
    }

    final get = Process.runSync(Platform.resolvedExecutable, [
      'pub',
      'get',
    ], workingDirectory: root);
    expect(
      get.exitCode,
      0,
      reason:
          'dart pub get failed at the workspace root:\n'
          '${get.stdout}${get.stderr}',
    );

    for (final packageDir in [
      spec.interfacePackage,
      spec.platformPackage(FederatedPlatform.linux),
      spec.packageName,
    ]) {
      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: '$root/packages/$packageDir');
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted $packageDir does not compile:\n'
            '${analyze.stdout}${analyze.stderr}',
      );
    }

    final api = Process.runSync(Platform.resolvedExecutable, [
      'run',
      'tool/api_summary.dart',
      '--check',
    ], workingDirectory: root);
    expect(
      api.exitCode,
      0,
      reason:
          'the emitted api.txt golden does not check:\n'
          '${api.stdout}${api.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 4)));
}
