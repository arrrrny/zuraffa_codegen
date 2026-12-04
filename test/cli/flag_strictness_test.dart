import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/catalog_command.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/entity_command.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/src/commands/self_host_command.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';

/// The flag-strictness contract (issue #132).
///
/// Every registered command MUST reject an unknown flag with the usage exit
/// code (`2`) and a `--> fix:` line naming that command's `--help`, so a typo
/// can never become a false green. This is the table-driven gate the issue's
/// acceptance names: one row per registered command, the same bogus flag, the
/// same expected exit.
///
/// The rows mirror `bin/zfa.dart`'s registration set. `verify` is driven with
/// a fake runner so the strictness check fires before any toolchain step; the
/// bogus-flag grammar error must win over the missing-pubspec check.
void main() {
  /// A flag no command declares — the canonical typo probe.
  const bogus = '--totally-bogus-flag';

  /// Builds the full command set exactly as `bin/zfa.dart` registers it.
  CliRunner fullRunner({VerifyRunner? verifyRunner}) => CliRunner()
    ..add(catalogCommand(registry: zfaDefaultRegistry()))
    ..add(selfHostCommand())
    ..add(entityCommand())
    ..add(initCommand())
    ..add(verifyCommand(runner: verifyRunner))
    ..add(proofCommand())
    ..add(doctorCommand());

  group('unknown-flag strictness (issue #132)', () {
    test('every registered command rejects a bogus flag with exit 2', () async {
      final runner = fullRunner(
        verifyRunner: (_, _) async => ProcessResult(0, 0, '', ''),
      );
      for (final name in runner.commandNames) {
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await runner.run([name, bogus], out: out, err: err);
        expect(
          code,
          ExitProtocol.usage,
          reason:
              '`$name $bogus` must exit 2, got $code\n'
              'stdout: ${out.toString()}\nstderr: ${err.toString()}',
        );
        expect(
          err.toString(),
          contains('--> fix: run `zfa $name --help`'),
          reason: '`$name $bogus` must print the per-command fix line',
        );
      }
    });

    test('proof check rejects --strict (never a silent no-op)', () async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await fullRunner().run(
        ['proof', 'check', '--strict'],
        out: out,
        err: err,
      );
      expect(
        code,
        ExitProtocol.usage,
        reason:
            '`proof check --strict` must exit 2, got $code\n'
            'stdout: ${out.toString()}\nstderr: ${err.toString()}',
      );
      expect(err.toString(), contains('--> fix: run `zfa proof --help`'));
    });

    test(
      'self-host <sub> --bogus prints the fix line (grammar error after sub)',
      () async {
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await fullRunner().run(
          ['self-host', 'verify', bogus],
          out: out,
          err: err,
        );
        expect(
          code,
          ExitProtocol.usage,
          reason:
              '`self-host verify $bogus` must exit 2, got $code\n'
              'stdout: ${out.toString()}\nstderr: ${err.toString()}',
        );
        expect(err.toString(), contains('--> fix: run `zfa self-host --help`'));
      },
    );

    test(
      'a declared flag still takes effect (catalog --json emits JSON)',
      () async {
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await fullRunner().run(
          ['catalog', '--json'],
          out: out,
          err: err,
        );
        expect(code, 0, reason: 'exit 0\nstderr: ${err.toString()}');
        expect(
          jsonDecode(out.toString()),
          isA<Map<String, dynamic>>(),
          reason:
              '`catalog --json` must emit a JSON object, got: ${out.toString()}',
        );
      },
    );

    test(
      'catalog rejects --json=<value> (boolean flag takes no value)',
      () async {
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await fullRunner().run(
          ['catalog', '--json=true'],
          out: out,
          err: err,
        );
        expect(
          code,
          ExitProtocol.usage,
          reason:
              '`catalog --json=true` must exit 2, got $code\n'
              'stdout: ${out.toString()}\nstderr: ${err.toString()}',
        );
        expect(err.toString(), contains('--> fix: run `zfa catalog --help`'));
      },
    );
  });
}
