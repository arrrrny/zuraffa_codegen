import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';

/// `zfa verify` — the generated app's gate (issue #62).
///
/// `zfa init` promises a compiling, verify-clean starter app; `zfa verify`
/// is the command that proves it, running the app's `dart pub get` +
/// `dart analyze` + `dart test` and mapping the result onto the exit
/// protocol. These tests pin the grammar and the no-project error; the real
/// end-to-end run against a scaffolded app is `scaffold_verify_test.dart`.
void main() {
  group('verify command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())
        ..add(initCommand())
        ..add(verifyCommand());
      temp = Directory.systemTemp.createTempSync('zfa_verify_test_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test('a directory with no pubspec.yaml is a usage error', () async {
      final code = await runner.run(
        ['verify', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('no pubspec.yaml'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('verify reports the project it is gating', () async {
      File('${temp.path}/pubspec.yaml').writeAsStringSync('name: demo\n');

      // A fake runner keeps this off the real toolchain; the command only
      // needs to echo the project root before delegating.
      final code = await verifyCommand(
        runner: _okRunner,
      ).run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('verify'));
    });
  });
}

/// A command runner that reports success for every step.
typedef _Run =
    Future<ProcessResult> Function(List<String> argv, String workingDirectory);

_Run get _okRunner =>
    (argv, wd) async => ProcessResult(0, 0, '', '');

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();
