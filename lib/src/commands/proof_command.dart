/// The `zfa proof` subcommand (ZCG-013 / issue #47).
///
/// `zfa proof check` runs the [ProofChainRunner] over the working directory and
/// maps its verdict onto the process exit code, printing the report and, on any
/// non-clean verdict, the runner's `--> fix:` line. `zfa proof boundary` runs
/// only the [BoundaryHygieneAuditor]; `zfa proof skew` runs the [SkewContract].
///
/// `--app <path>` switches the boundary phase from "is this generated package
/// clean" to "does this consumer application consume the framework completely"
/// (issue #230): [AppHygieneAuditor] reports `ZFA015`–`ZFA018`, `ZFA020`
/// over the app's `lib/` tree instead of the package chain.
///
/// `--strict` grades `ZFA009` (deterministic durable task identity) as a
/// violation. Without it those findings are warnings: the rule is reported so
/// an author can act on it, but the exit code is decided by every other rule.
/// The command is a pure function of its arguments and the tree, so it is
/// exercised end-to-end against temp directories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/proof/app_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

/// Builds the `proof` command.
CliCommand proofCommand() => CliCommand(
  name: 'proof',
  usage:
      'audit trust boundaries, receipts and layer skew (check|boundary|skew)',
  configure: _configureProof,
  execute: (results, context) => _run(results, context, sub: 'check'),
  children: [
    CliCommand(
      name: 'check',
      usage: 'run the boundary + receipt proof chain (the default)',
      configure: _configureProof,
      execute: (results, context) => _run(results, context, sub: 'check'),
    ),
    CliCommand(
      name: 'boundary',
      usage: 'run only the boundary hygiene auditor',
      configure: _configureProof,
      execute: (results, context) => _run(results, context, sub: 'boundary'),
    ),
    CliCommand(
      name: 'skew',
      usage: 'run the three-layer skew contract',
      configure: _configureProof,
      execute: (results, context) => _run(results, context, sub: 'skew'),
    ),
  ],
);

/// Declares the options shared by `proof` and its three operations.
///
/// They are declared on the parent and on every child, so both placements keep
/// working: `zfa proof --json check` and `zfa proof check --json`.
void _configureProof(ArgParser parser) => parser
  ..addFlag(
    'json',
    negatable: false,
    help: 'print a machine-readable report of `check` instead of text',
  )
  ..addFlag(
    'strict',
    negatable: false,
    help:
        'grade ZFA009 (non-deterministic ZfaTask.extractIdentity) as a '
        'violation instead of a warning',
  )
  ..addOption(
    'app',
    help:
        'audit the consumer application at <path> for hand-written v7 '
        'glue (ZFA015-ZFA018, ZFA020) instead of the package chain',
  );

Future<int> _run(
  ArgResults results,
  CliRunContext context, {
  required String sub,
}) async {
  final strict = results['strict'] as bool;
  final asJson = results['json'] as bool;
  final base = context.cwd ?? CliRunner.defaultCwd();
  final app = results['app'] as String?;
  if (app != null && sub != 'check') {
    throw CliUsageException(
      'proof: --app audits a consumer application through `check`, not '
      '`$sub`',
    );
  }
  final runner = ProofChainRunner(root: base, strict: strict);
  switch (sub) {
    case 'check':
      if (app != null) {
        final appRoot = p.normalize(p.absolute(p.join(base, app)));
        if (!Directory(p.join(appRoot, 'lib')).existsSync()) {
          throw CliUsageException(
            'proof: --app <path> must be a consumer app with a lib/ tree: '
            '$appRoot',
          );
        }
        return _runAppAudit(
          app: appRoot,
          strict: strict,
          asJson: asJson,
          context: context,
        );
      }
      // The single source of truth: one typed ProofReport from the same
      // chain walk the text form renders, so `--json` and the terminal
      // output can never disagree about the verdict.
      final report = await runner.runReport(projectRoot: base, strict: strict);
      if (asJson) {
        context.stdout.writeln(jsonEncode(_wireReport(report)));
      } else {
        _writeTextReport(report, out: context.stdout, err: context.stderr);
      }
      return report.passed ? ExitProtocol.success : ExitProtocol.failure;
    case 'boundary':
      final findings = BoundaryHygieneAuditor(root: base).audit();
      final warnings = findings.where((f) => !runner.isViolation(f)).toList();
      final violations = runner.violationsOf(findings);
      if (asJson) {
        final report = _boundaryReport(
          root: base,
          strict: strict,
          warnings: warnings,
          violations: violations,
        );
        context.stdout.writeln(jsonEncode(_wireReport(report)));
        return report.passed ? ExitProtocol.success : ExitProtocol.failure;
      }
      for (final warning in warnings) {
        context.stderr.writeln('proof: warning: ${warning.reportLine}');
      }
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
      final result = SkewContract(root: base, strict: strict).run();
      if (asJson) {
        context.stdout.writeln(
          jsonEncode({
            'ok': result.ok,
            'outcome': result.outcome.name,
            'report': result.report,
          }),
        );
      } else {
        context.stdout.writeln(result.report);
      }
      return result.ok ? ExitProtocol.success : ExitProtocol.drift;
    default:
      context.stderr.writeln(_usage);
      return ExitProtocol.usage;
  }
}

/// Builds the [ProofReport] that `boundary --json` prints from the boundary
/// auditor's findings, reusing the same [BoundaryViolation.toDiagnostic]
/// conversion the receipt chain uses so the JSON cannot disagree with the text
/// verdict about what is a violation. The process exit mirrors `check`:
/// non-zero when the boundary does not pass.
ProofReport _boundaryReport({
  required String root,
  required bool strict,
  required List<BoundaryViolation> warnings,
  required List<BoundaryViolation> violations,
}) {
  final diagnostics = <ProofDiagnostic>[
    for (final v in violations) v.toDiagnostic(strict: strict),
    for (final w in warnings) w.toDiagnostic(strict: strict),
  ]..sort(ProofReport.compareDiagnostics);
  return ProofReport(
    projectRoot: root,
    strict: strict,
    passed: violations.isEmpty,
    exitCode: violations.isEmpty
        ? ProofReport.exitClean
        : ProofChainRunner.exitBoundary,
    diagnostics: diagnostics,
  );
}

/// Runs the consumer-application audit (`--app`) and maps it onto the exit
/// codes: a finding fails the run, a clean tree passes.
int _runAppAudit({
  required String app,
  required bool strict,
  required bool asJson,
  required CliRunContext context,
}) {
  final diagnostics = AppHygieneAuditor(root: app).audit();
  final report = ProofReport(
    projectRoot: app,
    strict: strict,
    passed: diagnostics.isEmpty,
    exitCode: diagnostics.isEmpty
        ? ProofReport.exitClean
        : ProofChainRunner.exitBoundary,
    diagnostics: diagnostics,
  );
  if (asJson) {
    context.stdout.writeln(jsonEncode(_wireReport(report)));
  } else {
    _writeTextReport(report, out: context.stdout, err: context.stderr);
  }
  return report.passed ? ExitProtocol.success : ExitProtocol.failure;
}

/// The usage text for the `proof` family.
const _usage =
    'usage: zfa proof <check|boundary|skew> [-C <project>] [--strict] '
    '[--json] [--app <path>]\n'
    '\n'
    'check     run the boundary + receipt proof chain (the default)\n'
    'boundary  run only the boundary hygiene auditor\n'
    'skew      run the three-layer skew contract\n'
    '\n'
    'Exit codes: 0 clean, 1 a check failed, 2 usage error, 3 skew drift.\n'
    '  --strict   grade ZFA009 (non-deterministic ZfaTask.extractIdentity)\n'
    '             as a violation instead of a warning\n'
    '  --json     print a machine-readable report of `check` instead of text\n'
    '  --app      audit the consumer application at <path> for hand-written\n'
    '             v7 glue (ZFA015-ZFA018, ZFA020) instead of the package chain';

/// Writes the terminal form of [report]: the findings, then the one-line
/// `PASS:` / `FAIL:` verdict, so a CI log can be grepped without parsing the
/// finding list above it.
///
/// The split is by verdict, so each stream means one thing:
///
///  * a **passing** run writes its findings to [err] — a warning as
///    `proof: warning: ...` with its `--> fix:` line — keeping stdout to the
///    `OK` and `PASS:` lines, so `zfa proof check > log` stays clean;
///  * a **failing** run writes its findings to [out], each with its `--> fix:`
///    line, because the report is the command's output a CI captures.
void _writeTextReport(
  ProofReport report, {
  required StringSink out,
  required StringSink err,
}) {
  if (report.passed && report.diagnostics.isEmpty) {
    out.writeln('proof: OK (receipts clean, no boundary violations)');
  }
  final findings = report.passed ? err : out;
  final prefix = report.passed ? 'proof: warning: ' : '';
  for (final diagnostic in report.diagnostics) {
    findings.writeln('$prefix${diagnostic.reportLine}');
    findings.writeln('  ${diagnostic.fixHint}');
  }
  final verb = report.passed ? 'PASS' : 'FAIL';
  out.writeln(
    '$verb: zfa proof check (${report.errorCount} error(s), '
    '${report.warningCount} warning(s), strict=${report.strict}) '
    'in ${report.projectRoot}',
  );
}

/// The `--json` wire form of [report].
///
/// The one CLI-specific transform: a diagnostic's [ProofDiagnostic.fixHint]
/// begins with `--> fix:` for the terminal, and the wire carries the hint
/// without that prefix — the `fixHint` key already names it. Everything else
/// is [ProofReport.toJson] verbatim.
Map<String, Object?> _wireReport(ProofReport report) {
  final wire = report.toJson();
  final diagnostics = (wire['diagnostics'] as List<Object?>)
      .map(
        (raw) => <String, Object?>{
          for (final entry in (raw as Map<String, Object?>).entries)
            if (entry.key == 'fixHint')
              'fixHint': _stripFixPrefix(entry.value as String)
            else
              entry.key: entry.value,
        },
      )
      .toList(growable: false);
  return <String, Object?>{...wire, 'diagnostics': diagnostics};
}

const String _fixPrefix = '--> fix: ';

String _stripFixPrefix(String hint) =>
    hint.startsWith(_fixPrefix) ? hint.substring(_fixPrefix.length) : hint;
