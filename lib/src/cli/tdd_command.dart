/// The `zfa tdd` subcommand group (issue #407).
///
/// The fleet TDD gate names `zfa tdd verify` as the merge evidence for a Dart
/// or Flutter pull request, but the CLI answered `unknown command "tdd"` while
/// the auditor only existed as a standalone binary.
///
/// `zfa tdd verify <feature-dir> [quick|deep|branch]` delegates to the
/// deterministic auditor in `lib/tdd_verify.dart`. `zfa tdd verify --branch
/// [--base <ref>]` audits this branch's own commits instead: for every `lib/`
/// behaviour change, did its failing test land first? That second mode is what
/// makes the gate runnable in a repository without a `.specify/` tree, and it
/// prints the record a pull request body carries.
library;

import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import '../../tdd_verify.dart';
import '../core/errors/zfa_misuse_error.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'process_manager.dart';

/// The `zfa tdd` family usage.
const String _tddUsage =
    'usage: zfa tdd <verify> [arguments]\n'
    '\n'
    'verify  audit TDD evidence for a feature, or for this branch (--branch)';

/// The `zfa tdd verify` usage.
const String _verifyUsage =
    'usage: zfa tdd verify <feature-dir> [quick|deep|branch] [--no-tasks]\n'
    '       zfa tdd verify --branch [--base <ref>]\n'
    '\n'
    'Audits test-first evidence and prints the record a PR body carries.\n'
    '\n'
    '<feature-dir>  a speckit feature directory (spec.md, tdd/test-list.md,\n'
    '               tdd/cycle-log.md); delegates to the deterministic auditor\n'
    '  quick        skip the scoped mutation check\n'
    '  deep         mutate every touched file, not only sources\n'
    '  branch       restrict the feature audit to the branch\'s commits\n'
    '  --no-tasks   do not append remediation stubs to tasks.md\n'
    '  --branch     audit this branch\'s own commits instead: for each lib/\n'
    '               behaviour change, did its failing test land first?\n'
    '  --base <ref> the ref --branch audits against (default: origin/HEAD,\n'
    '               then origin/master, origin/main, master, main)\n'
    '\n'
    'Exit codes: 0 evidence passes, 1 a behaviour is test-after or untested,\n'
    '2 usage error.';

/// Builds the `tdd` command group.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own so it never invokes the real toolchain.
CliCommand tddCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'tdd',
    usage: 'audit test-first evidence (verify)',
    execute: (results, context) => _runGroup(results, context),
    children: [
      CliCommand(
        name: 'verify',
        usage:
            'audit TDD evidence for a feature, or for this branch (--branch)',
        configure: _configureVerify,
        acceptsPositionals: true,
        execute: (results, context) => _runVerify(results, context, processes),
      ),
    ],
  );
}

Future<int> _runGroup(ArgResults results, CliRunContext context) async {
  if (results['help'] == true) {
    context.stdout.writeln(_tddUsage);
    return ExitProtocol.success;
  }
  throw CliUsageException('tdd: missing subcommand');
}

void _configureVerify(ArgParser parser) => parser
  ..addFlag(
    'branch',
    negatable: false,
    help: 'audit this branch\'s commits instead of a feature directory',
  )
  ..addOption('base', help: 'the ref --branch audits against')
  ..addFlag(
    'no-tasks',
    negatable: false,
    help: 'do not append remediation stubs to tasks.md',
  );

Future<int> _runVerify(
  ArgResults results,
  CliRunContext context,
  ZfaProcessManager processes,
) async {
  if (results['help'] == true) {
    context.stdout.writeln(_verifyUsage);
    return ExitProtocol.success;
  }
  const modifierNames = {'quick', 'deep', 'branch'};
  final rest = results.rest;
  final positional = rest.where((a) => !modifierNames.contains(a)).toList();
  if (positional.length > 1) {
    throw CliUsageException(
      'tdd verify: unexpected argument "${positional[1]}"',
    );
  }
  final featureDir = positional.isEmpty ? null : positional.first;
  final branchMode = results['branch'] == true || rest.contains('branch');
  final base = results['base'] as String?;
  final cwd = context.cwd ?? CliRunner.defaultCwd();

  if (featureDir == null) {
    if (!branchMode) {
      throw CliUsageException(
        'tdd verify: missing <feature-dir> (or pass --branch)',
      );
    }
    final BranchAudit audit;
    try {
      audit = runBranchAudit(
        repoRoot: cwd,
        base: base,
        processManager: processes,
      );
    } on ZfaMisuseError catch (error) {
      throw CliUsageException(error.message);
    }
    _writeBranchAudit(audit, context);
    return audit.passed ? ExitProtocol.success : ExitProtocol.failure;
  }

  if (base != null) {
    throw CliUsageException(
      'tdd verify: --base applies to --branch, not a feature audit',
    );
  }
  // Resolve the feature directory against the same cwd `-C` set: a relative
  // path must not be looked up under the process cwd, which `CliRunner` never
  // changes.
  final resolvedFeatureDir = p.isAbsolute(featureDir)
      ? p.normalize(featureDir)
      : p.normalize(p.join(cwd, featureDir));
  if (!Directory(resolvedFeatureDir).existsSync()) {
    throw CliUsageException(
      'tdd verify: no such feature directory: $resolvedFeatureDir',
    );
  }
  final result = runAudit(
    repoRoot: findRepoRoot(Directory(cwd)),
    featureDir: resolvedFeatureDir,
    modifiers: (
      quick: rest.contains('quick'),
      deep: rest.contains('deep'),
      branch: branchMode,
      noTasks: results['no-tasks'] == true,
    ),
    processManager: processes,
  );
  context.stdout.writeln('${result.verdict.label}: ${result.reason}');
  return result.verdict == Verdict.pass ||
          result.verdict == Verdict.passWithGaps
      ? ExitProtocol.success
      : ExitProtocol.failure;
}

void _writeBranchAudit(BranchAudit audit, CliRunContext context) {
  context.stdout.writeln(
    'zfa tdd verify --branch (${audit.base}..${audit.head})',
  );
  if (audit.files.isEmpty) {
    context.stdout.writeln('  no lib/ behaviour changes on this branch');
  }
  for (final file in audit.files) {
    context.stdout.writeln(
      '  ${file.evidence.label.padRight(13)} ${file.source}  ${file.detail}',
    );
  }
  if (audit.passed) {
    context.stdout.writeln(audit.evidenceLine);
  } else {
    context.stderr.writeln(audit.evidenceLine);
    context.stderr.writeln(
      ExitProtocol.fixLine(
        'record the failing test before the behaviour commit, or add the '
        'test-after waiver line to the PR body',
      ),
    );
  }
}
