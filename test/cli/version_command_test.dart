import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/version_command.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// The `zfa --version` / `-v` surface (issue #130).
///
/// Before the fix `zfa --version` answered `unknown command "--version"`,
/// exit 2, so every script that probes a generator version broke. The version
/// command prints `zuraffa_codegen <version>` plus the bound `zuraffa_core` and
/// `zorphy` versions — the three-layer skew answer in one line.
void main() {
  Future<({int code, String out})> runVersion(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = versionCommand().run(
      args,
      CliRunContext(stdout: out, stderr: err),
    );
    return code.then((c) => (code: c, out: out.toString()));
  }

  test('prints the package name and version on the first line', () async {
    final r = await runVersion([]);
    expect(r.code, ExitProtocol.success);
    expect(r.out, contains('zuraffa_codegen $packageVersion'));
  });

  test('reports the bound zuraffa_core and zorphy versions', () async {
    final r = await runVersion([]);
    expect(r.out, contains('zuraffa_core'));
    expect(r.out, contains('zorphy'));
  });

  test('--help is a success and documents the flag', () async {
    final r = await runVersion(['--help']);
    expect(r.code, ExitProtocol.success);
    expect(r.out.toLowerCase(), contains('version'));
  });

  test('trimmedVersion strips surrounding quotes', () {
    expect(trimmedVersion(' "1.2.3"'), '1.2.3');
    expect(trimmedVersion(" '1.2.3'"), '1.2.3');
    expect(trimmedVersion(' 1.2.3 '), '1.2.3');
    expect(trimmedVersion(' ""'), '');
  });

  test(
    'the CliRunner routes --version and -v to the version command',
    () async {
      for (final flag in ['--version', '-v']) {
        final out = StringBuffer();
        final err = StringBuffer();
        final runner = CliRunner.withVersionFlag();
        final code = await runner.run([flag], out: out, err: err);
        expect(code, ExitProtocol.success, reason: '$flag exit');
        expect(out.toString(), contains('zuraffa_codegen $packageVersion'));
        expect(err.toString(), isNot(contains('unknown command')));
      }
    },
  );
}
