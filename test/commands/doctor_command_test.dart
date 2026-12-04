import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';

/// The `zfa doctor` command (ZCG-013 / issue #47).
///
/// `doctor` runs the proof chain and the three-layer skew contract together and
/// maps the combined verdict onto the exit protocol: `0` when both are clean,
/// `1` on a boundary/receipt failure and `3` (drift) on a layer skew. These
/// tests pin the grammar and the exit-code mapping against temp trees.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_doctor_cmd_test_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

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
    // No package_config → skew refuses; doctor maps that to drift.
    final code = await runDoctor([]);
    expect(code, isNonZero);
  });

  test('registers on a CliRunner', () {
    final runner = CliRunner(staleness: _QuietStaleness())
      ..add(doctorCommand());
    expect(runner.commandNames, contains('doctor'));
  });

  group('PATH-shadowing detection (issue #130)', () {
    test(
      'a shadowing zfa earlier on PATH warns and exits 3 under --strict',
      () async {
        final shadowDir = root.path;
        File(
          '$shadowDir/zfa',
        ).writeAsStringSync('#!/bin/sh\necho "zfa v7.6.1"\n');
        final shadow = PathShadow(
          environment: {'PATH': shadowDir},
          shadowedPackage: 'zuraffa',
          shadowedVersion: '7.6.1',
        );

        final out = StringBuffer();
        final err = StringBuffer();
        final code = await doctorCommand(shadow: shadow).run([
          '--strict',
        ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

        final combined = '${out.toString()}\n${err.toString()}';
        expect(combined, contains('resolves to a different package (zuraffa'));
        expect(combined, contains('dart pub global deactivate zuraffa'));
        expect(code, ExitProtocol.drift);
      },
    );

    test('a clean PATH (only this package) does not warn', () async {
      final onlyThis = Directory.systemTemp.createTempSync('zfa_shadow_ok_');
      addTearDown(() {
        if (onlyThis.existsSync()) onlyThis.deleteSync(recursive: true);
      });
      final shadow = PathShadow(
        environment: {'PATH': onlyThis.path},
        shadowedPackage: 'zuraffa',
        shadowedVersion: '7.6.1',
      );

      final err = StringBuffer();
      final shadowOut = StringBuffer();
      final code = await doctorCommand(shadow: shadow).run([
        '--strict',
      ], CliRunContext(stdout: shadowOut, stderr: err, cwd: root.path));
      // The skew layer is still missing in this empty tree, so the strict exit
      // is drift for THAT reason — but the shadow warning must be absent. The
      // command writes to shadowOut, so the assertion must read shadowOut: an
      // assertion on the unused `out` buffer would pass even if the warning
      // were printed (issue #130 review).
      expect(
        shadowOut.toString(),
        isNot(contains('resolves to a different package')),
      );
      expect(code, anyOf(ExitProtocol.success, ExitProtocol.drift));
    });
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
