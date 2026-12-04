/// The `zfa proof` subcommand (ZCG-013 / issue #47).
///
/// `zfa proof check` runs the [ProofChainRunner] over the working directory and
/// maps its verdict onto the process exit code, printing the report and, on any
/// non-clean verdict, the runner's `--> fix:` line. `zfa proof boundary` runs
/// only the [BoundaryHygieneAuditor]; `zfa proof skew` runs the [SkewContract].
///
/// `--strict` grades `ZFA009` (deterministic durable task identity) as a
/// violation. Without it those findings are warnings: the rule is reported so
/// an author can act on it, but the exit code is decided by every other rule.
/// The command is a pure function of its arguments and the tree, so it is
/// exercised end-to-end against temp directories.
library;

import 'dart:convert';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

/// Builds the `proof` command.
CliCommand proofCommand() => CliCommand(
  name: 'proof',
  usage:
      'audit trust boundaries, receipts and layer skew (check|boundary|skew)',
  run: (args, context) async {
    final positionals = rejectUnknownFlags(
      args,
      allowed: const {'--json', '--strict', '--help', '-h'},
    );
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln(_usage);
      return ExitProtocol.success;
    }
    // `--json` and `--strict` are boolean and take no value: `--json=<v>` is a
    // grammar error, not a silent no-op (issue #134 review).
    for (final arg in args) {
      if (arg.startsWith('--json=') || arg.startsWith('--strict=')) {
        throw CliUsageException(
          'proof: ${arg.split('=').first} takes no value',
        );
      }
    }
    final strict = args.contains('--strict');
    final asJson = args.contains('--json');
    final sub = positionals.isEmpty ? 'check' : positionals.first;
    final base = context.cwd ?? CliRunner.defaultCwd();
    final runner = ProofChainRunner(root: base, strict: strict);
    switch (sub) {
      case 'check':
        final result = runner.run();
        if (asJson) {
          context.stdout.writeln(_jsonReport(runner, result));
        } else {
          for (final warning in result.warnings) {
            context.stderr.writeln('proof: warning: ${warning.reportLine}');
          }
          context.stdout.writeln(result.report);
          context.stdout.writeln(_summaryLine(runner, result));
        }
        return result.ok ? ExitProtocol.success : ExitProtocol.failure;
      case 'boundary':
        final findings = BoundaryHygieneAuditor(root: base).audit();
        for (final warning in findings.where((f) => !runner.isViolation(f))) {
          context.stderr.writeln('proof: warning: ${warning.reportLine}');
        }
        final violations = runner.violationsOf(findings);
        if (violations.isEmpty) {
          context.stdout.writeln('proof boundary: OK');
          return ExitProtocol.success;
        }
        context.stderr.writeln(
          'proof boundary: ${violations.length} violation(s):',
        );
        for (final v in violations) {
          context.stderr.writeln('  ${v.reportLine}');
        }
        return ExitProtocol.failure;
      case 'skew':
        final result = SkewContract(root: base).run();
        context.stdout.writeln(result.report);
        return result.ok ? ExitProtocol.success : ExitProtocol.drift;
      default:
        context.stderr.writeln(_usage);
        return ExitProtocol.usage;
    }
  },
);

const _usage =
    'usage: zfa proof <check|boundary|skew> [-C <project>] [--strict] '
    '[--json]\n'
    '\n'
    'check     run the boundary + receipt proof chain (the default)\n'
    'boundary  run only the boundary hygiene auditor\n'
    'skew      run the three-layer skew contract\n'
    '\n'
    'Exit codes: 0 clean, 1 a check failed, 2 usage error, 3 skew drift.\n'
    '  --strict   grade ZFA009 (non-deterministic ZfaTask.extractIdentity)\n'
    '             as a violation instead of a warning\n'
    '  --json     print a machine-readable report of `check` instead of text';

/// The one-line `PASS:` / `FAIL:` verdict, so a CI log can be grepped without
/// parsing the finding list above it.
String _summaryLine(ProofChainRunner runner, ProofChainResult result) {
  final verb = result.ok ? 'PASS' : 'FAIL';
  final errors = result.violations.length;
  final warnings = result.warnings.length;
  return '$verb: zfa proof check ($errors error(s), $warnings warning(s), '
      'strict=${runner.strict}) in ${runner.root}';
}

/// The `--json` report: the verdict, its counts and every finding with its
/// code, location and `--> fix:` hint.
///
/// A warning's severity is reported as `error` under `--strict`-equivalent
/// grading only when the caller asked for it; the report records the grading
/// it ran under in `strict`, so a consumer never re-derives it.
String _jsonReport(ProofChainRunner runner, ProofChainResult result) {
  final findings = <BoundaryViolation>[
    ...result.violations,
    ...result.warnings,
  ];
  Map<String, Object?> toJson(BoundaryViolation finding, String severity) =>
      <String, Object?>{
        'code': finding.code,
        'severity': severity,
        'filePath': finding.filePath,
        'line': finding.line,
        'column': finding.column,
        'message': finding.message,
        'fixHint': finding.rule.fixHint,
      };
  final payload = <String, Object?>{
    'status': result.ok ? 'PASS' : 'FAIL',
    'strict': runner.strict,
    'projectRoot': runner.root,
    'exitCode': result.exitCode,
    'summary': <String, Object?>{
      'errors': result.violations.length,
      'warnings': result.warnings.length,
      'total': findings.length,
    },
    'diagnostics': <Object?>[
      for (final violation in result.violations) toJson(violation, 'error'),
      for (final warning in result.warnings) toJson(warning, 'warning'),
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(payload);
}
