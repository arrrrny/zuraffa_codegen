// Direct mirrored unit tests for lib/tdd_verify_audit.dart — the per-feature
// runAudit engine plus the branch-audit file resolution the mandated case
// exercises (paired/unpaired file counts and the umbrella-barrel exclusion,
// which lives in the test graph the branch audit reads).
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

/// Builds a throwaway package layout from [files] (repo-relative path ->
/// contents) and returns its root; removed when the test finishes. The scan
/// runs against real files on disk, never a stub.
Directory _fixture(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('tdd_verify_audit_');
  addTearDown(() => root.deleteSync(recursive: true));
  files.forEach((rel, content) {
    final file = File(p.join(root.path, rel));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  });
  return root;
}

Directory? _repo;

void _git(Directory repo, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: repo.path);
  if (r.exitCode != 0) fail('git ${args.join(' ')} failed: ${r.stderr}');
}

void _write(Directory repo, String path, String content) {
  final file = File(p.join(repo.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

String _commit(Directory repo, String message) {
  _git(repo, ['add', '-A']);
  _git(repo, ['commit', '-q', '-m', message]);
  return Process.runSync('git', [
    'rev-parse',
    'HEAD',
  ], workingDirectory: repo.path).stdout.toString().trim();
}

void _initRepo() {
  _repo = Directory.systemTemp.createTempSync('zfa-audit-mirror-');
  _git(_repo!, ['init', '-q', '-b', 'main']);
  _git(_repo!, ['config', 'user.email', 'test@example.com']);
  _git(_repo!, ['config', 'user.name', 'Test']);
  _write(_repo!, 'README.md', '# fixture\n');
}

void main() {
  setUp(_initRepo);
  tearDown(() {
    if (_repo != null && _repo!.existsSync()) {
      _repo!.deleteSync(recursive: true);
    }
    _repo = null;
  });

  test('scanProductionFiles includes non-barrel lib/*.dart files in addition to lib/src/**/*.dart', () {
    final root = _fixture({
      // a paired lib/src source: the mirror convention drops lib/src/
      // (lib/src/engine.dart <-> test/engine_test.dart), so it is not reported
      'lib/src/engine.dart': 'int engine() => 1;\n',
      'test/engine_test.dart': 'void main() {}\n',
      // an unpaired lib/src source: lib/src/** stays in scope
      'lib/src/unpaired.dart': 'int unpaired() => 2;\n',
      // a non-barrel TOP-LEVEL lib file with no test: the #2317 case
      'lib/sample_engine.dart': 'int sample() => 3;\n',
      // a pure barrel: excluded by content, not by a hardcoded allowlist
      'lib/zuraffa_codegen.dart': "library;\n\nexport 'src/engine.dart';\n",
    });

    final unpaired = scanProductionFiles(root.path);

    expect(
      unpaired,
      contains('lib/sample_engine.dart'),
      reason: 'a non-barrel top-level lib/*.dart is a pairing unit',
    );
    expect(
      unpaired,
      contains('lib/src/unpaired.dart'),
      reason: 'lib/src/** is still in scope',
    );
    expect(
      unpaired,
      isNot(contains('lib/src/engine.dart')),
      reason: 'a paired source is not reported',
    );
    expect(
      unpaired,
      isNot(contains('lib/zuraffa_codegen.dart')),
      reason: 'a pure export barrel is excluded',
    );
  });

  test('barrel-only lib/zuraffa_codegen.dart with only export directives remains excluded', () {
    final root = _fixture({
      'lib/zuraffa_codegen.dart': "library;\n\nexport 'src/engine.dart';\n",
    });

    // If the barrel were treated as a normal source it would be flagged
    // (no test); content-based barrel exclusion keeps it out.
    expect(
      scanProductionFiles(root.path),
      isEmpty,
      reason: 'a barrel-only lib/ is not a pairing unit and needs no mirror',
    );
  });

  test('computes exact paired vs unpaired file counts and excludes barrel-only '
      'exports', () {
    // lib/a.dart and lib/b.dart are reachable only through lib/barrel.dart,
    // an umbrella barrel (no declarations/imports, two exports). The import
    // graph must not traverse a barrel's exports, so a.dart/b.dart stay
    // unpaired even though test/barrel_test.dart imports the barrel; the
    // barrel itself pairs directly. Paired vs unpaired counts are exact.
    // Root commit first so the audited range starts before the foo commit.
    _commit(_repo!, 'chore: init');

    _write(_repo!, 'lib/foo.dart', 'int foo() => 1;\n');
    _write(
      _repo!,
      'test/foo_test.dart',
      'import "../lib/foo.dart";\n'
          'void main() { expect(foo(), 1); }\n',
    );
    _commit(_repo!, 'feat: foo with test');

    _write(_repo!, 'lib/a.dart', 'int a() => 1;\n');
    _write(_repo!, 'lib/b.dart', 'int b() => 2;\n');
    _write(_repo!, 'lib/barrel.dart', "export 'a.dart';\nexport 'b.dart';\n");
    _write(
      _repo!,
      'test/barrel_test.dart',
      'import "../lib/barrel.dart";\n'
          'void main() { expect(1, 1); }\n',
    );
    _commit(_repo!, 'feat: barrel and a/b');

    // Base is the root (init) commit, so the whole branch is audited.
    final base = _firstCommit(_repo!);
    final audit = runBranchAudit(repoRoot: _repo!.path, base: base);

    expect(audit.files, hasLength(4));
    final bySource = {for (final f in audit.files) f.source: f};

    // Exact counts: 2 paired (foo, barrel), 2 unpaired (a, b behind the
    // barrel-only export).
    final paired = audit.files
        .where((f) => f.evidence != BranchEvidence.noTest)
        .length;
    final unpaired = audit.files
        .where((f) => f.evidence == BranchEvidence.noTest)
        .length;
    expect(paired, 2);
    expect(unpaired, 2);

    // The barrel exclusion: a.dart/b.dart are NOT paired via the barrel.
    expect(bySource['lib/a.dart']!.evidence, BranchEvidence.noTest);
    expect(bySource['lib/b.dart']!.evidence, BranchEvidence.noTest);
    expect(bySource['lib/a.dart']!.test, 'test/a_test.dart');
    expect(bySource['lib/b.dart']!.test, 'test/b_test.dart');

    // The barrel itself pairs directly with its importer.
    expect(bySource['lib/barrel.dart']!.evidence, BranchEvidence.sameCommit);
    expect(bySource['lib/barrel.dart']!.test, 'test/barrel_test.dart');

    // And the genuinely paired file is paired.
    expect(bySource['lib/foo.dart']!.evidence, BranchEvidence.sameCommit);
    expect(audit.passed, isFalse, reason: 'unpaired a/b fail the branch');
  });

  test('runAudit reports exact criterion totals and coverage on a clean feature', () {
    // A self-contained feature: one behaviour, one red cycle, one asserting
    // test, one spec criterion, all in a single commit (so evidence is LIKELY,
    // the squashed-history case — deterministic without git-order flakiness).
    final root = _repo!;
    _write(root, '.specify/memory/tdd-profile.md', '# profile\n');
    final feature = p.join(root.path, 'spec-x');
    _write(
      root,
      p.join('spec-x', 'spec.md'),
      '# Spec\n\n- [ ] AC-1: does a thing\n',
    );
    _write(root, p.join('spec-x', 'tasks.md'), '- [ ] A1 does a thing\n');
    _write(
      root,
      p.join('spec-x', 'tdd', 'test-list.md'),
      '### core\n'
      '| id | text | traces | kind | state | test |\n'
      '| --- | --- | --- | --- | --- | --- |\n'
      '| A1 | does a thing | AC-1 | behavior | DONE | test/foo_test.dart |\n',
    );
    _write(
      root,
      p.join('spec-x', 'tdd', 'cycle-log.md'),
      '# Cycle Log\n\n## Cycle 1: A1\n\n- red: compile error\n',
    );
    _write(root, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
    _commit(root, 'chore: init feature');

    final r = runAudit(
      repoRoot: root.path,
      featureDir: feature,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );

    expect(r.behaviors, hasLength(1));
    expect(r.behaviors.single.id, 'A1');
    expect(r.evidence['A1'], Evidence.likely);
    expect(r.criteriaTotal, 1);
    expect(r.criteriaCovered, 1);
    expect(r.findings, isEmpty);
    expect(r.verdict, Verdict.passWithGaps);
    expect(r.mutationMeasured, isFalse);
  });
}

/// The first (root) commit of the fixture repository.
String _firstCommit(Directory repo) {
  final r = Process.runSync('git', [
    'rev-list',
    '--max-parents=0',
    'HEAD',
  ], workingDirectory: repo.path);
  return r.stdout.toString().trim().split('\n').last;
}
