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
      allowed: const {'--strict', '--help', '-h'},
    );
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln(_usage);
      return ExitProtocol.success;
    }
    final strict = args.contains('--strict');
    final sub = positionals.isEmpty ? 'check' : positionals.first;
    final base = context.cwd ?? CliRunner.defaultCwd();
    final runner = ProofChainRunner(root: base, strict: strict);
    switch (sub) {
      case 'check':
        final result = runner.run();
        for (final warning in result.warnings) {
          context.stderr.writeln('proof: warning: ${warning.reportLine}');
        }
        context.stdout.writeln(result.report);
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
    'usage: zfa proof <check|boundary|skew> [-C <project>] [--strict]\n'
    '\n'
    'check     run the boundary + receipt proof chain (the default)\n'
    'boundary  run only the boundary hygiene auditor\n'
    'skew      run the three-layer skew contract\n'
    '\n'
    'Exit codes: 0 clean, 1 a check failed, 2 usage error, 3 skew drift.\n'
    '  --strict   grade ZFA009 (non-deterministic ZfaTask.extractIdentity)\n'
    '             as a violation instead of a warning';
