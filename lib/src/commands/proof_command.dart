/// The `zfa proof` subcommand (ZCG-013 / issue #47).
///
/// `zfa proof check` runs the [ProofChainRunner] over the working directory and
/// maps its verdict onto the process exit code, printing the report and, on any
/// non-clean verdict, the runner's `--> fix:` line. `zfa proof boundary` runs
/// only the [BoundaryHygieneAuditor]; `zfa proof skew` runs the [SkewContract].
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
    rejectUnknownFlags(
      args.length > 1 ? args.sublist(1) : const <String>[],
      allowed: const {'--help', '-h'},
    );
    final sub = args.isEmpty ? 'check' : args.first;
    final base = context.cwd ?? CliRunner.defaultCwd();
    switch (sub) {
      case 'check':
        final result = ProofChainRunner(root: base).run();
        context.stdout.writeln(result.report);
        return result.ok ? ExitProtocol.success : ExitProtocol.failure;
      case 'boundary':
        final violations = BoundaryHygieneAuditor(root: base).audit();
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
        context.stderr.writeln(
          'usage: zfa proof <check|boundary|skew> [-C <project>]',
        );
        return ExitProtocol.usage;
    }
  },
);
