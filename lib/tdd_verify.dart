/// Deterministic TDD evidence auditor — the surviving `zfa tdd verify`.
///
/// Reads a feature's `tdd/{test-list,cycle-log}.md`, `.specify/memory/tdd-profile.md`
/// and git history, then emits `tdd/verification.md` with a fail-closed verdict.
/// It never rewrites tests, never edits source, never plans, never runs the suite.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:glob/glob.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'src/cli/process_manager.dart';
import 'src/core/errors/zfa_misuse_error.dart';

part 'tdd_verify_models.dart';
part 'tdd_verify_audit.dart';
part 'tdd_verify_branch.dart';
part 'tdd_verify_test_graph.dart';
part 'tdd_verify_waiver.dart';

/// Composable command-line modifiers.
typedef Modifiers = ({bool quick, bool deep, bool branch, bool noTasks});

/// Test seam: the non-branch touched map, exposing each path's first-touch
/// status. The evidence path consumes only the key set, so this is the only
/// way to observe the oldest-first order [ _touchedFiles ] records — a test
/// drops `--reverse` and this assertion flips, which is what pins the fix.
@visibleForTesting
Map<String, String> touchedFilesForTest(
  String root,
  bool branch,
  ZfaProcessManager processes,
) => _touchedFiles(root, branch, processes);

Modifiers parseModifiers(List<String> args) => (
  quick: args.contains('quick'),
  deep: args.contains('deep'),
  branch: args.contains('branch'),
  noTasks: args.contains('--no-tasks'),
);

/// Verdict for one feature audit. Fails closed: missing evidence is a gap.
String findRepoRoot(Directory start) {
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

/// Classify one behavior's test-first evidence from cycle log + git ordering.
Evidence _classify(
  Behavior b,
  List<Cycle> cycles,
  List<String> commits,
  Map<String, String> touched,
  String repoRoot,
) {
  if (b.state == 'BASELINE' || b.kind == 'characterization') {
    return Evidence.notApplicable;
  }
  if (b.test.isEmpty) return Evidence.noTest;
  final c = cycles.where((e) => e.id == b.id).toList();
  if (c.isEmpty || !c.first.hasRed) return Evidence.testAfter;
  if (commits.length <= 1) return Evidence.likely; // squashed history
  final testFirst = touched.containsKey(b.test);
  if (testFirst) {
    // Credit PROVEN only when the traced test actually asserts (AST, not regex).
    final src = _read(p.join(repoRoot, b.test));
    if (src != null && dartTestAsserts(src)) return Evidence.proven;
  }
  return Evidence.likely;
}

// --- mutation ----------------------------------------------------------------

String? _profileMutation(String profile) {
  final m = RegExp(
    r"^\s*mutation:\s*'?([^'\n]+)'?\s*$",
    multiLine: true,
  ).firstMatch(profile);
  return m?.group(1)?.trim();
}

/// The aggregate tally a sweep prints, e.g.
/// `mutants: 3 (2 killed, 0 excluded by proof, 1 survived)`. It summarizes
/// mutant rows, so it is never a mutant itself. The counts may appear in
/// either order (`1 survived, 1 killed`), so each is matched by lookahead
/// instead of by position.
final _mutationSummary = RegExp(
  r'mutants?:\s*\d+\s*\((?=[^)]*\bkilled\b)(?=[^)]*\bsurvived\b)[^)]*\)',
  caseSensitive: false,
);

/// Returns (rows, measured). A tool that yields no parseable score is unmeasured.
(List<Mutant>, bool) _runMutation(
  String root,
  String cmd,
  List<String> files,
  ZfaProcessManager processes,
) {
  if (files.isEmpty) return (const [], false);
  final substituted = cmd.replaceAll('{files}', files.join(' '));
  final parts = _tokenize(substituted);
  if (parts.isEmpty) return (const [], false);
  try {
    final r = processes.runSync(
      parts.first,
      parts.skip(1).toList(),
      workingDirectory: root,
    );
    final out = '${r.stdout}\n${r.stderr}';
    final killed = RegExp(r'(\d+)\s+killed').firstMatch(out);
    final survived = RegExp(r'(\d+)\s+survived').firstMatch(out);
    if (killed == null && survived == null) return (const [], false);
    final survivedCount = int.tryParse(survived?.group(1) ?? '');
    // A sweep that measured zero mutants has no survivor: the aggregate
    // summary line itself carries the word "survived".
    if (survivedCount == 0) return (const [], true);
    final rows = <Mutant>[];
    for (final m in RegExp(
      r'^.*(?:survived|SURVIVED).*$',
      multiLine: true,
    ).allMatches(out)) {
      final line = m.group(0)!.trim();
      // The tally is a summary of mutant rows, never a mutant itself.
      if (line.isEmpty || _mutationSummary.hasMatch(line)) continue;
      rows.add((
        mutant: line,
        behavior: 'unmapped',
        survived: true,
        judgment: 'needs triage',
      ));
    }
    // A tally-only output names survivors without any per-mutant line; keep
    // one row derived from the tally so the survivor is never dropped.
    if (rows.isEmpty && (survivedCount ?? 0) > 0) {
      rows.add((
        mutant: 'mutation summary reports $survivedCount survived mutant(s)',
        behavior: 'unmapped',
        survived: true,
        judgment: 'needs triage',
      ));
    }
    return (rows, true);
  } on ProcessException {
    return (const [], false);
  }
}

/// Split a command line into argv, honoring single and double quotes so a
/// quoted `{files}` expansion stays one argument (e.g. `--mutate "a.dart
/// b.dart"` -> `['--mutate', 'a.dart b.dart']`). Quotes are stripped; an
/// unterminated quote keeps the remainder as the final token.
List<String> _tokenize(String command) {
  final args = <String>[];
  final current = <String>[];
  var quote = '';
  var started = false;
  for (final ch in command.split('')) {
    if (quote.isNotEmpty) {
      if (ch == quote) {
        quote = '';
      } else {
        current.add(ch);
      }
    } else if (ch == '"' || ch == "'") {
      quote = ch;
      started = true;
    } else if (ch == ' ' || ch == '\t' || ch == '\n') {
      if (started) {
        args.add(current.join());
        current.clear();
        started = false;
      }
    } else {
      current.add(ch);
      started = true;
    }
  }
  if (started) args.add(current.join());
  return args;
}

bool _isSource(String path) =>
    !path.contains('/test/') &&
    !path.endsWith('_test.dart') &&
    path.endsWith('.dart');

// --- branch audit ------------------------------------------------------------

/// Test-first classification for one changed `lib/` source on a branch.
///
/// Credits assertion evidence only: `expect` / `expectLater` / `fail` (and the
/// mockito `verify` / `verifyNever`) calls, plus `assert` statements. A bare
/// `test` / `testWidgets` wrapper is a scaffold, never an assertion, so an
/// empty `test('does nothing', () {})` block cannot classify as proven.
bool dartTestAsserts(String source) {
  const assertionCalls = {
    'expect',
    'expectLater',
    'fail',
    'verify',
    'verifyNever',
  };
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  var found = false;
  void walk(AstNode node) {
    if (node is MethodInvocation &&
        assertionCalls.contains(node.methodName.name)) {
      found = true;
    }
    if (node is AssertStatement) found = true;
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(unit);
  return found;
}
