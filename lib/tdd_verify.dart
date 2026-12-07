/// Deterministic TDD evidence auditor — the surviving `zfa tdd verify`.
///
/// Reads a feature's `tdd/{test-list,cycle-log}.md`, `.specify/memory/tdd-profile.md`
/// and git history, then emits `tdd/verification.md` with a fail-closed verdict.
/// It never rewrites tests, never edits source, never plans, never runs the suite.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import 'src/cli/process_manager.dart';

/// Composable command-line modifiers.
typedef Modifiers = ({bool quick, bool deep, bool branch, bool noTasks});

Modifiers parseModifiers(List<String> args) => (
  quick: args.contains('quick'),
  deep: args.contains('deep'),
  branch: args.contains('branch'),
  noTasks: args.contains('--no-tasks'),
);

/// Verdict for one feature audit. Fails closed: missing evidence is a gap.
enum Verdict {
  pass('PASS'),
  passWithGaps('PASS_WITH_GAPS'),
  fail('FAIL'),
  blocked('BLOCKED');

  final String label;
  const Verdict(this.label);
}

/// Test-first classification for one behavior.
enum Evidence {
  proven('PROVEN'),
  likely('LIKELY'),
  testAfter('TEST_AFTER'),
  noTest('NO_TEST'),
  notApplicable('NOT_APPLICABLE');

  final String label;
  const Evidence(this.label);
}

/// A behavior row from `test-list.md`.
typedef Behavior = ({
  String id,
  String text,
  String traces,
  String kind,
  String state,
  String test,
  String? component,
});

/// A `## Cycle N:` entry from `cycle-log.md`.
typedef Cycle = ({String id, bool hasRed, String redFailure});

/// A single audit finding.
typedef Finding = ({String severity, String text, String evidence});

/// A mutation result row.
typedef Mutant = ({
  String mutant,
  String behavior,
  bool survived,
  String judgment,
});

/// The full audit result; the report is the product.
class Verification {
  final Verdict verdict;
  final String reason;
  final String feature;
  final String verifiedAt;
  final List<Behavior> behaviors;
  final Map<String, Evidence> evidence;
  final List<Finding> findings;
  final List<Mutant> mutants;
  final String mutationScope;
  final bool mutationMeasured;
  final int criteriaTotal;
  final int criteriaCovered;
  final String suite;
  final List<String> notAudited;
  Verification(
    this.verdict,
    this.reason,
    this.feature,
    this.verifiedAt,
    this.behaviors,
    this.evidence,
    this.findings,
    this.mutants,
    this.mutationScope,
    this.mutationMeasured,
    this.criteriaTotal,
    this.criteriaCovered,
    this.suite,
    this.notAudited,
  );
  int count(Evidence e) => evidence.values.where((x) => x == e).length;
  Map<String, int> get counts => {
    for (final e in Evidence.values) e.label: count(e),
  };
  int get highSmells => findings.where((f) => f.severity == 'HIGH').length;
}

/// Run one audit. [writeReport] emits `tdd/verification.md`; [writeTasks]
/// appends remediation stubs to `tasks.md` unless `--no-tasks`.
Verification runAudit({
  required String repoRoot,
  required String featureDir,
  Modifiers modifiers = (
    quick: false,
    deep: false,
    branch: false,
    noTasks: false,
  ),
  String? verifiedAtOverride,
  bool writeReport = true,
  bool writeTasks = true,
  ZfaProcessManager? processManager,
}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  final profile = _read(p.join(repoRoot, '.specify/memory/tdd-profile.md'));
  final listPath = p.join(featureDir, 'tdd/test-list.md');
  final cyclePath = p.join(featureDir, 'tdd/cycle-log.md');
  final tasksPath = p.join(featureDir, 'tasks.md');
  final feature = p.basename(featureDir);
  final verifiedAt = verifiedAtOverride ?? _shortSha(repoRoot, processes);

  if (profile == null || !_exists(listPath)) {
    final missing = profile == null ? 'no tdd-profile.md' : 'no test-list.md';
    return Verification(
      Verdict.blocked,
      'audit could not run: $missing',
      feature,
      verifiedAt,
      const [],
      const {},
      const [],
      const [],
      'n/a',
      false,
      0,
      0,
      'unknown',
      [missing],
    );
  }

  final behaviors = _parseTestList(_read(listPath)!);
  final cycles = _parseCycleLog(_read(cyclePath) ?? '');
  final touched = _touchedFiles(repoRoot, modifiers.branch, processes);
  final commits = _commits(repoRoot, modifiers.branch, processes);
  final findings = <Finding>[];
  final evidence = <String, Evidence>{};

  // Check 1 + 3: test-first evidence and cycle-log shape.
  for (final b in behaviors) {
    evidence[b.id] = _classify(b, cycles, commits, touched, repoRoot);
    final c = cycles.where((e) => e.id == b.id).toList();
    if (b.state == 'DONE' && (c.isEmpty || !c.first.hasRed)) {
      findings.add((
        severity: 'HIGH',
        text: '${b.id} is DONE with no red-phase entry',
        evidence: cyclePath,
      ));
    }
    if (b.test.isNotEmpty && !_exists(p.join(repoRoot, b.test))) {
      findings.add((
        severity: 'HIGH',
        text: '${b.id} traces to a missing test',
        evidence: b.test,
      ));
    }
  }

  // Check 2: traceability — every id resolves to a cycle entry and a task.
  final taskText = _read(tasksPath) ?? '';
  for (final b in behaviors) {
    if (b.state == 'DROPPED') continue;
    if (!cycles.any((e) => e.id == b.id)) {
      findings.add((
        severity: 'MED',
        text: '${b.id} has no cycle-log entry',
        evidence: cyclePath,
      ));
    }
    if (taskText.isNotEmpty && !taskText.contains(b.id)) {
      findings.add((
        severity: 'LOW',
        text: '${b.id} has no tasks.md task',
        evidence: tasksPath,
      ));
    }
  }

  // Check 4: scoped mutation (skipped under quick).
  final mutants = <Mutant>[];
  var mutationMeasured = false;
  var mutationScope = 'skipped (quick)';
  final mutationCmd = _profileMutation(profile);
  if (!modifiers.quick && mutationCmd != null && touched.isNotEmpty) {
    final files = modifiers.deep
        ? touched.keys.toList()
        : touched.keys.where(_isSource).toList();
    mutationScope =
        "${files.length} ${modifiers.deep ? "touched" : "source"} file(s)";
    final res = _runMutation(repoRoot, mutationCmd, files, processes);
    mutants.addAll(res.$1);
    mutationMeasured = res.$2;
    for (final m in res.$1.where((m) => m.survived)) {
      findings.add((
        severity: 'MED',
        text: 'surviving mutant: ${m.mutant}',
        evidence: m.behavior,
      ));
    }
  }

  final criteriaTotal = _criteriaTotal(featureDir);
  final criteriaCovered = _criteriaCovered(behaviors, featureDir);
  final suite = 'not run (auditor does not run the suite)';
  final notAudited = [
    "Mutation was scoped to the feature's files, not the whole repository.",
    'Performance and load behavior: not assessed.',
    'The suite was not executed; the audit reads evidence, it does not grade a pass.',
  ];

  final verdict = _verdict(
    evidence,
    findings,
    criteriaTotal,
    criteriaCovered,
    mutationMeasured,
    behaviors,
  );
  final result = Verification(
    verdict,
    _reason(verdict, findings),
    feature,
    verifiedAt,
    behaviors,
    evidence,
    findings,
    mutants,
    mutationScope,
    mutationMeasured,
    criteriaTotal,
    criteriaCovered,
    suite,
    notAudited,
  );

  if (writeReport) {
    _write(p.join(featureDir, 'tdd/verification.md'), _render(result));
  }
  if (writeTasks && !modifiers.noTasks && findings.isNotEmpty) {
    _appendTasks(tasksPath, findings);
  }
  return result;
}

// --- parsing -----------------------------------------------------------------

List<Behavior> _parseTestList(String md) {
  final out = <Behavior>[];
  String? component;
  for (final line in md.split('\n')) {
    final h = RegExp(r'^###\s+`?([^`]+)`?\s*$').firstMatch(line);
    if (h != null) {
      component = h.group(1);
      continue;
    }
    if (!line.trimLeft().startsWith('|')) continue;
    final cells = _cells(line);
    if (cells.length < 6 || cells[0] == 'id' || cells[0].startsWith('---')) {
      continue;
    }
    out.add((
      id: cells[0],
      text: cells[1],
      traces: cells[2],
      kind: cells[3],
      state: cells[4],
      test: cells[5],
      component: component,
    ));
  }
  return out;
}

List<Cycle> _parseCycleLog(String md) {
  final out = <Cycle>[];
  String? id;
  var hasRed = false;
  var red = '';
  void flush() {
    if (id != null) out.add((id: id, hasRed: hasRed, redFailure: red));
  }

  for (final line in md.split('\n')) {
    final h = RegExp(r'^##\s+Cycle\s+\d+:\s+([A-Z]\d+)\b').firstMatch(line);
    if (h != null) {
      flush();
      id = h.group(1);
      hasRed = false;
      red = '';
      continue;
    }
    if (id == null) continue;
    final r = RegExp(r'^-\s+red:\s*(.*)$').firstMatch(line);
    if (r != null) {
      hasRed = true;
      red = r.group(1)!.trim();
    } else if (hasRed && red.isNotEmpty && line.trimLeft().startsWith('->')) {
      red += ' ${line.trim()}';
    }
  }
  flush();
  return out;
}

int _criteriaTotal(String featureDir) {
  final spec = _read(p.join(featureDir, 'spec.md'));
  if (spec == null) return 0;
  return RegExp(r'^\s*[-*]\s+\[.\]', multiLine: true).allMatches(spec).length;
}

/// The set of acceptance-criterion ids declared in `spec.md` (the token that
/// follows `- [ ] ` up to a `:`), e.g. `{AC-1, AC-2}`.
Set<String> _criteriaIds(String featureDir) {
  final spec = _read(p.join(featureDir, 'spec.md'));
  if (spec == null) return const {};
  final ids = <String>{};
  for (final m in RegExp(
    r'^\s*[-*]\s+\[.\]\s+([^:\s]+)\s*:',
    multiLine: true,
  ).allMatches(spec)) {
    ids.add(m.group(1)!);
  }
  return ids;
}

/// Count distinct trace labels that name a real acceptance criterion in
/// `spec.md`, so a typo or `N/A` label cannot inflate coverage past
/// `criteria_total` and defeat the fail-closed `cc < ct` check.
int _criteriaCovered(List<Behavior> behaviors, String featureDir) {
  final ids = _criteriaIds(featureDir);
  final covered = behaviors
      .where((b) => b.traces.isNotEmpty)
      .map((b) => b.traces)
      .where(ids.contains)
      .toSet();
  return covered.length;
}

// --- git ---------------------------------------------------------------------

List<String> _commits(
  String root,
  bool branch,
  ZfaProcessManager processes,
) {
  final range = branch ? _branchRange(root, processes) : 'HEAD';
  final r = _git(root, ['log', '--format=%h', range], processes);
  return r.split('\n').where((s) => s.isNotEmpty).toList();
}

Map<String, String> _touchedFiles(
  String root,
  bool branch,
  ZfaProcessManager processes,
) {
  final range = branch ? _branchRange(root, processes) : 'HEAD';
  final r = _git(root, ['log', '--name-status', '--format=', range], processes);
  final firstTouch = <String, String>{};
  for (final line in r.split('\n')) {
    final m = RegExp(r'^([AMDR])\t(.+)$').firstMatch(line.trimRight());
    if (m != null) firstTouch.putIfAbsent(m.group(2)!, () => m.group(1)!);
  }
  return firstTouch;
}

String _branchRange(String root, ZfaProcessManager processes) {
  final base = _git(
    root,
    ['rev-parse', '--verify', 'origin/master'],
    processes,
  ).trim();
  final b = base.isNotEmpty ? 'origin/master' : 'master';
  return '$b..HEAD';
}

String _shortSha(String root, ZfaProcessManager processes) {
  final s = _git(root, ['rev-parse', '--short', 'HEAD'], processes).trim();
  return s.isEmpty ? 'unknown' : s;
}

String _git(String root, List<String> args, ZfaProcessManager processes) {
  try {
    final r = processes.runSync('git', args, workingDirectory: root);
    return r.stdout.toString();
  } on ProcessException {
    return '';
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
    final rows = <Mutant>[];
    for (final m in RegExp(
      r'^.*(?:survived|SURVIVED).*$',
      multiLine: true,
    ).allMatches(out)) {
      rows.add((
        mutant: m.group(0)!.trim(),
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
  final buf = StringBuffer();
  var quote = '';
  var started = false;
  for (final ch in command.split('')) {
    if (quote.isNotEmpty) {
      if (ch == quote) {
        quote = '';
      } else {
        buf.write(ch);
      }
    } else if (ch == '"' || ch == "'") {
      quote = ch;
      started = true;
    } else if (ch == ' ' || ch == '\t' || ch == '\n') {
      if (started) {
        args.add(buf.toString());
        buf.clear();
        started = false;
      }
    } else {
      buf.write(ch);
      started = true;
    }
  }
  if (started) args.add(buf.toString());
  return args;
}

bool _isSource(String path) =>
    !path.contains('/test/') &&
    !path.endsWith('_test.dart') &&
    path.endsWith('.dart');

// --- verdict + render --------------------------------------------------------

Verdict _verdict(
  Map<String, Evidence> ev,
  List<Finding> f,
  int ct,
  int cc,
  bool measured,
  List<Behavior> behaviors,
) {
  final anyFail =
      ev.values.any((e) => e == Evidence.testAfter || e == Evidence.noTest) ||
      f.any((x) => x.severity == 'HIGH') ||
      (ct > 0 && cc < ct);
  if (anyFail) return Verdict.fail;
  final weak = ev.values.any((e) => e == Evidence.likely) || !measured;
  if (weak) return Verdict.passWithGaps;
  return Verdict.pass;
}

String _reason(Verdict v, List<Finding> f) {
  final high = f.where((x) => x.severity == 'HIGH').toList();
  return switch (v) {
    Verdict.pass => 'every behavior proven and every criterion covered',
    Verdict.passWithGaps => 'no blocking findings; some evidence is weak',
    Verdict.fail =>
      high.isEmpty ? 'a behavior lacks test-first evidence' : high.first.text,
    Verdict.blocked => 'the audit could not run',
  };
}

String _render(Verification v) {
  final c = v.counts;
  final fm = [
    '---',
    'feature: ${v.feature}',
    'verdict: ${v.verdict.label}',
    'standard: tdd-test-quality-rubric.md',
    'verified_at: ${v.verifiedAt}',
    'behaviors: ${v.behaviors.length}',
    'proven: ${c[Evidence.proven.label]}',
    'likely: ${c[Evidence.likely.label]}',
    'test_after: ${c[Evidence.testAfter.label]}',
    'no_test: ${c[Evidence.noTest.label]}',
    'high_smells: ${v.highSmells}',
    'criteria_total: ${v.criteriaTotal}',
    'criteria_covered: ${v.criteriaCovered}',
    "mutation_score: ${v.mutationMeasured ? "measured" : "unmeasured"}",
    'mutants_survived: ${v.mutants.where((m) => m.survived).length}',
    'suite: ${v.suite}',
    '---',
    '',
    '# TDD Verification: ${v.feature}',
    '',
    '**Verdict: ${v.verdict.label}.** ${v.reason}.',
    '',
    '## Test-first evidence',
    '',
    '| Behavior | Class | Evidence |',
    '| -------- | ----- | -------- |',
  ];
  for (final b in v.behaviors) {
    fm.add("| ${b.id} | ${v.evidence[b.id]?.label ?? "?"} | ${b.text} |");
  }
  fm.addAll([
    '',
    '## Findings',
    '',
    '| # | Severity | Finding | Evidence |',
    '| - | -------- | ------- | -------- |',
  ]);
  if (v.findings.isEmpty) {
    fm.add('| - | - | none | - |');
  } else {
    for (var i = 0; i < v.findings.length; i++) {
      final f = v.findings[i];
      fm.add('| ${i + 1} | ${f.severity} | ${f.text} | ${f.evidence} |');
    }
  }
  fm.addAll([
    '',
    '## Mutation results',
    '',
    'Scope: ${v.mutationScope}.',
    'Measured: ${v.mutationMeasured}.',
    '',
  ]);
  if (v.mutants.isEmpty) {
    fm.add('No mutants recorded.');
  } else {
    fm.addAll([
      '| Mutant | Behavior | Survived | Judgment |',
      '| ------ | -------- | -------- | -------- |',
    ]);
    for (final m in v.mutants) {
      fm.add(
        "| ${m.mutant} | ${m.behavior} | ${m.survived ? "Yes" : "No"} | ${m.judgment} |",
      );
    }
  }
  fm.addAll([
    '',
    '## Traceability',
    '',
    'Criteria total: ${v.criteriaTotal}. Covered: ${v.criteriaCovered}.',
    '',
    '## What was not audited',
    '',
  ]);
  v.notAudited.forEach(fm.add);
  return "${fm.join("\n")}\n";
}

void _appendTasks(String tasksPath, List<Finding> findings) {
  final existing = _read(tasksPath) ?? '';
  final high = findings.where((f) => f.severity == 'HIGH').toList();
  final rest = findings.where((f) => f.severity != 'HIGH').toList();
  final lines = ['', '## TDD remediation', ''];
  var n = 1;
  for (final f in [...high, ...rest]) {
    lines.add(
      '- [ ] Remediate finding $n (${f.severity}): ${f.text} — see ${f.evidence}',
    );
    n++;
  }
  _write(tasksPath, "$existing${lines.join("\n")}\n");
}

// --- io helpers --------------------------------------------------------------

bool _exists(String path) => File(path).existsSync();
String? _read(String path) {
  final f = File(path);
  return f.existsSync() ? f.readAsStringSync() : null;
}

void _write(String path, String body) {
  File(path).writeAsStringSync(body);
}

List<String> _cells(String line) => line
    .trim()
    .replaceAll(RegExp(r'^\||\|$'), '')
    .split('|')
    .map((s) => s.trim().replaceAll(RegExp(r'^`|`$'), ''))
    .toList();

/// Parse a Dart test file and confirm it asserts behavior (AST, never regex).
/// Returns true when at least one `expect`/`assert`/`test` invocation is present.
bool dartTestAsserts(String source) {
  final unit = parseString(content: source).unit;
  var found = false;
  void walk(AstNode node) {
    if (node is MethodInvocation &&
        ['expect', 'test', 'testWidgets'].contains(node.methodName.name)) {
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
