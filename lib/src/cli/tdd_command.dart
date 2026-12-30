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

/// The test-after waiver grammar, shared by the group and verify help.
///
/// It lives in [CliCommand.help], not [CliCommand.usage]: the one-line usage
/// stays renderable in the command table.
const String _waiverUsage =
    'Test-after waiver ($tddWaiverPath at the repository root):\n'
    '  <path-or-glob>  <reason>\n'
    '  one entry per line, matched against the changed lib/ path (a glob\n'
    '  may use *, **, ? and [...]); the reason is mandatory. A waived row\n'
    '  still prints, labelled WAIVED, and no longer fails --branch. Blank\n'
    '  lines and lines starting with # are ignored.';

/// Builds the `tdd` command group.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own so it never invokes the real toolchain.
CliCommand tddCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'tdd',
    usage: 'audit test-first evidence (verify)',
    help: _waiverUsage,
    execute: (results, context) => _runGroup(results, context),
    children: [
      CliCommand(
        name: 'verify',
        usage:
            'audit TDD evidence for a feature, or for this branch (--branch)',
        help: _waiverUsage,
        configure: _configureVerify,
        acceptsPositionals: true,
        execute: (results, context) => _runVerify(results, context, processes),
      ),
    ],
  );
}

Future<int> _runGroup(ArgResults results, CliRunContext context) async {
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
  const modifierNames = {'quick', 'deep', 'branch'};
  final rest = results.rest;
  // The first positional is the feature directory; modifiers are only the
  // args after it, so a feature directory named quick/deep/branch is not
  // swallowed as a modifier (issue #2049).
  final featureDir = rest.isEmpty ? null : rest.first;
  final modifierArgs = featureDir == null ? rest : rest.skip(1);
  final unexpected = modifierArgs
      .where((a) => !modifierNames.contains(a))
      .toList();
  if (unexpected.isNotEmpty) {
    throw CliUsageException(
      'tdd verify: unexpected argument "${unexpected[0]}"',
    );
  }
  final branchMode =
      results['branch'] == true || modifierArgs.contains('branch');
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
      context.stderr
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine(error.fixHint));
      return ExitProtocol.usage;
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
      quick: modifierArgs.contains('quick'),
      deep: modifierArgs.contains('deep'),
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
    final label = (file.waived ? 'WAIVED' : file.evidence.label).padRight(13);
    context.stdout.writeln('  $label ${file.source}  ${file.detail}');
  }
  if (audit.passed) {
    context.stdout.writeln(audit.evidenceLine);
  } else {
    context.stderr.writeln(audit.evidenceLine);
    context.stderr.writeln(
      ExitProtocol.fixLine(
        'record the failing test before the behaviour commit, or record the '
        'test-after waiver in $tddWaiverPath',
      ),
    );
  }
}
