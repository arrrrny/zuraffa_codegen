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
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
