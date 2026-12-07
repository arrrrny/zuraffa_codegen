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
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'mutation_gate.zorphy.dart';

import '../cli/process_manager.dart';

/// Thrown when `mutation-scope.xml` is missing a required element.
class MutationConfigError implements Exception {
  final String message;
  MutationConfigError(this.message);
  @override
  String toString() => 'MutationConfigError: $message';
}

/// A parsed `mutation-scope.xml`.
///
/// A scope is a declared file list (`<file>`), the shape `mutation_test` itself
/// reads and the shape every repo in the fleet commits. `<target>` directories
/// are still accepted for a hand-written scratch scope, but no committed
/// manifest uses them: a directory is a scope rule that hides its own contents,
/// so a new file (or a generated `*.zorphy.dart` part) enters the sweep without
/// appearing in any diff. A declared list makes that membership a reviewable
/// line, and it is why the shared gate can read the manifest at all.
///
/// Hand-written, not a Zorphy archetype: a parsed config record whose
/// `targetFiles = const []` default every caller relies on (the archetype drops
/// field defaults), and it declares no equality to replace.
class MutationConfig {
  final List<String> targetDirs;
  final List<String> targetFiles;
  final String testCommand;
  const MutationConfig({
    required this.targetDirs,
    this.targetFiles = const [],
    required this.testCommand,
  });
}

/// Parse `<targets><target>…</target>`/`<file>…</file>` and
/// `<test-command>…</…>`.
///
/// Fails closed: a config with no target dir, no file, or no test command is an
/// error, never a silent no-op that would report a vacuous green.
MutationConfig parseMutationConfig(String xml) {
  final targets = RegExp(r'<target>\s*(.+?)\s*</target>')
      .allMatches(xml)
      .map((m) => _xmlUnescape(m.group(1)!.trim()))
      .toList();
  final files = RegExp(r'<file>\s*(.+?)\s*</file>')
      .allMatches(xml)
      .map((m) => _xmlUnescape(m.group(1)!.trim()))
      .toList();
  if (targets.isEmpty && files.isEmpty) {
    throw MutationConfigError('no <target> directory or <file> declared');
  }
  // `<command group="test">` is `mutation_test`'s spelling and what this repo's
  // committed manifests use; `<test-command>` stays readable for a scratch
  // scope written against the old recipe form.
  final rawCmd =
      RegExp(r'<command[^>]*group="test"[^>]*>\s*(.+?)\s*</command>')
          .firstMatch(xml)
          ?.group(1)
          ?.trim() ??
      RegExp(r'<test-command>\s*(.+?)\s*</test-command>')
          .firstMatch(xml)
          ?.group(1)
          ?.trim();
  final cmd = rawCmd == null ? null : _xmlUnescape(rawCmd);
  if (cmd == null || cmd.isEmpty) {
    throw MutationConfigError('no <test-command> declared');
  }
  return MutationConfig(
    targetDirs: targets,
    targetFiles: files,
    testCommand: cmd,
  );
}

/// The three suffixes the builders emit in place (`build_to: source`).
final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// Whether [path] is a generated part rather than hand-written source.
///
/// A generated part is neither mutated nor paired: `*.zorphy.dart` is emitted
/// by the zorphy builder and pinned by its own generated
/// `test/contracts/**` suite, and `*.g.dart` / `*.zfa.dart` are emitted output —
/// mutating them would grade the generator through a file nobody edits, and
/// pairing them would demand a hand-written test for a generated file.
bool isGeneratedPart(String path) => _generatedPart.hasMatch(path);

/// The required test path for a `lib/src` source, or `null` when the source is
/// not under `lib/src/` (only `lib/src/**` is held to pairing) or is a
/// generated part ([isGeneratedPart]).
///
/// `lib/src/a/b.dart` -> `test/a/b_test.dart`.
String? pairedTestPath(String sourcePath) {
  final norm = sourcePath.replaceAll('\\', '/');
  const prefix = 'lib/src/';
  if (!norm.startsWith(prefix)) return null;
  final rest = norm.substring(prefix.length);
  if (!rest.endsWith('.dart')) return null;
  if (isGeneratedPart(norm)) return null;
  final stem = rest.substring(0, rest.length - '.dart'.length);
  return 'test/${stem}_test.dart';
}

/// The sources under [sourceDirs] (relative to [repoRoot]) that have no paired
/// test, sorted for a deterministic report.
///
/// An entry may be a directory (walked recursively) or a single file — the
/// latter is how a shard manifest declares its own slice, so a sharded run
/// pairs exactly the files it mutates.
List<String> findUnpairedSources(String repoRoot, List<String> sourceDirs) {
  final unpaired = <String>[];
  for (final entry in sourceDirs) {
    final type = FileSystemEntity.typeSync(p.join(repoRoot, entry));
    if (type == FileSystemEntityType.directory) {
      final root = Directory(p.join(repoRoot, entry));
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final rel = p
            .relative(entity.path, from: repoRoot)
            .replaceAll('\\', '/');
        final test = pairedTestPath(rel);
        if (test == null) continue;
        if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
      }
      continue;
    }
    if (type != FileSystemEntityType.file) continue;
    final rel = entry.replaceAll('\\', '/');
    final test = pairedTestPath(rel);
    if (test == null) continue;
    if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
  }
  unpaired.sort();
  return unpaired;
}

/// The scope's source files, expanded from its directories and files, sorted.
///
/// Directory targets are walked recursively; explicit `<file>` targets are
/// taken as declared and must exist — a declared file that is gone is scope
/// drift, not an empty shard, so it fails closed with [MutationConfigError].
///
/// The result is deduplicated and sorted by path in code-unit order, which is
/// the partition order `--shard <i>/<n>` relies on: entry `k` belongs to shard
/// `k % n`.
List<String> resolveScopeFiles({
  required String repoRoot,
  required MutationConfig config,
}) {
  final files = <String>{};
  for (final dir in config.targetDirs) {
    final root = Directory(p.join(repoRoot, dir));
    if (!root.existsSync()) continue;
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final rel = p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');
      // A generated part is covered by its `test/contracts/**` suite; grading
      // its mutants here would grade the zorphy emitter, not this package.
      if (isGeneratedPart(rel)) continue;
      files.add(rel);
    }
  }
  for (final file in config.targetFiles) {
    final rel = p
        .relative(p.join(repoRoot, file), from: repoRoot)
        .replaceAll('\\', '/');
    if (!File(p.join(repoRoot, rel)).existsSync()) {
      throw MutationConfigError('declared file not found: $file');
    }
    files.add(rel);
  }
  final sorted = files.toList()..sort();
  return sorted;
}

/// A `--shard <index>/<count>` selector.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ShardSpec` owns
/// equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ShardSpec {
  /// Shard [index] of [count].
  const $ShardSpec({required this.index, required this.count});

  /// The 0-based shard this run owns.
  final int index;

  /// How many shards the scope was split into.
  final int count;
}

/// The `--shard` selector rendered back as `<index>/<count>`.
///
/// `toString()` belongs to the generated archetype (its field rendering), so
/// the CLI's selector form is a named getter over the generated type.
extension ShardSpecSelector on ShardSpec {
  /// The selector exactly as `--shard` accepts it, e.g. `3/12`.
  String get label => '$index/$count';
}

/// Thrown when a shard selector is malformed or out of range.
class ShardSpecError implements Exception {
  final String message;
  ShardSpecError(this.message);
  @override
  String toString() => 'ShardSpecError: $message';
}

/// Parse `"<index>/<count>"`.
///
/// Fails closed on anything else: a selector the gate cannot read is a broken
/// gate, never an implicit "no sharding". `count` must be at least 1 and
/// `index` must land in `[0, count)`.
ShardSpec parseShardSpec(String spec) {
  final m = RegExp(r'^(\d+)/(\d+)$').firstMatch(spec.trim());
  if (m == null) {
    throw ShardSpecError("malformed shard '$spec' (expected <index>/<count>)");
  }
  final index = int.parse(m.group(1)!);
  final count = int.parse(m.group(2)!);
  if (count < 1) {
    throw ShardSpecError('shard count must be >= 1 (got $count)');
  }
  if (index >= count) {
    throw ShardSpecError('shard index $index out of range for $count shards');
  }
  return ShardSpec.fromTrusted(index: index, count: count);
}

/// Shard [files]: sorted entry `k` belongs to shard `k % shard.count`.
///
/// The same rule zorphy's `mutation_gate.sh --shard i/n` uses, so the fleet's
/// partitions are shaped alike. Sorting here rather than trusting the caller
/// keeps the partition stable whatever order discovery produced, and makes the
/// union of every shard exactly the scope — disjoint by construction.
List<String> shardScopeFiles(List<String> files, {required ShardSpec shard}) {
  final sorted = List<String>.of(files)..sort();
  return [
    for (var k = 0; k < sorted.length; k++)
      if (k % shard.count == shard.index) sorted[k],
  ];
}

/// The shard's own scope manifest, as deterministic XML.
///
/// Same scope and selector always produce byte-identical text: the files are
/// sorted and no timestamp, absolute path or hash-order value enters it
/// (AGENTS.md rule 3). The `<file>` entries are why [MutationConfig] accepts
/// them — naming the shard's files is what keeps a shard from re-walking the
/// whole tree.
///
/// Written with a `List<String>`, never a `StringBuffer`: the
/// no_string_buffer conformance gate scans all of `lib/`.
String renderShardConfig({
  required MutationConfig config,
  required ShardSpec shard,
  required List<String> files,
}) {
  final sorted = List<String>.of(files)..sort();
  final lines = <String>[
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<!--',
    '  mutation-scope shard ${shard.index}/${shard.count} — generated by',
    '  `dart run tool/mutation_gate.dart --emit-shard-config '
        '${shard.index}/${shard.count} <out.xml>`.',
    '',
    '  Do not edit. The partition is sorted(scope files)[k] -> shard k % '
        '${shard.count},',
    '  so regenerating is the only correct way to change this file. Entries are',
    '  sorted, so the same scope and selector always emit the same bytes.',
    '-->',
    '<mutation-test>',
    '  <targets>',
    for (final file in sorted) '    <file>${_xmlEscape(file)}</file>',
    '  </targets>',
    '  <test-command>${_xmlEscape(config.testCommand)}</test-command>',
    '</mutation-test>',
  ];
  return '${lines.join('\n')}\n';
}

/// Read the three escapes [renderShardConfig] writes back to their characters.
///
/// A scope whose `<test-command>` chains two commands must be written
/// `&amp;&amp;` to stay well-formed XML, so the parser has to give the shell
/// back `&&` — otherwise the gate would run a literal `&amp;&amp;`.
String _xmlUnescape(String text) => text
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// Escape the three characters that cannot appear literally in element text.
String _xmlEscape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

/// The TDD-pairing verdict for a repo.
///
/// Hand-written, not a Zorphy archetype: a positional-constructor verdict whose
/// [ok] is derived, with no hand-written equality to replace.
class PairingReport {
  final List<String> unpaired;
  const PairingReport(this.unpaired);
  bool get ok => unpaired.isEmpty;
}

/// Run the TDD file-pairing check over [sourceDirs].
PairingReport checkTddPairing(String repoRoot, List<String> sourceDirs) =>
    PairingReport(findUnpairedSources(repoRoot, sourceDirs));

/// One textual mutation: replace the first [from] on 1-based [line] with [to].
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `Mutant` owns
/// equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $Mutant {
  /// A mutation of [from] to [to] on [line] of [file].
  const $Mutant({
    required this.file,
    required this.line,
    required this.from,
    required this.to,
  });

  /// The repo-relative file the mutant lives in.
  final String file;

  /// The 1-based line the operator sits on.
  final int line;

  /// The operator text that is replaced.
  final String from;

  /// The text that replaces it.
  final String to;
}

/// The `file:line from->to` rendering of a [Mutant], as the survivor list
/// prints it.
///
/// `toString()` belongs to the generated archetype (its field rendering), so
/// the operator-facing form is a named getter over the generated type.
extension MutantRendering on Mutant {
  /// e.g. `lib/src/app.dart:12 ==->!=`.
  String get label => '$file:$line $from->$to';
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
        mutants.add(
          Mutant.fromTrusted(file: file, line: i + 1, from: op.$1, to: op.$2),
        );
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
/// The scope is [resolveScopeFiles] — directory and file targets alike, walked
/// in sorted order, so a shard manifest mutates exactly the files it names and
/// two runs over one scope enumerate the same mutants in the same order.
///
/// Each mutant is applied to a working copy of its file, the configured test
/// command runs, and the file is restored. A mutant survives when the command
/// exits zero. The repo's own files are never left mutated.
MutationReport runMutationGate({
  required String repoRoot,
  required MutationConfig config,
  required List<String> sourceDirs,
  ZfaProcessManager? processManager,
}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  final pairing = checkTddPairing(repoRoot, sourceDirs);
  var total = 0;
  final survivors = <String>[];
  for (final rel in resolveScopeFiles(repoRoot: repoRoot, config: config)) {
    final entity = File(p.join(repoRoot, rel));
    final original = entity.readAsStringSync();
    for (final mutant in enumerateMutants(rel, original)) {
      total++;
      entity.writeAsStringSync(applyMutant(original, mutant));
      try {
        final r = processes.runSync('sh', [
          '-c',
          config.testCommand,
        ], workingDirectory: repoRoot);
        if (r.exitCode == 0) survivors.add(mutant.label);
      } finally {
        entity.writeAsStringSync(original);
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
