import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';

/// The `zfa doctor` command (ZCG-013 / issue #47).
///
/// `doctor` runs the proof chain and the three-layer skew contract together and
/// maps the combined verdict onto the exit protocol: `0` when both are clean,
/// `1` on a boundary/receipt failure, `2` (usage) when a required layer cannot
/// be resolved and `3` (drift) on a resolved-but-skewed layer. An optional
/// Layer 3 package that does not resolve is reported as `skipped` and still
/// exits `0` unless `--strict` escalates it (issue #129). These tests pin the
/// grammar and the exit-code mapping against temp trees.
void main() {
  late Directory root;
  final packages = <dynamic>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_doctor_cmd_test_');
    packages.clear();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a package at [name] with [version] and a package_config that
  /// resolves it from a `file://` root under the temp tree.
  void writePackage(String name, String version) {
    final pkgDir = Directory('${root.path}/packages/$name')
      ..createSync(recursive: true);
    File(
      '${pkgDir.path}/pubspec.yaml',
    ).writeAsStringSync('name: $name\nversion: $version\n');
    File('${pkgDir.path}/lib/$name.dart').parent.createSync(recursive: true);
    File('${pkgDir.path}/lib/$name.dart').writeAsStringSync('library;\n');

    packages.add({
      'name': name,
      'rootUri': 'file://${pkgDir.path}',
      'packageUri': 'lib/',
      'languageVersion': '3.11',
    });
    final config = <String, dynamic>{'configVersion': 2, 'packages': packages};
    File(
      '${root.path}/.dart_tool/package_config.json',
    ).parent.createSync(recursive: true);
    File(
      '${root.path}/.dart_tool/package_config.json',
    ).writeAsStringSync(jsonEncode(config));
  }

  Future<int> runDoctor(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    return doctorCommand().run(
      args,
      CliRunContext(stdout: out, stderr: err, cwd: root.path),
    );
  }

  test('--help is a success', () async {
    final code = await runDoctor(['--help']);
    expect(code, ExitProtocol.success);
  });

  test('exits non-zero when the tree has no resolved layers', () async {
    // No package_config → the required core layer is unavailable.
    final code = await runDoctor([]);
    expect(code, isNonZero);
  });

  test('exits 0 when only an optional Layer 3 package is unresolved', () async {
    // core + zuraffa resolve; zuraffa_flutter (optional) does not → skipped, 0.
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.success);
  });

  test('exits usage (2) when a required layer is unresolved', () async {
    // zuraffa_core (required) missing → the command cannot run as invoked.
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.usage);
  });

  test('exits drift (3) on a resolved-but-skewed layer', () async {
    // core on the wrong major → resolved but skewed → drift.
    writePackage('zuraffa_core', '7.2.0');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.drift);
  });

  test('--strict escalates a skipped optional layer to a failure', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    final code = await runDoctor(['--strict']);

    expect(code, isNot(ExitProtocol.success));
    expect(code, ExitProtocol.usage);
  });

  test('registers on a CliRunner', () {
    final runner = CliRunner(staleness: _QuietStaleness())
      ..add(doctorCommand());
    expect(runner.commandNames, contains('doctor'));
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
