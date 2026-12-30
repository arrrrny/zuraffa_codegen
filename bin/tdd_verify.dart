/// `zfa tdd verify` — deterministic TDD evidence auditor.
///
/// Usage: `dart run zuraffa_codegen:tdd_verify <feature-dir> [quick|deep|branch|--no-tasks]`
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: tdd_verify <feature-dir> [quick|deep|branch|--no-tasks]',
    );
    exit(ExitProtocol.usage);
  }
  if (args.contains('--branch') || args.contains('--base')) {
    stderr.writeln(
      'tdd_verify: --branch/--base are deprecated; use '
      '"zfa tdd verify --branch [--base <ref>]" instead.',
    );
    exit(ExitProtocol.usage);
  }
  final featureDir = args.first;
  final mods = parseModifiers(args.skip(1).toList());
  final result = runAudit(
    repoRoot: findRepoRoot(Directory.current),
    featureDir: featureDir,
    modifiers: mods,
  );
  stdout.writeln('${result.verdict.label}: ${result.reason}');
  exit(
    result.verdict == Verdict.pass || result.verdict == Verdict.passWithGaps
        ? ExitProtocol.success
        : ExitProtocol.failure,
  );
}
