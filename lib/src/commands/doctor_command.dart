/// The `zfa doctor` subcommand (ZCG-013 / issue #47).
///
/// `zfa doctor` is the operator's one-shot health check: it runs the
/// [ProofChainRunner] (boundary + receipts) and the [SkewContract] (three-layer
/// major/surface compatibility) and prints a combined verdict. It exits `0`
/// only when every check is clean, `1` on a boundary/receipt failure and `3`
/// (the repo's drift code) on a layer skew — the same codes the underlying
/// gates use, so an agent parses one protocol. The command is a pure function
/// of the tree.
library;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

/// Builds the `doctor` command.
CliCommand doctorCommand() => CliCommand(
  name: 'doctor',
  usage: 'run the proof chain + three-layer skew health check',
  run: (args, context) async {
    rejectUnknownFlags(args, allowed: const {'--help', '-h'});
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln('usage: zfa doctor [-C <project>]');
      return ExitProtocol.success;
    }
    final base = context.cwd ?? CliRunner.defaultCwd();

    final proof = ProofChainRunner(root: base).run();
    context.stdout.writeln(proof.report);

    final skew = SkewContract(root: base).run();
    context.stdout.writeln(skew.report);

    if (!proof.ok) return ExitProtocol.failure;
    if (!skew.ok) return ExitProtocol.drift;
    context.stdout.writeln('doctor: OK');
    return ExitProtocol.success;
  },
);
