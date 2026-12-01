/// Up-front `mutation_gate` (ZCG-001 / issue #35).
///
/// Two fail-closed capabilities the v8 epic's acceptance criteria name:
///
///   1. **TDD file-pairing** — every hand-written source under a configured
///      `lib/src/**` tree has a paired `test/**_test.dart` mirror.
///   2. **A bounded, deterministic mutation runner** — driven by
///      `mutation-test.xml`, it applies one textual mutation at a time to the
///      configured target files, runs the configured test command, and counts a
///      mutant as *survived* when the suite still passes. `--strict` succeeds
///      only at `survivedCount == 0`.
///
/// The module is pure-Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// Thrown when `mutation-test.xml` is missing a required element.
class MutationConfigError implements Exception {
  final String message;
  MutationConfigError(this.message);
  @override
  String toString() => 'MutationConfigError: $message';
}

/// A parsed `mutation-test.xml`.
class MutationConfig {
  final List<String> targetDirs;
  final String testCommand;
  const MutationConfig({required this.targetDirs, required this.testCommand});
}

/// Parse `<targets><target>…</target></targets>` and `<test-command>…</…>`.
///
/// Fails closed: a config with no target dir or no test command is an error,
/// never a silent no-op that would report a vacuous green.
MutationConfig parseMutationConfig(String xml) {
  final targets = RegExp(
    r'<target>\s*(.+?)\s*</target>',
  ).allMatches(xml).map((m) => m.group(1)!.trim()).toList();
  if (targets.isEmpty) {
    throw MutationConfigError('no <target> directory declared');
  }
  final cmd = RegExp(
    r'<test-command>\s*(.+?)\s*</test-command>',
  ).firstMatch(xml)?.group(1)?.trim();
  if (cmd == null || cmd.isEmpty) {
    throw MutationConfigError('no <test-command> declared');
  }
  return MutationConfig(targetDirs: targets, testCommand: cmd);
}

/// The required test path for a `lib/src` source, or `null` when the source is
/// not under `lib/src/` (only `lib/src/**` is held to pairing).
///
/// `lib/src/a/b.dart` -> `test/a/b_test.dart`.
String? pairedTestPath(String sourcePath) {
  final norm = sourcePath.replaceAll('\\', '/');
  const prefix = 'lib/src/';
  if (!norm.startsWith(prefix)) return null;
  final rest = norm.substring(prefix.length);
  if (!rest.endsWith('.dart')) return null;
  final stem = rest.substring(0, rest.length - '.dart'.length);
  return 'test/${stem}_test.dart';
}

/// The source files under [sourceDirs] (relative to [repoRoot]) that have no
/// paired test, sorted for a deterministic report.
List<String> findUnpairedSources(String repoRoot, List<String> sourceDirs) {
  final unpaired = <String>[];
  for (final dir in sourceDirs) {
    final root = Directory(p.join(repoRoot, dir));
    if (!root.existsSync()) continue;
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final rel = p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');
      final test = pairedTestPath(rel);
      if (test == null) continue;
      if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
    }
  }
  unpaired.sort();
  return unpaired;
}

/// The TDD-pairing verdict for a repo.
class PairingReport {
  final List<String> unpaired;
  const PairingReport(this.unpaired);
  bool get ok => unpaired.isEmpty;
}

/// Run the TDD file-pairing check over [sourceDirs].
PairingReport checkTddPairing(String repoRoot, List<String> sourceDirs) =>
    PairingReport(findUnpairedSources(repoRoot, sourceDirs));

/// One textual mutation: replace the first [from] on 1-based [line] with [to].
class Mutant {
  final String file;
  final int line;
  final String from;
  final String to;
  const Mutant({
    required this.file,
    required this.line,
    required this.from,
    required this.to,
  });

  @override
  String toString() => '$file:$line $from->$to';
}

/// The deterministic operator table: literal boolean flips and equality swaps.
const _operators = <(String, String)>[
  ('true', 'false'),
  ('false', 'true'),
  ('==', '!='),
  ('!=', '=='),
];

/// Enumerate every mutant in [source] for [file], one per operator hit per line.
///
/// Comment lines and operators inside string literals are not mutated: a mutant
/// no test can observe is noise, not a coverage signal. Operators are matched as
/// whole tokens where it matters (`true`/`false` use word boundaries so
/// `trueValue` is not mutated).
List<Mutant> enumerateMutants(String file, String source) {
  final mutants = <Mutant>[];
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (_isCommentLine(line)) continue;
    for (final op in _operators) {
      final from = op.$1;
      final to = op.$2;
      final hit = _firstHit(line, from);
      if (hit != -1) {
        mutants.add(Mutant(file: file, line: i + 1, from: from, to: to));
      }
    }
  }
  return mutants;
}

/// A line whose first non-space characters open a comment.
bool _isCommentLine(String line) {
  final t = line.trimLeft();
  return t.startsWith('//') || t.startsWith('/*') || t.startsWith('*');
}

/// Index of the first [token] in [line] that is a standalone, non-string token,
/// or -1. A token inside a quoted string is not a mutation target.
int _firstHit(String line, String token) {
  final pattern = (token == 'true' || token == 'false')
      ? RegExp(r'\b' + token + r'\b')
      : RegExp(RegExp.escape(token));
  for (final m in pattern.allMatches(line)) {
    if (!_insideString(line, m.start)) return m.start;
  }
  return -1;
}

/// Whether [pos] in [line] sits inside a single- or double-quoted string, by
/// counting unescaped quotes before it.
bool _insideString(String line, int pos) {
  var single = 0;
  var dub = 0;
  for (var i = 0; i < pos; i++) {
    final c = line[i];
    final escaped = i > 0 && line[i - 1] == r'\';
    if (escaped) continue;
    if (c == "'") single++;
    if (c == '"') dub++;
  }
  return single.isOdd || dub.isOdd;
}

/// The outcome of a full mutation run.
class MutationReport {
  final int total;
  final int survived;
  final List<String> survivors;
  final PairingReport pairing;
  const MutationReport({
    required this.total,
    required this.survived,
    required this.survivors,
    required this.pairing,
  });
  bool get strictOk => survived == 0 && pairing.ok;
}

/// Apply one [Mutant] to [source] and return the mutated text.
///
/// Only the first occurrence of [Mutant.from] on the mutant's line is replaced,
/// so a line with several operators is mutated one at a time.
String applyMutant(String source, Mutant mutant) {
  final lines = source.split('\n');
  final idx = mutant.line - 1;
  if (idx < 0 || idx >= lines.length) return source;
  final line = lines[idx];
  final at = _firstHit(line, mutant.from);
  if (at == -1) return source;
  final replaced =
      line.substring(0, at) +
      mutant.to +
      line.substring(at + mutant.from.length);
  final copy = List<String>.of(lines);
  copy[idx] = replaced;
  return copy.join('\n');
}

/// Run the configured mutation gate against [repoRoot].
///
/// Each mutant is applied to a working copy of its file, the configured test
/// command runs, and the file is restored. A mutant survives when the command
/// exits zero. The repo's own files are never left mutated.
MutationReport runMutationGate({
  required String repoRoot,
  required MutationConfig config,
  required List<String> sourceDirs,
}) {
  final pairing = checkTddPairing(repoRoot, sourceDirs);
  var total = 0;
  final survivors = <String>[];
  for (final dir in config.targetDirs) {
    final root = Directory(p.join(repoRoot, dir));
    if (!root.existsSync()) continue;
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final rel = p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');
      final original = entity.readAsStringSync();
      for (final mutant in enumerateMutants(rel, original)) {
        total++;
        entity.writeAsStringSync(applyMutant(original, mutant));
        try {
          final r = Process.runSync('sh', [
            '-c',
            config.testCommand,
          ], workingDirectory: repoRoot);
          if (r.exitCode == 0) survivors.add(mutant.toString());
        } finally {
          entity.writeAsStringSync(original);
        }
      }
    }
  }
  return MutationReport(
    total: total,
    survived: survivors.length,
    survivors: survivors,
    pairing: pairing,
  );
}
