/// The `zfa doctor` subcommand (ZCG-013 / issue #47).
///
/// `zfa doctor` is the operator's one-shot health check: it runs the
/// [ProofChainRunner] (boundary + receipts) and the [SkewContract] (three-layer
/// major/surface compatibility) and prints a combined verdict. It exits `0` only
/// when every check is clean, `1` on a boundary/receipt failure, `2` (usage)
/// when a **required** layer cannot be resolved and `3` (the repo's drift code)
/// on a **resolved-but-skewed** layer — the same codes the underlying gates use,
/// so an agent parses one protocol. An **optional** Layer 3 package
/// (`zuraffa` / `zuraffa_flutter`) that does not resolve is reported as
/// `skipped` and still exits `0`; `--strict` escalates that skip back to a
/// failure (issue #129). The command is a pure function of the tree.
library;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

/// Builds the `doctor` command.
///
/// [shadow] is the PATH-shadow probe (issue #130); when omitted the command
/// builds one from the live environment. A shadowing `zfa` prints a warning and,
/// under `--strict`, forces the drift exit code (`3`).
CliCommand doctorCommand({PathShadow? shadow}) => CliCommand(
  name: 'doctor',
  usage: 'run the proof chain + three-layer skew health check',
  run: (args, context) async {
    rejectUnknownFlags(args, allowed: const {'--strict', '--help', '-h'});
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln(
        'usage: zfa doctor [-C <project>] [--strict]\n'
        '\n'
        'Runs the proof chain (boundary + receipts) and the three-layer skew\n'
        'check. Exit codes: 0 clean, 1 proof failure, 2 a required layer is\n'
        'unavailable, 3 a layer is resolved but skewed.\n'
        '  --strict   treat an unresolved optional Layer 3 package as a failure\n'
        '             instead of reporting it as skipped',
      );
      return ExitProtocol.success;
    }
    final strict = args.contains('--strict');
    final base = context.cwd ?? CliRunner.defaultCwd();

    final shadowFinding = await (shadow ?? PathShadow()).detect();
    if (shadowFinding != null) {
      context.stdout.writeln(PathShadow.warningFor(shadowFinding));
      context.stdout.writeln(PathShadow.fixLine(shadowFinding));
    }

    final proof = ProofChainRunner(root: base).run();
    context.stdout.writeln(proof.report);

    final skew = SkewContract(root: base, strict: strict).run();
    context.stdout.writeln(skew.report);

    if (!proof.ok) return ExitProtocol.failure;
    if (shadowFinding != null && strict) return ExitProtocol.drift;
    switch (skew.outcome) {
      case SkewOutcome.skewed:
        return ExitProtocol.drift;
      case SkewOutcome.unavailable:
        return ExitProtocol.usage;
      case SkewOutcome.skipped:
      case SkewOutcome.clean:
        context.stdout.writeln('doctor: OK');
        return ExitProtocol.success;
    }
  },
);
