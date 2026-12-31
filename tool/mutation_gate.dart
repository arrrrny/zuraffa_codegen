/// `mutation_gate` — the TDD file-pairing gate for this package.
///
/// `--check-tdd-pairing [--all]` fails when a hand-written source under
/// `lib/**` (top-level `lib/*.dart` and `lib/src/**`) has no paired
/// `test/**_test.dart`. Generated parts (`*.zorphy.dart`, `*.g.dart`,
/// `*.zfa.dart`) are exempt: they are builder output, pinned by the contract
/// suite the same descriptors emit. The two pure export barrels in
/// [_pairingAllowlist] are allowlisted, never silently.
///
/// Everything else this tool used to do — scope parsing, shard partition, shard
/// manifest emission, report grading and the textual mutant runner — now comes
/// from the published `zuraffa_mutation_gate`, the same package `zorphy` and
/// `zuraffa_core` run. Use `scripts/mutation_gate.sh` for those modes:
///
///   scripts/mutation_gate.sh --list-scope
///   scripts/mutation_gate.sh --emit-shard-config 0/12 shard-0.xml
///   scripts/mutation_gate.sh --run mutation-scope.xml       # sweep + grade
///   scripts/mutation_gate.sh --base origin/master --head HEAD --report …
///
/// Pairing is not a mutation concern, which is why it stays here and the rest
/// does not.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';

Future<void> main(List<String> args) async {
  // The pairing rule only understands one mode; anything else is a usage error
  // that names the replacement, so a stale CI step fails loudly instead of
  // silently pairing.
  if (!args.contains('--check-tdd-pairing')) {
    stderr.writeln(
      'usage: mutation_gate --check-tdd-pairing [--all]\n'
      'The mutation gate itself lives in the shared package: use\n'
      '`scripts/mutation_gate.sh` (--list-scope, --emit-shard-config, --run,\n'
      '--report, --shard).',
    );
    exit(ExitProtocol.usage);
  }
  exit(
    await _checkPairing(
      _findRepoRoot(Directory.current),
      all: args.contains('--all'),
    ),
  );
}

/// Pure export barrels: the package entry points that re-export the `lib/src`
/// tree and are held by their own contract tests, not by a 1:1 mirror pairing.
/// Explicit and documented (issue #2047) — never silent.
const _pairingAllowlist = <String>{
  'lib/builder.dart',
  'lib/graphql.dart',
  'lib/zuraffa_codegen.dart',
};

/// The sources held to pairing: every changed non-generated `lib/**` file, or
/// with `--all` the whole tree. Top-level `lib/*.dart` is included like
/// `lib/src/**` (#2047); the barrels in [_pairingAllowlist] are excluded.
Future<int> _checkPairing(String repoRoot, {required bool all}) async {
  final sources = all
      ? <String>[
          for (final entity in Directory(
            p.join(repoRoot, 'lib'),
          ).listSync(recursive: true))
            if (entity is File && entity.path.endsWith('.dart'))
              p.relative(entity.path, from: repoRoot).replaceAll(r'\', '/'),
        ]
      : await _changedSources(repoRoot);
  final unpaired = findUnpairedSources(repoRoot, [
    for (final source in sources)
      if (!isGeneratedPart(source)) source,
  ], allowlist: _pairingAllowlist);
  if (unpaired.isEmpty) {
    stdout.writeln('mutation_gate: every source has a paired test');
    return 0;
  }
  stderr.writeln('mutation_gate: FAIL — unpaired sources:');
  for (final source in unpaired) {
    stderr.writeln('  $source -> ${pairedTestPath(source)}');
  }
  return 1;
}

/// `lib/**` sources (top-level and `lib/src/`) touched by the branch, against
/// the default branch.
Future<List<String>> _changedSources(String repoRoot) async {
  final base = await _git(repoRoot, ['rev-parse', '--verify', 'origin/master']);
  final range = base == null ? 'HEAD~1..HEAD' : '$base..HEAD';
  final out = await _git(repoRoot, ['diff', '--name-only', range]);
  if (out == null) return const <String>[];
  return <String>[
    for (final line in out.split('\n'))
      if (line.trim().startsWith('lib/') && line.trim().endsWith('.dart'))
        line.trim(),
  ];
}

/// One `git` read, or null when git cannot answer.
Future<String?> _git(String repoRoot, List<String> args) async {
  try {
    final result = await Process.run('git', args, workingDirectory: repoRoot);
    if (result.exitCode != 0) return null;
    return (result.stdout as String).trim();
  } on ProcessException {
    return null;
  }
}

/// Walks up from [start] to the directory holding `pubspec.yaml`.
String _findRepoRoot(Directory start) {
  var dir = start.absolute;
  while (true) {
    if (File(p.join(dir.path, 'pubspec.yaml')).existsSync()) return dir.path;
    final parent = dir.parent;
    if (parent.path == dir.path) return start.absolute.path;
    dir = parent;
  }
}
