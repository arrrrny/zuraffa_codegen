part of 'tdd_verify.dart';

BranchAudit runBranchAudit({
  required String repoRoot,
  String? base,
  ZfaProcessManager? processManager,
}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  final root = _git(repoRoot, [
    'rev-parse',
    '--show-toplevel',
  ], processes).trim();
  if (root.isEmpty) {
    throw ZfaMisuseError(
      'tdd verify: $repoRoot is not inside a git repository',
      fixHint: 'run from a checkout, or pass one with -C',
    );
  }
  final resolvedBase = _resolveBranchBase(root, base, processes);
  final packagePrefix = _packagePrefix(repoRoot, processes);
  final imports = _TestImportGraph(
    root: root,
    packagePrefix: packagePrefix,
    packageName: _packageName(root, packagePrefix),
  );
  final head = _shortSha(root, processes);
  final log = _git(root, [
    'log',
    '--reverse',
    '--format=commit %h',
    '--name-status',
    '$resolvedBase..HEAD',
  ], processes);

  // The earliest commit (oldest first, so the first touch wins) that changed
  // each path on this branch. Sources and tests are tracked separately: a
  // deleted test (D) must never prove a later lib/ source landed first, so
  // test touches are recorded only for add/modify/copy/rename (AMRC).
  final firstTouch = <String, ({int index, String commit})>{};
  final testFirstTouch = <String, ({int index, String commit})>{};
  var index = -1;
  var commit = '';
  for (final raw in log.split('\n')) {
    final line = raw.trimRight();
    if (line.startsWith('commit ')) {
      index++;
      commit = line.substring('commit '.length).trim();
      continue;
    }
    if (index < 0 || line.isEmpty) continue;
    final parts = line.split('\t');
    if (parts.length < 2) continue;
    final status = parts.first;
    if (!RegExp(r'^[AMDRC]').hasMatch(status)) continue;
    // A rename reports the old path then the new one; the new one is last.
    final path = parts.last;
    if (_isLibSourcePath(path, packagePrefix)) {
      firstTouch.putIfAbsent(path, () => (index: index, commit: commit));
    } else if (_isTestPath(path, packagePrefix) &&
        RegExp(r'^[AMRC]').hasMatch(status)) {
      testFirstTouch.putIfAbsent(path, () => (index: index, commit: commit));
    }
  }

  final files = <BranchFileAudit>[];
  for (final entry in firstTouch.entries) {
    final source = entry.key;
    if (!source.startsWith('${packagePrefix}lib/') ||
        !source.endsWith('.dart')) {
      continue;
    }
    if (RegExp(r'\.(g|zfa|zorphy)\.dart$').hasMatch(source)) continue;
    // A file the generator owns is builder output, never hand-written
    // behaviour: its paired test is generated from the same descriptors, so
    // the test-first evidence lives in the generator's own suite. The marker
    // is read from the leading comments only, with the canonical name, so a
    // body comment or a bare GENERATED cannot waive a hand-written source.
    if (_carriesGeneratedHeader(p.join(root, source))) continue;
    // A deleted source has nothing left to grade.
    if (!File(p.join(root, source)).existsSync()) continue;
    final tests = _resolvedTestPaths(source, packagePrefix, imports);
    final sourceTouch = entry.value;
    // The earliest touched covering test carries the strongest commit-order
    // evidence; an untouched one is only evidence that a test exists.
    ({int index, String commit, String path})? testTouch;
    String? existingTest;
    for (final test in tests) {
      final touch = testFirstTouch[test];
      if (touch != null) {
        if (testTouch == null || touch.index < testTouch.index) {
          testTouch = (index: touch.index, commit: touch.commit, path: test);
        }
      } else if (existingTest == null &&
          File(p.join(root, test)).existsSync()) {
        existingTest = test;
      }
    }
    final test = testTouch?.path ?? existingTest ?? tests.first;
    final BranchEvidence evidence;
    if (testTouch != null) {
      // A test that landed first but is an empty stub is a placeholder, not a
      // proof: grade it as a blocking row instead of testFirst/sameCommit. A
      // plain main that reaches the source through a harness is not a stub and
      // still counts as test-first (see _hasEmptyStubTest).
      final stub = _hasEmptyStubTest(root, test);
      if (testTouch.index < sourceTouch.index) {
        evidence = stub ? BranchEvidence.noTest : BranchEvidence.testFirst;
      } else if (testTouch.index == sourceTouch.index) {
        evidence = stub ? BranchEvidence.noTest : BranchEvidence.sameCommit;
      } else {
        evidence = BranchEvidence.testAfter;
      }
    } else if (existingTest != null) {
      evidence = BranchEvidence.existingTest;
    } else {
      evidence = BranchEvidence.noTest;
    }
    files.add(
      BranchFileAudit(
        source: source,
        test: test,
        sourceCommit: sourceTouch.commit,
        testCommit: testTouch?.commit,
        evidence: evidence,
      ),
    );
  }
  files.sort((a, b) => a.source.compareTo(b.source));
  // Waivers are applied only after the audit produced its rows: a crashed
  // audit (an unresolvable base, no git repository) throws above this line, so
  // it can never be waived.
  final waivers = _readTddWaivers(root);
  // Full shas in base..HEAD: a commit-scoped waiver applies only while its
  // commit is in this range, so an already-merged waiver cannot exempt a file
  // in a later PR (#2148). Unscoped rows ignore the set (backwards compatible).
  final rangeShas = <String>{
    for (final line in _git(root, [
      'rev-list',
      '$resolvedBase..HEAD',
    ], processes).split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  };
  for (var i = 0; i < files.length; i++) {
    if (!files[i].evidence.blocks) continue;
    final waiver = _matchingWaiver(
      waivers,
      files[i].source,
      root: root,
      processes: processes,
      rangeShas: rangeShas,
    );
    if (waiver != null) files[i] = files[i].withWaiver(waiver.reason);
  }
  return BranchAudit(base: resolvedBase, head: head, files: files);
}

/// The repo-relative directory of the Dart package the audit runs in, as a
/// prefix ending in `/` (the empty string at the repository root).
///
/// [start] may be any directory inside the checkout, and a monorepo package's
/// sources are `packages/<pkg>/lib/…` from the git toplevel. The nearest
/// `pubspec.yaml` at or above [start] names the package. `git rev-parse
/// --show-prefix` resolves [start] against the toplevel, so a symlinked
/// checkout (macOS `/tmp` -> `/private/tmp`) still compares correctly.
String _packagePrefix(String start, ZfaProcessManager processes) {
  final prefix = _git(start, ['rev-parse', '--show-prefix'], processes).trim();
  final segments = prefix.isEmpty
      ? <String>[]
      : prefix.substring(0, prefix.length - 1).split('/');
  var dir = Directory(p.normalize(p.absolute(start)));
  while (true) {
    if (File(p.join(dir.path, 'pubspec.yaml')).existsSync()) {
      return segments.isEmpty ? '' : '${segments.join('/')}/';
    }
    if (segments.isEmpty) return '';
    segments.removeLast();
    final parent = dir.parent;
    if (parent.path == dir.path) return '';
    dir = parent;
  }
}

/// `[<package>/]lib/[src/]<path>.dart` -> `[<package>/]test/<path>_test.dart`.
/// It follows the same `lib/[src/]...` convention `tool/mutation_gate.dart
/// --check-tdd-pairing` uses for `lib/src/**`, but this audit pairs all of the
/// package's `lib/`.
///
/// This is the canonical mirror pair, not the only way a test can cover a
/// source: [_resolvedTestPaths] keeps it as the first candidate and adds every
/// test that reaches the source through imports.
String _pairedTestPath(String source, String packagePrefix) {
  var rel = source.substring(packagePrefix.length + 'lib/'.length);
  if (rel.startsWith('src/')) rel = rel.substring('src/'.length);
  return '${packagePrefix}test/${rel.substring(0, rel.length - '.dart'.length)}_test.dart';
}

String _resolveBranchBase(
  String root,
  String? requested,
  ZfaProcessManager processes,
) {
  if (requested != null && requested.trim().isNotEmpty) {
    final sha = _git(root, [
      'rev-parse',
      '--verify',
      '--quiet',
      requested,
    ], processes).trim();
    if (sha.isEmpty) {
      throw ZfaMisuseError(
        'tdd verify: base ref "$requested" does not resolve in $root',
        fixHint: 'pass a ref that exists, e.g. --base origin/master',
      );
    }
    return requested;
  }
  for (final candidate in const [
    'origin/HEAD',
    'origin/master',
    'origin/main',
    'master',
    'main',
  ]) {
    final sha = _git(root, [
      'rev-parse',
      '--verify',
      '--quiet',
      candidate,
    ], processes).trim();
    if (sha.isNotEmpty) return candidate;
  }
  throw ZfaMisuseError(
    'tdd verify: no base branch to audit against in $root',
    fixHint: 'pass a ref that exists, e.g. --base origin/master',
  );
}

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

/// The provenance marker `zuraffa_codegen` writes into every file it owns.
const String _generatedHeaderMarker = 'GENERATED BY zuraffa_codegen';

/// Whether [path] is a `lib/` source of the package (as opposed to a test).
bool _isLibSourcePath(String path, String packagePrefix) =>
    path.startsWith('${packagePrefix}lib/') && path.endsWith('.dart');

/// Whether [path] is one of the package's test entry points: under `test/`,
/// `test_flutter/` or `integration_test/` and ending `_test.dart`, which is
/// exactly the set [_resolvedTestPaths] can return.
bool _isTestPath(String path, String packagePrefix) =>
    (path.startsWith('${packagePrefix}test/') ||
        path.startsWith('${packagePrefix}test_flutter/') ||
        path.startsWith('${packagePrefix}integration_test/')) &&
    path.endsWith('_test.dart');

const _assertionCalls = {
  'expect',
  'expectLater',
  'fail',
  'verify',
  'verifyNever',
};

/// Whether [node] contains an assertion call or `assert` (AST, not regex).
bool _nodeHasAssertion(AstNode node) {
  var found = false;
  void walk(AstNode n) {
    if (found) return;
    if (n is MethodInvocation && _assertionCalls.contains(n.methodName.name)) {
      found = true;
    }
    if (n is AssertStatement) found = true;
    for (final child in n.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(node);
  return found;
}

Iterable<AstNode> _astNodes(AstNode root) sync* {
  yield root;
  for (final child in root.childEntities.whereType<AstNode>()) {
    yield* _astNodes(child);
  }
}

/// Whether [testPath] is a stub: a `test`/`testWidgets` block whose body
/// carries no assertion. An empty placeholder must never prove a later source
/// landed first. A plain `main` that reaches the source through a harness has
/// no `test` wrapper and is not a stub, so it still counts as test-first.
bool _hasEmptyStubTest(String root, String testPath) {
  final file = File(p.join(root, testPath));
  if (!file.existsSync()) return true; // a missing test is not a proof
  final unit = parseString(
    content: file.readAsStringSync(),
    throwIfDiagnostics: false,
  ).unit;
  for (final node in _astNodes(unit)) {
    if (node is! MethodInvocation) continue;
    final name = node.methodName.name;
    if (name != 'test' && name != 'testWidgets') continue;
    final expressions = node.argumentList.childEntities
        .whereType<Expression>()
        .toList();
    final callback = expressions.isEmpty ? null : expressions.last;
    if (callback == null || !_nodeHasAssertion(callback)) return true;
  }
  return false;
}

/// Whether [path]'s leading comments carry the generator's provenance marker.
///
/// Only the trivia before the first token counts, and only a line comment whose
/// trimmed body STARTS with the canonical marker: the exemption removes a
/// source from the test-first audit, so a body comment, a bare `GENERATED`, or
/// a negated header (`// NOT GENERATED BY zuraffa_codegen`) must never be able
/// to waive a hand-written file.
bool _carriesGeneratedHeader(String path) {
  final file = File(path);
  if (!file.existsSync()) return false;
  final unit = parseString(
    content: file.readAsStringSync(),
    throwIfDiagnostics: false,
  ).unit;
  for (
    Token? comment = unit.beginToken.precedingComments;
    comment != null;
    comment = comment.next
  ) {
    if (!comment.lexeme.startsWith('//')) continue;
    final body = comment.lexeme.replaceFirst(RegExp(r'^//+'), '').trim();
    if (body.startsWith(_generatedHeaderMarker)) return true;
  }
  return false;
}

List<String> _cells(String line) => line
    .trim()
    .replaceAll(RegExp(r'^\||\|$'), '')
    .split('|')
    .map((s) => s.trim().replaceAll(RegExp(r'^`|`$'), ''))
    .toList();

/// Parse a Dart test file and confirm it asserts behavior (AST, never regex).
/// Returns true when at least one `expect`/`assert`/`test` invocation is present.
/// A non-Dart artifact (a shell script, a JSON fixture) parses with diagnostics
/// and is evidence-less, never a crash.
