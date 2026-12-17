/// The `zfa audit` subcommand (zuraffa_codegen#868).
///
/// `zfa audit` is the canonical app-gate entrypoint: it runs everything
/// `zfa doctor` runs (the proof chain, the three-layer skew contract, the v7
/// migration scan and the Day-1 CI health findings) and adds the
/// architecture/codegen hygiene pass on a consumer application when `--app`
/// names one. The exit codes are doctor's, so an agent parses one protocol:
/// `0` clean, `1` a proof/hygiene failure, `2` usage, `3` drift.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';
import 'package:zuraffa_codegen/src/proof/app_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// Builds the `audit` command.
///
/// [shadow] is the PATH-shadow probe (issue #130); when omitted the command
/// builds one from the live environment, exactly like `doctor`.
CliCommand auditCommand({PathShadow? shadow}) => CliCommand(
  name: 'audit',
  usage: 'run the doctor health checks plus architecture/codegen hygiene',
  configure: (parser) => parser
    ..addFlag(
      'strict',
      negatable: false,
      help:
          'treat an unresolved optional Layer 3 package as a failure '
          'instead of reporting it as skipped',
    )
    ..addOption(
      'app',
      help:
          'also audit the consumer application at <path> for hand-written '
          'v7 glue (ZFA015-ZFA018, ZFA020)',
    ),
  execute: (results, context) async {
    final strict = results['strict'] as bool;
    final app = results['app'] as String?;
    final base = context.cwd ?? CliRunner.defaultCwd();

    final doctorCode = await runDoctorChecks(
      context,
      strict: strict,
      shadow: shadow,
      printOk: false,
    );
    if (doctorCode != ExitProtocol.success) return doctorCode;

    if (app != null) {
      final appRoot = p.normalize(p.absolute(p.join(base, app)));
      if (!Directory(p.join(appRoot, 'lib')).existsSync()) {
        throw CliUsageException(
          'audit: --app <path> must be a consumer app with a lib/ tree: '
          '$appRoot',
        );
      }
      final findings = AppHygieneAuditor(root: appRoot).audit();
      if (findings.isNotEmpty) {
        context.stderr.writeln(
          'audit: ${findings.length} architecture/codegen hygiene finding(s):',
        );
        for (final finding in findings) {
          context.stderr.writeln('  ${finding.reportLine}');
        }
        context.stderr.writeln(
          ExitProtocol.fixLine(
            'apply each finding\'s fix in the app, then re-run `zfa audit`',
          ),
        );
        return ExitProtocol.failure;
      }
    }

    context.stdout.writeln('audit: OK');
    return ExitProtocol.success;
  },
);
