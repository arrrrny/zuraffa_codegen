/// `zfa tdd verify` — deterministic TDD evidence auditor.
///
/// Usage: `dart run zuraffa_codegen:tdd_verify <feature-dir> [quick|deep|branch|--no-tasks]`
library;

import 'dart:io';

import 'package:zuraffa_codegen/tdd_verify.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: tdd_verify <feature-dir> [quick|deep|branch|--no-tasks]',
    );
    exit(64);
  }
  final featureDir = args.first;
  final mods = parseModifiers(args.skip(1).toList());
  final result = runAudit(
    repoRoot: findRepoRoot(Directory.current),
    featureDir: featureDir,
    modifiers: mods,
  );
  stdout.writeln('${result.verdict.label}: ${result.reason}');
  exit(result.verdict == Verdict.fail ? 1 : 0);
}
