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
  // each path on this branch.
  final firstTouch = <String, ({int index, String commit})>{};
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
    if (!RegExp(r'^[AMDRC]').hasMatch(parts.first)) continue;
    // A rename reports the old path then the new one; the new one is last.
    final path = parts.last;
    firstTouch.putIfAbsent(path, () => (index: index, commit: commit));
  }

  final files = <BranchFileAudit>[];
  for (final entry in firstTouch.entries) {
    final source = entry.key;
    if (!source.startsWith('${packagePrefix}lib/') ||
        !source.endsWith('.dart')) {
      continue;
    }
    if (RegExp(r'\.(g|zfa|zorphy)\.dart$').hasMatch(source)) continue;
    // A deleted source has nothing left to grade.
    if (!File(p.join(root, source)).existsSync()) continue;
    final tests = _resolvedTestPaths(source, packagePrefix, imports);
    final sourceTouch = entry.value;
    // The earliest touched covering test carries the strongest commit-order
    // evidence; an untouched one is only evidence that a test exists.
    ({int index, String commit, String path})? testTouch;
    String? existingTest;
    for (final test in tests) {
      final touch = firstTouch[test];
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
      evidence = testTouch.index < sourceTouch.index
          ? BranchEvidence.testFirst
          : testTouch.index == sourceTouch.index
          ? BranchEvidence.sameCommit
          : BranchEvidence.testAfter;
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

/// The test entry points that can cover [source], the mirror pair first.
///
/// The mirror path is always a candidate (it is what [BranchEvidence.noTest]
/// reports as expected), and every test whose import graph reaches [source] is
/// added after it. A part is covered by a test importing the library that owns
/// it.
List<String> _resolvedTestPaths(
  String source,
  String packagePrefix,
  _TestImportGraph imports,
) {
  final mirror = _pairedTestPath(source, packagePrefix);
  final library = imports.libraryOf(source);
  final resolved = <String>[mirror];
  for (final test in imports.testFiles) {
    if (test == mirror) continue;
    final coverage = imports.coverageOf(test);
    if (coverage.contains(source) || coverage.contains(library)) {
      resolved.add(test);
    }
  }
  return resolved;
}

/// The package name declared by the package's `pubspec.yaml`, or the empty
/// string when there is none (a bare fixture checkout): `package:` imports are
/// then unresolvable, while relative ones still are.
String _packageName(String root, String packagePrefix) {
  final pubspec = File(p.join(root, packagePrefix, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return '';
  try {
    final document = loadYamlNode(pubspec.readAsStringSync());
    final name = document is YamlMap ? document['name'] : null;
    return name is String ? name.trim() : '';
  } on YamlException {
    return '';
  }
}

/// The namespace directives of one Dart file.
final class _Directives {
  const _Directives({
    this.imports = const [],
    this.exports = const [],
    this.parts = const [],
    this.partOf,
  });

  final List<String> imports;
  final List<String> exports;
  final List<String> parts;
  final String? partOf;
}

/// The package's test tree, indexed by the `lib/` libraries each test reaches.
///
/// A suite that does not mirror `lib/` still names what it exercises through
/// imports: a flat feature test imports the source it drives, and a barrel
/// suite imports `<package>.dart`, which exports it. Reachability follows
/// imports between test files (a shared harness is a real seam) but, from a
/// `lib/` library, only its exports and parts: a library's private imports are
/// not visible to the test that imports it.
final class _TestImportGraph {
  _TestImportGraph({
    required this.root,
    required this.packagePrefix,
    required this.packageName,
  });

  /// The git toplevel every path is relative to.
  final String root;

  /// The package directory prefix, ending in `/` (empty at the repo root).
  final String packagePrefix;

  /// The package's own name, for resolving `package:` imports.
  final String packageName;

  final Map<String, _Directives> _parsed = {};
  final Map<String, Set<String>> _coverage = {};

  /// Every `test/**/*_test.dart` entry point, repo-relative and sorted.
  late final List<String> testFiles = _listTestFiles();

  List<String> _listTestFiles() {
    final directory = Directory(p.join(root, packagePrefix, 'test'));
    if (!directory.existsSync()) return const [];
    return directory
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => p.posix.normalize(p.relative(file.path, from: root)))
        .where((path) => path.endsWith('_test.dart'))
        .toList()
      ..sort();
  }

  /// The `lib/` paths [testPath] reaches.
  Set<String> coverageOf(String testPath) =>
      _coverage.putIfAbsent(testPath, () => _reach(testPath));

  Set<String> _reach(String testPath) {
    final reached = <String>{};
    final seen = <String>{};
    final queue = <String>[testPath];
    while (queue.isNotEmpty) {
      final path = queue.removeLast();
      if (!seen.add(path)) continue;
      final isTest = path.startsWith('${packagePrefix}test/');
      final isLib = path.startsWith('${packagePrefix}lib/');
      if (!isTest && !isLib) continue;
      final directives = _directivesFor(path);
      if (isLib) {
        reached.add(path);
        queue.addAll(_resolved(directives.exports, path));
        queue.addAll(_resolved(directives.parts, path));
        continue;
      }
      queue.addAll(_resolved(directives.imports, path));
      queue.addAll(_resolved(directives.exports, path));
      queue.addAll(_resolved(directives.parts, path));
    }
    return reached;
  }

  /// The library [source] belongs to: a part resolves to its owner, so a test
  /// importing the owner covers the part.
  String libraryOf(String source) {
    var current = source;
    final seen = <String>{};
    while (seen.add(current)) {
      final partOf = _directivesFor(current).partOf;
      if (partOf == null) return current;
      final owner = _resolve(partOf, current);
      if (owner == null) return current;
      current = owner;
    }
    return current;
  }

  List<String> _resolved(List<String> uris, String from) {
    final targets = <String>[];
    for (final uri in uris) {
      final target = _resolve(uri, from);
      if (target != null) targets.add(target);
    }
    return targets;
  }

  _Directives _directivesFor(String path) => _parsed.putIfAbsent(path, () {
    final file = File(p.join(root, path));
    if (!file.existsSync()) return const _Directives();
    final unit = parseString(
      content: file.readAsStringSync(),
      throwIfDiagnostics: false,
    ).unit;
    final imports = <String>[];
    final exports = <String>[];
    final parts = <String>[];
    String? partOf;
    for (final directive in unit.directives) {
      if (directive is ImportDirective) {
        imports.add(directive.uri.stringValue ?? '');
      } else if (directive is ExportDirective) {
        exports.add(directive.uri.stringValue ?? '');
      } else if (directive is PartDirective) {
        parts.add(directive.uri.stringValue ?? '');
      } else if (directive is PartOfDirective) {
        partOf = directive.uri?.stringValue;
      }
    }
    return _Directives(
      imports: imports.where((uri) => uri.isNotEmpty).toList(),
      exports: exports.where((uri) => uri.isNotEmpty).toList(),
      parts: parts.where((uri) => uri.isNotEmpty).toList(),
      partOf: partOf,
    );
  });

  /// Resolves [uri] as written in [from] to an existing repo-relative path.
  String? _resolve(String uri, String from) {
    if (uri.isEmpty || uri.startsWith('dart:')) return null;
    if (uri.startsWith('package:')) {
      final rest = uri.substring('package:'.length);
      final slash = rest.indexOf('/');
      final name = slash < 0 ? rest : rest.substring(0, slash);
      if (packageName.isEmpty || name != packageName) return null;
      final rel = slash < 0 ? '' : rest.substring(slash + 1);
      if (rel.isEmpty) return null;
      return _existing('${packagePrefix}lib/$rel');
    }
    if (uri.contains(':')) return null;
    return _existing(
      p.posix.normalize(p.posix.join(p.posix.dirname(from), uri)),
    );
  }

  String? _existing(String path) =>
      File(p.join(root, path)).existsSync() ? path : null;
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
