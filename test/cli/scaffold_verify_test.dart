import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';

/// End-to-end acceptance gate for issue #62: a scaffolded app compiles and
/// passes `zfa verify`.
///
/// `zfa init` writes the app, then the real [verifyCommand] (no fake runner)
/// gates it with `dart pub get` + `dart analyze` + `dart test`. The scaffold's
/// `zuraffa_core` dependency must resolve normally from pub.dev; no git or
/// path rewrite is allowed (asserted in `init_command_test.dart`).
void main() {
  test('a scaffolded app compiles and passes zfa verify', () async {
    final coreRoot = _resolvedZuraffaCoreRoot();
    if (coreRoot == null) {
      fail(
        'zuraffa_core not resolvable from package_config.json — the '
        'end-to-end verify gate is the PR\'s headline acceptance criterion '
        'and must actually run, not skip',
      );
    }

    final temp = Directory.systemTemp.createTempSync('zfa_e2e_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // 1. Scaffold the app with the real init command.
    final initOut = StringBuffer();
    final initErr = StringBuffer();
    final initCode = await initCommand().run([
      'demo_app',
    ], CliRunContext(stdout: initOut, stderr: initErr, cwd: temp.path));
    expect(initCode, 0, reason: 'init failed:\n$initErr');

    final appDir = Directory('${temp.path}/demo_app');

    // 2. init already ran `dart pub get` + `dart run build_runner build`, so the
    //    generated zorphy part exists and the app analyzes clean. The pubspec
    //    resolves zuraffa_core from pub.dev (dev.5), with no git or path source.

    // 3. Run the real gate.
    final verifyOut = StringBuffer();
    final verifyErr = StringBuffer();
    final verifyCode = await verifyCommand().run(
      [],
      CliRunContext(stdout: verifyOut, stderr: verifyErr, cwd: appDir.path),
    );

    expect(
      verifyCode,
      0,
      reason:
          'zfa verify failed on the scaffolded app:\n'
          '$verifyOut\n$verifyErr',
    );
    expect(verifyOut.toString(), contains('verify passed'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found (mirrors the
/// `compiles_clean_test.dart` resolver).
Directory? _resolvedZuraffaCoreRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      var uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      if (uri.startsWith('file://')) uri = uri.substring('file://'.length);
      final dir = Directory(uri);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}
