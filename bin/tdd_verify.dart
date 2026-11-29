/// `zfa tdd verify` — deterministic TDD evidence auditor.
///
/// Usage: `dart run zuraffa_codegen:tdd_verify <feature-dir> [quick|deep|branch|--no-tasks]`
library;

import 'dart:io';

import 'package:path/path.dart' as p;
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
    repoRoot: _findRepoRoot(Directory.current),
    featureDir: featureDir,
    modifiers: mods,
  );
  stdout.writeln('${result.verdict.label}: ${result.reason}');
  exit(result.verdict == Verdict.fail ? 1 : 0);
}

/// Walk upward from [start] to the nearest ancestor holding a `.specify/`
/// directory, so the CLI works from any subdirectory. Falls back to [start]
/// when none is found (the audit then reports its usual BLOCKED reason).
String _findRepoRoot(Directory start) {
  var dir = start;
  while (true) {
    if (Directory(p.join(dir.path, '.specify')).existsSync()) {
      return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) return start.path;
    dir = parent;
  }
}
