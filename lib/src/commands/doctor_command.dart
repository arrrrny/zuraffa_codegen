/// The `zfa doctor` subcommand (ZCG-013 / issue #47).
///
/// `zfa doctor` is the operator's one-shot health check: it runs the
/// [ProofChainRunner] (boundary + receipts) and the [SkewContract] (three-layer
/// major/surface compatibility) and prints a combined verdict. It also reports
/// the Day-1 CI wiring - SHA-pinned workflows, least privilege and the
/// zci / mutation-gate setup (issue #760) - as diagnostics, exactly like the
/// v7 migration findings. It exits `0` only
/// when every check is clean, `1` on a boundary/receipt failure, `2` (usage)
/// when a **required** layer cannot be resolved and `3` (the repo's drift code)
/// on a **resolved-but-skewed** layer — the same codes the underlying gates use,
/// so an agent parses one protocol. An **optional** Layer 3 package
/// (`zuraffa` / `zuraffa_flutter`) that does not resolve is reported as
/// `skipped` and still exits `0`; `--strict` escalates that skip back to a
/// failure (issue #129). The command is a pure function of the tree.
library;

import 'package:args/args.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/commands/ci_health.dart';
import 'package:zuraffa_codegen/src/migration/legacy_symbol_migration.dart';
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
  configure: configureDoctorFlags,
  execute: (results, context) => runDoctorChecks(
    context,
    strict: results['strict'] as bool,
    shadow: shadow,
  ),
);

/// Declares doctor's flags, shared by `doctor` and its `audit` alias.
void configureDoctorFlags(ArgParser parser) => parser.addFlag(
  'strict',
  negatable: false,
  help:
      'treat an unresolved optional Layer 3 package as a failure '
      'instead of reporting it as skipped',
);

/// Runs doctor's checks against [context] and returns the exit code.
///
/// Shared by `zfa doctor` and `zfa audit` (issue #868) so the alias can never
/// drift from the command it delegates to. [printOk] is false when the caller
/// prints its own verdict line.
Future<int> runDoctorChecks(
  CliRunContext context, {
  required bool strict,
  PathShadow? shadow,
  bool printOk = true,
}) async {
  final base = context.cwd ?? CliRunner.defaultCwd();

  final shadowFinding = await (shadow ?? PathShadow()).detect();
  if (shadowFinding != null) {
    context.stdout.writeln(PathShadow.warningFor(shadowFinding));
    context.stdout.writeln(PathShadow.fixLine(shadowFinding));
  }

  final proof = ProofChainRunner(root: base, strict: strict).run();
  context.stdout.writeln(proof.report);

  final skew = SkewContract(root: base, strict: strict).run();
  context.stdout.writeln(skew.report);

  // v7 -> v8 migration diagnostics (issue #555): a removed v7 symbol is
  // reported with its exact v8 replacement. It is a warning by default so
  // an in-progress migration does not turn a clean tree red; --strict makes
  // it part of the verdict, like every other strict-only escalation.
  final migrationFindings = const LegacyMigrationScanner().scanDirectory(base);
  if (migrationFindings.isNotEmpty) {
    context.stdout.writeln('v7 -> v8 migration findings:');
    for (final finding in migrationFindings) {
      context.stdout.writeln('  $finding');
    }
    context.stdout.writeln(
      ExitProtocol.fixLine(
        'run `zfa migrate` for the full list and replace each symbol',
      ),
    );
  }

  // Day-1 CI health (issue #760): SHA-pinned workflows, least privilege and
  // the zci / mutation-gate wiring. Like the migration findings it is a
  // warning by default, so a half-migrated tree is not turned red;
  // --strict makes it part of the verdict.
  final ciFindings = CiHealth(root: base).findings();
  if (ciFindings.isNotEmpty) {
    context.stdout.writeln('CI health findings:');
    for (final finding in ciFindings) {
      context.stdout.writeln('  $finding');
    }
    context.stdout.writeln(CiHealth.fixLine());
  }

  if (!proof.ok) return ExitProtocol.failure;
  if (shadowFinding != null && strict) return ExitProtocol.drift;
  switch (skew.outcome) {
    case SkewOutcome.skewed:
      return ExitProtocol.drift;
    case SkewOutcome.unavailable:
      return ExitProtocol.usage;
    case SkewOutcome.skipped:
    case SkewOutcome.clean:
      if (strict && (migrationFindings.isNotEmpty || ciFindings.isNotEmpty)) {
        return ExitProtocol.drift;
      }
      if (printOk) context.stdout.writeln('doctor: OK');
      return ExitProtocol.success;
  }
}
