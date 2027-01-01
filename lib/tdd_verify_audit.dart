part of 'tdd_verify.dart';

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
    if (b.test.isNotEmpty) {
      final testPath = p.join(repoRoot, b.test);
      if (!_exists(testPath)) {
        findings.add((
          severity: 'HIGH',
          text: '${b.id} traces to a missing test',
          evidence: b.test,
        ));
      } else if (p.extension(b.test) != '.dart') {
        findings.add((
          severity: 'MED',
          text: '${b.id} traces to a non-Dart artifact',
          evidence: b.test,
        ));
      }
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
    // Replace any existing remediation section instead of appending a second:
    // strip it, then let _appendTasks write the fresh block exactly once.
    _write(tasksPath, _withoutRemediationSection(_read(tasksPath) ?? ''));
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
///
/// A trace cell may name several criteria (`AC-1, AC-2`); each real id in the
/// cell counts, so a multi-ID cell neither inflates nor deflates coverage.
int _criteriaCovered(List<Behavior> behaviors, String featureDir) {
  final ids = _criteriaIds(featureDir);
  final covered = <String>{};
  for (final b in behaviors) {
    if (b.traces.isEmpty) continue;
    for (final raw in b.traces.split(',')) {
      final id = raw.trim();
      if (id.isNotEmpty && ids.contains(id)) covered.add(id);
    }
  }
  return covered.length;
}

// --- remediation tasks -------------------------------------------------------

/// [tasks] with any `## TDD remediation` section removed: every heading
/// through the next line-start `## ` heading (or EOF), along with the blank
/// line(s) before it, looping so a pre-duplicated file — left by the old
/// appending code, the exact bug this PR fixes — loses all of them. Everything
/// else is preserved byte-for-byte.
String _withoutRemediationSection(String tasks) {
  const heading = '## TDD remediation';
  var out = tasks;
  while (true) {
    final start = out.indexOf(heading);
    if (start < 0) break;
    var beginning = start;
    while (beginning > 0 && out[beginning - 1] == '\n') {
      beginning--;
    }
    final next = out.indexOf('\n## ', start + heading.length);
    final end = next < 0 ? out.length : next;
    final head = out.substring(0, beginning).replaceAll(RegExp(r'\n+$'), '');
    out = '$head${out.substring(end)}';
  }
  return out;
}

// --- git ---------------------------------------------------------------------

List<String> _commits(String root, bool branch, ZfaProcessManager processes) {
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
  // --reverse walks oldest-first so putIfAbsent records the FIRST touch, not
  // the most recent commit. [AMDRC]\d* matches rename/copy statuses (R100,
  // C100) and split('\t').last takes the new path of a rename.
  final r = _git(root, [
    'log',
    '--reverse',
    '--name-status',
    '--format=',
    range,
  ], processes);
  final firstTouch = <String, String>{};
  for (final line in r.split('\n')) {
    if (!RegExp(r'^([AMDRC])\d*\t').hasMatch(line)) continue;
    final parts = line.split('\t');
    if (parts.length < 2) continue;
    firstTouch.putIfAbsent(parts.last, () => parts.first.substring(0, 1));
  }
  return firstTouch;
}

String _branchRange(String root, ZfaProcessManager processes) {
  final base = _git(root, [
    'rev-parse',
    '--verify',
    'origin/master',
  ], processes).trim();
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
    // A non-zero exit means the command failed; feeding its possibly partial
    // stdout back would corrupt the result, so surface it as no data instead.
    if (r.exitCode != 0) return '';
    return r.stdout.toString();
  } on ProcessException {
    return '';
  }
}

// --- production-file scan (issue #2317) ------------------------------------

/// The three suffixes the builders emit in place (`build_to: source`): emitted
/// output is never a pairing unit, exactly as `mutation_gate.dart` treats it.
final RegExp _generatedDartPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// The mirror test path for a repo-relative [source] under `lib/`, or `null`
/// when it is not a pairing unit.
///
/// `lib/src/<path>.dart` -> `test/<path>_test.dart` and top-level
/// `lib/<file>.dart` -> `test/<file>_test.dart` (the `lib/src/` prefix drops;
/// top-level `lib/*.dart` is a unit like `lib/src/**`, #2047). Any other
/// `lib/<subdir>/` that is not `lib/src/` is not a pairing unit.
String? _pairedTestFor(String source) {
  if (!source.startsWith('lib/')) return null;
  final afterLib = source.substring('lib/'.length);
  final String rel;
  if (afterLib.startsWith('src/')) {
    rel = afterLib.substring('src/'.length);
  } else if (!afterLib.contains('/')) {
    rel = afterLib;
  } else {
    return null;
  }
  if (!rel.endsWith('.dart')) return null;
  final stem = rel.substring(0, rel.length - '.dart'.length);
  return 'test/${stem}_test.dart';
}

/// Reads one library file's directives and top-level declaration count, so the
/// scan can classify it. Reuses the library's `_Directives` shape.
_Directives _readDirectives(String path) {
  final unit = parseString(
    content: File(path).readAsStringSync(),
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
    declarationCount: unit.declarations.length,
  );
}

/// The pairing scan for the TDD audit: every hand-written production source
/// under `lib/` that has no paired `test/**_test.dart`, sorted for a
/// deterministic report.
///
/// Top-level `lib/*.dart` is a pairing unit like `lib/src/**` (#2317; the
/// mutation gate has held them to pairing since #2047), so a non-`lib/src/`
/// file can no longer escape the audit. Excluded, never silently: generated
/// parts, `part of` files (the `lib/tdd_verify_*.dart` parts resolve to the
/// `tdd_verify.dart` test), and pure export barrels — a file with no imports,
/// no parts and no top-level declarations that only re-exports. The barrel
/// rule is content-based, so a barrel is excluded wherever it lives.
List<String> scanProductionFiles(String repoRoot) {
  final unpaired = <String>[];
  final libDir = Directory(p.join(repoRoot, 'lib'));
  if (!libDir.existsSync()) return unpaired;
  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final rel = p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');
    if (_generatedDartPart.hasMatch(rel)) continue;
    final shape = _readDirectives(entity.path);
    if (shape.partOf != null) continue; // a part, not a standalone library
    if (shape.imports.isEmpty &&
        shape.parts.isEmpty &&
        shape.declarationCount == 0 &&
        shape.exports.isNotEmpty) {
      continue; // a pure re-export barrel
    }
    final test = _pairedTestFor(rel);
    if (test == null) continue; // not a pairing unit
    if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
  }
  unpaired.sort();
  return unpaired;
}

/// Walk upward from [start] to the nearest ancestor holding a `.specify/`
/// directory, so a feature audit works from any subdirectory. Falls back to
/// [start] when none is found (the audit then reports its usual BLOCKED
/// reason).
