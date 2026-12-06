/// Up-front `mutation_gate` (ZCG-001 / issue #35).
///
/// Two fail-closed capabilities the v8 epic's acceptance criteria name:
///
///   1. **TDD file-pairing** — every hand-written source under a configured
///      `lib/src/**` tree has a paired `test/**_test.dart` mirror.
///   2. **A bounded, deterministic mutation runner** — driven by
///      `mutation-scope.xml`, it applies one textual mutation at a time to the
///      configured target files, runs the configured test command, and counts a
///      mutant as *survived* when the suite still passes. `--strict` succeeds
///      only at `survivedCount == 0`.
///
/// The module is pure-Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// Thrown when `mutation-scope.xml` is missing a required element.
class MutationConfigError implements Exception {
  final String message;
  MutationConfigError(this.message);
  @override
  String toString() => 'MutationConfigError: $message';
}

/// A parsed `mutation-scope.xml`.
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
  final targets = RegExp(r'<target>\s*(.+?)\s*</target>')
      .allMatches(xml)
      .map((m) => m.group(1)!.trim())
      .toList();
  if (targets.isEmpty) {
    throw MutationConfigError('no <target> directory declared');
  }
  final cmd = RegExp(r'<test-command>\s*(.+?)\s*</test-command>')
      .firstMatch(xml)
      ?.group(1)
      ?.trim();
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

/// Enumerate every mutant in [source] for [file], one per operator per line —
/// the **first** hit of each operator, so a second `==` (or a second `true`) on
/// the same line is not separately mutated.
///
/// Operators in comments (full-line or trailing) and inside string literals are
/// not mutated: a mutant no test can observe is noise, not a coverage signal.
/// Operators are matched as whole tokens where it matters (`true`/`false` use
/// word boundaries so `trueValue` is not mutated).
List<Mutant> enumerateMutants(String file, String source) {
  final mutants = <Mutant>[];
  final code = _maskComments(source);
  for (var i = 0; i < code.length; i++) {
    final line = code[i];
    for (final op in _operators) {
      if (_firstHit(line, op.$1) != -1) {
        mutants.add(Mutant(file: file, line: i + 1, from: op.$1, to: op.$2));
      }
    }
  }
  return mutants;
}

/// [source] with comment text and string-literal contents replaced by spaces,
/// preserving every offset and line break, then split into lines.
///
/// A token found in the result is code a test can observe; tokens in a `//`
/// comment, a `/* … */` block comment, or a string literal are blanked out —
/// whether the comment is the whole line or trails code.
///
/// Models line and block comments, escapes, raw (`r'…'`) and triple-quoted
/// strings. Malformed input falls back to the conservative reading (an
/// unterminated construct runs to end of file): the gate is fail-closed, never
/// silently permissive.
List<String> _maskComments(String source) {
  // A `List<String>` of single characters, never a `StringBuffer`: the
  // no_string_buffer conformance gate scans all of `lib/` (ZCG-002).
  final out = <String>[];
  var i = 0;
  var inBlock = false;
  String? delim;
  var raw = false;
  while (i < source.length) {
    final c = source[i];
    if (inBlock) {
      if (c == '*' && i + 1 < source.length && source[i + 1] == '/') {
        out
          ..add(' ')
          ..add(' ');
        i += 2;
        inBlock = false;
      } else {
        out.add(c == '\n' ? '\n' : ' ');
        i++;
      }
      continue;
    }
    if (delim != null) {
      if (!raw && c == r'\') {
        out.add(' ');
        i++;
        if (i < source.length) {
          out.add(source[i] == '\n' ? '\n' : ' ');
          i++;
        }
        continue;
      }
      if (source.startsWith(delim, i)) {
        for (var k = 0; k < delim.length; k++) {
          out.add(' ');
        }
        i += delim.length;
        delim = null;
        raw = false;
        continue;
      }
      out.add(c == '\n' ? '\n' : ' ');
      i++;
      continue;
    }
    final isQuote = c == "'" || c == '"';
    final rawPrefix =
        c == 'r' &&
        i + 1 < source.length &&
        (source[i + 1] == "'" || source[i + 1] == '"') &&
        (i == 0 || !_isIdentChar(source[i - 1]));
    if (rawPrefix) {
      out.add(' ');
      i++;
      raw = true;
      continue;
    }
    if (isQuote) {
      final d = source.startsWith(c * 3, i) ? c * 3 : c;
      for (var k = 0; k < d.length; k++) {
        out.add(' ');
      }
      delim = d;
      i += d.length;
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '/') {
      // `indexOf` rather than a scanned guard: a loop that only advances on a
      // mutated comparison could stall, and this gate mutates its own source.
      final eol = source.indexOf('\n', i);
      final stop = eol < 0 ? source.length : eol;
      while (i < stop) {
        out.add(' ');
        i++;
      }
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '*') {
      out
        ..add(' ')
        ..add(' ');
      i += 2;
      inBlock = true;
      continue;
    }
    out.add(c);
    i++;
  }
  return out.join().split('\n');
}

bool _isIdentChar(String c) {
  final code = c.codeUnitAt(0);
  return code == 0x24 || // $
      code == 0x5F || // _
      (code >= 0x30 && code <= 0x39) ||
      (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A);
}

/// Index of the first [token] in the comment/string-masked [line], or -1.
int _firstHit(String line, String token) {
  final pattern = (token == 'true' || token == 'false')
      ? RegExp(r'\b' + token + r'\b')
      : RegExp(RegExp.escape(token));
  final m = pattern.firstMatch(line);
  return m?.start ?? -1;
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
/// so a line with several operators is mutated one at a time. Occurrences in
/// comments and string literals are never mutation targets, matching
/// [enumerateMutants].
String applyMutant(String source, Mutant mutant) {
  final lines = source.split('\n');
  final idx = mutant.line - 1;
  if (idx < 0 || idx >= lines.length) return source;
  final masked = _maskComments(source);
  if (idx >= masked.length) return source;
  final at = _firstHit(masked[idx], mutant.from);
  if (at == -1) return source;
  final line = lines[idx];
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
