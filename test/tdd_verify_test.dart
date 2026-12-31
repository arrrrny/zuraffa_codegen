import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

import 'support/fake_zfa_process_manager.dart';

/// Golden test: the auditor is deterministic — same fixture in, byte-identical
/// `verification.md` out. The fixture is copied into a temp workspace with no
/// `.git`, so git history is empty and every DONE behavior classifies LIKELY
/// (squashed/unknown order), independent of the host repository's real log.
void main() {
  late Directory ws;
  late String featureDir;

  setUp(() {
    ws = Directory.systemTemp.createTempSync('zfa-verify-golden-');
    final fixtures = p.join(ws.path, 'test/fixtures');
    Directory(fixtures).createSync(recursive: true);
    _copyTree(Directory(p.join('test', 'fixtures')), fixtures);
    _copyTree(
      Directory(p.join('test', 'fixtures', '.specify')),
      p.join(ws.path, '.specify'),
    );
    featureDir = p.join(fixtures, 'sample-feature');
  });

  tearDown(() {
    if (ws.existsSync()) ws.deleteSync(recursive: true);
  });

  test('golden: PASS_WITH_GAPS report is byte-identical', () {
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: true,
      writeTasks: false,
    );

    expect(r.verdict, Verdict.passWithGaps);
    expect(r.evidence.values, everyElement(Evidence.likely));
    expect(r.criteriaTotal, 2);
    expect(r.criteriaCovered, 2);

    final report = File(p.join(featureDir, 'tdd/verification.md'))
        .readAsStringSync();
    final golden = File(p.join('test', 'fixtures', 'golden-verification.md'))
        .readAsStringSync();
    expect(report, golden);
  });

  test('quick modifier skips mutation and records it unmeasured', () {
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );
    expect(r.mutationMeasured, isFalse);
    expect(r.mutationScope, contains('quick'));
  });

  test('a DONE behavior with no red-phase entry fails closed', () {
    final log = File(p.join(featureDir, 'tdd/cycle-log.md'));
    log.writeAsStringSync(
      '# Cycle Log: Sample Feature\n\nNo cycles recorded.\n',
    );
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );
    expect(r.verdict, Verdict.fail);
    expect(r.evidence.values, everyElement(Evidence.testAfter));
  });

  test('dartTestAsserts is AST-based, not regex', () {
    expect(dartTestAsserts('void main() { expect(1, 1); }'), isTrue);
    expect(dartTestAsserts("void main() { print('expect'); }"), isFalse);
    expect(dartTestAsserts('void main() { assert(true); }'), isTrue);
  });

  test('dartTestAsserts credits assertions, never a bare test wrapper', () {
    expect(dartTestAsserts("void main() { test('empty', () {}); }"), isFalse);
    expect(
      dartTestAsserts("void main() { testWidgets('empty', (t) async {}); }"),
      isFalse,
    );
    expect(
      dartTestAsserts("void main() { test('x', () { expect(1, 1); }); }"),
      isTrue,
    );
    expect(
      dartTestAsserts(
        "void main() { test('x', () async { await expectLater(1, 1); }); }",
      ),
      isTrue,
    );
    expect(
      dartTestAsserts("void main() { test('x', () { fail('boom'); }); }"),
      isTrue,
    );
  });

  test('a quoted {files} expansion stays one mutation argument', () {
    final fake = FakeZfaProcessManager(
      onRun: (executable, arguments, workingDirectory) {
        if (executable == 'git') {
          if (arguments.first == 'log' && arguments.contains('--name-status')) {
            return const ZfaProcessResult(
              exitCode: 0,
              stdout: 'M\tlib/a.dart\nM\tlib/b.dart\n',
            );
          }
          if (arguments.first == 'log') {
            return const ZfaProcessResult(
              exitCode: 0,
              stdout: 'abc1234\nabc1233\n',
            );
          }
        }
        return const ZfaProcessResult(exitCode: 0);
      },
    );

    runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: false, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
      processManager: fake,
    );

    expect(
      fake.commands,
      contains(
        equals([
          'dart',
          'run',
          'mutation_test',
          '--mutate',
          'lib/a.dart lib/b.dart',
        ]),
      ),
    );
  });

  test('a zero-mutant sweep records no phantom surviving mutant', () {
    final fake = _mutationFake(
      'mutants: 0 (0 killed, 0 excluded by proof, 0 survived)\n'
      'mutation_gate: pass\n',
    );

    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: false, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: true,
      writeTasks: false,
      processManager: fake,
    );

    expect(r.mutants, isEmpty);
    expect(
      r.findings.where((f) => f.text.startsWith('surviving mutant')),
      isEmpty,
    );
    final report = File(p.join(featureDir, 'tdd/verification.md'))
        .readAsStringSync();
    expect(report, contains('mutants_survived: 0'));
    expect(report, isNot(contains('Survived: Yes')));
    expect(report, isNot(contains('surviving mutant')));
  });

  test('a summary with survivors keeps the per-mutant rows, never the '
      'summary line', () {
    final fake = _mutationFake(
      'mutants: 2 (1 killed, 0 excluded by proof, 1 survived)\n'
      'survivor  lib/a.dart: 1\n'
      'survived  lib/a.dart:10:5 [BinaryOperator] replaced >= with >\n'
      'mutation_gate: FAIL\n',
    );

    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: false, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: true,
      writeTasks: false,
      processManager: fake,
    );

    expect(r.mutants, hasLength(1));
    expect(r.mutants.single.mutant, contains('replaced >= with >'));
    expect(r.mutants.single.mutant, isNot(contains('mutants: 2')));
    expect(r.mutants.single.survived, isTrue);
    final report = File(p.join(featureDir, 'tdd/verification.md'))
        .readAsStringSync();
    expect(report, contains('mutants_survived: 1'));
    expect(report, contains('surviving mutant: survived  lib/a.dart:10:5'));
    expect(report, isNot(contains('| mutants: 2')));
  });

  test('a tally-only sweep with survivors keeps a row derived from the '
      'tally', () {
    final fake = _mutationFake(
      'mutants: 2 (1 killed, 0 excluded by proof, 1 survived)\n'
      'mutation_gate: FAIL\n',
    );

    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: false, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: true,
      writeTasks: false,
      processManager: fake,
    );

    expect(r.mutationMeasured, isTrue);
    expect(r.mutants, hasLength(1));
    expect(r.mutants.single.mutant, contains('1 survived mutant(s)'));
    expect(r.mutants.single.survived, isTrue);
    expect(
      r.findings.where((f) => f.text.startsWith('surviving mutant')),
      isNotEmpty,
    );
    final report = File(p.join(featureDir, 'tdd/verification.md'))
        .readAsStringSync();
    expect(report, contains('mutants_survived: 1'));
  });

  test('the tally is filtered whichever order its counts are printed in', () {
    final fake = _mutationFake(
      'mutants: 2 (1 survived, 1 killed)\n'
      'survived  lib/a.dart:10:5 [BinaryOperator] replaced >= with >\n',
    );

    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: false, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
      processManager: fake,
    );

    expect(r.mutants, hasLength(1));
    expect(r.mutants.single.mutant, contains('replaced >= with >'));
    expect(r.mutants.single.mutant, isNot(contains('mutants: 2')));
  });

  test('dartTestAsserts treats a non-Dart artifact as evidence-less, never '
      'a crash', () {
    expect(dartTestAsserts('#!/bin/sh\nexit 0\n'), isFalse);
  });

  test('a test column naming an existing non-Dart artifact is a typed '
      'finding, never a parse crash', () {
    _git(ws, ['init', '-q', '-b', 'main']);
    _git(ws, ['config', 'user.email', 'test@example.com']);
    _git(ws, ['config', 'user.name', 'Test']);
    _commit(ws, 'chore: fixture');
    _write(ws, 'tool/check_provenance.sh', '#!/bin/sh\nexit 0\n');
    final list = File(p.join(featureDir, 'tdd/test-list.md'));
    list.writeAsStringSync(
      '${list.readAsStringSync()}\n'
      '| U129 | The provenance check finds stale receipts | FR-049 | example '
      '| DONE | `tool/check_provenance.sh` |\n',
    );
    final log = File(p.join(featureDir, 'tdd/cycle-log.md'));
    log.writeAsStringSync(
      '${log.readAsStringSync()}\n'
      '## Cycle 9: U129\n'
      '- red: dart test tool/check_provenance.sh -> command not found\n',
    );
    _commit(ws, 'feat: add provenance row');

    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );

    expect(r.findings.map((f) => f.text), contains(contains('non-Dart')));
  });

  test('criteria coverage ignores trace labels that are not real AC ids', () {
    // A bogus / N/A trace must not count as coverage past criteria_total.
    final list = File(p.join(featureDir, 'tdd/test-list.md'));
    list.writeAsStringSync(
      '${list.readAsStringSync()}\n'
      '| A3 | Bogus trace | N/A | example | DONE | '
      '`test/fixtures/sample-feature/a1.dart` |\n',
    );
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: featureDir,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );
    expect(r.criteriaTotal, 2);
    expect(r.criteriaCovered, 2); // only AC-1/AC-2 counted, not "N/A"
    expect(r.criteriaCovered, lessThanOrEqualTo(r.criteriaTotal));
  });

  // --- #2048: non-branch audit git history -----------------------------------

  test('non-branch history parses an R100 rename and counts the new path as touched', () {
    // git log reports newest-first by default. The audit must walk oldest-first
    // (--reverse) and match R100/C100 renames taking the new path, so a test
    // that was renamed still counts as the touched test.
    final feature = _miniFeature(
      ws,
      'mini-renamed',
      spec: '- [ ] AC-1: renamed evidence\n',
      rows: [
        [
          'A9',
          'renamed test evidence',
          'AC-1',
          'example',
          'DONE',
          'test/fixtures/mini-renamed/new_test.dart',
        ],
      ],
      cycleIds: ['A9'],
    );
    final fake = _gitFake(
      // newest commit first, as real git prints it: an unrelated M, then the
      // older R100 rename of the test (old path <tab> new path).
      nameStatus:
          'M\tlib/other.dart\n'
          'R100\ttest/fixtures/mini-renamed/old_test.dart'
          '\ttest/fixtures/mini-renamed/new_test.dart\n',
    );
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: feature.path,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
      processManager: fake,
    );
    // Unfixed: the R100 line is skipped, so new_test.dart is not touched and
    // the evidence collapses to LIKELY. The fix walks oldest-first and records
    // the rename's new path.
    expect(r.evidence['A9'], Evidence.proven);
  });

  test('non-branch first-touch records the OLDEST commit, not the newest', () {
    // The traced test is ADDED in the oldest commit and MODIFIED in the newest.
    // With --reverse the map records the oldest first-touch ('A'); dropping
    // --reverse makes it record the newest ('M'). The evidence path reads only
    // the key set, so the map value is asserted directly to give this test
    // teeth on the ordering the R100 test above cannot see.
    final feature = _miniFeature(
      ws,
      'mini-order',
      spec: '- [ ] AC-1: oldest first touch\n',
      rows: [
        [
          'O1',
          'oldest first touch',
          'AC-1',
          'example',
          'DONE',
          'test/fixtures/mini-order/foo_test.dart',
        ],
      ],
      cycleIds: ['O1'],
    );
    final fake = _gitFakeOrdered(
      commitsNewestFirst: [
        // newest commit: modifies the traced test and an unrelated file
        'M\ttest/fixtures/mini-order/foo_test.dart\n'
            'M\tlib/other.dart\n',
        // oldest commit: adds the traced test
        'A\ttest/fixtures/mini-order/foo_test.dart\n',
      ],
    );
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: feature.path,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
      processManager: fake,
    );
    expect(r.evidence['O1'], Evidence.proven);
    final touched = touchedFilesForTest(ws.path, false, fake);
    expect(
      touched['test/fixtures/mini-order/foo_test.dart'],
      'A',
      reason:
          'first-touch must be the OLDEST commit (A), not the newest (M); '
          'dropping --reverse records M and fails this assertion',
    );
  });

  test(
    'a non-zero git log does not feed truncated stdout into the touched set',
    () {
      final feature = _miniFeature(
        ws,
        'mini-partial',
        spec: '- [ ] AC-1: partial stdout\n',
        rows: [
          [
            'A10',
            'partial stdout must not count',
            'AC-1',
            'example',
            'DONE',
            'test/fixtures/mini-partial/foo_test.dart',
          ],
        ],
        cycleIds: ['A10'],
      );
      final fake = _gitFake(
        // git failed (exit 128) but printed a partial line naming the test.
        nameStatus: 'M\ttest/fixtures/mini-partial/foo_test.dart\n',
        nameStatusExit: 128,
      );
      final r = runAudit(
        repoRoot: ws.path,
        featureDir: feature.path,
        modifiers: (quick: true, deep: false, branch: false, noTasks: false),
        verifiedAtOverride: 'deadbeef',
        writeReport: false,
        writeTasks: false,
        processManager: fake,
      );
      // Unfixed: the partial stdout is parsed, foo_test.dart counts as touched
      // and the evidence is PROVEN. The fix surfaces the non-zero exit as empty
      // data, so the evidence is only LIKELY.
      expect(r.evidence['A10'], Evidence.likely);
    },
  );

  test('a multi-ID trace cell counts each criterion it names', () {
    final feature = _miniFeature(
      ws,
      'mini-multi',
      spec: '- [ ] AC-1: one\n- [ ] AC-2: two\n',
      rows: [
        [
          'B1',
          'both criteria',
          'AC-1, AC-2',
          'example',
          'DONE',
          'test/fixtures/mini-multi/a1.dart',
        ],
      ],
      cycleIds: ['B1'],
    );
    final r = runAudit(
      repoRoot: ws.path,
      featureDir: feature.path,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: false,
    );
    // Unfixed: the combined cell "AC-1, AC-2" is not itself a real id, so
    // nothing is covered. The fix splits the cell on ',' and counts both.
    expect(r.criteriaTotal, 2);
    expect(r.criteriaCovered, 2);
  });

  test('repeated writeTasks calls keep exactly one remediation section', () {
    final feature = _miniFeature(
      ws,
      'mini-remediate',
      spec: '- [ ] AC-1: remediate\n',
      rows: [
        [
          'C1',
          'needs remediation',
          'AC-1',
          'example',
          'DONE',
          'test/fixtures/mini-remediate/c1_test.dart',
        ],
      ],
      cycleIds: [], // no red cycle -> a HIGH finding on every run
    );
    void runOnce() => runAudit(
      repoRoot: ws.path,
      featureDir: feature.path,
      modifiers: (quick: true, deep: false, branch: false, noTasks: false),
      verifiedAtOverride: 'deadbeef',
      writeReport: false,
      writeTasks: true,
    );
    runOnce(); // first write
    runOnce(); // second write: must replace, not append
    final tasks = File(p.join(feature.path, 'tasks.md')).readAsStringSync();
    expect(
      tasks.split('## TDD remediation').length - 1,
      1,
      reason: 'repeated writeTasks must replace, not duplicate, the section',
    );
    expect(tasks, contains('Remediate finding 1'));
  });

  test(
    'a pre-duplicated tasks.md is healed to a single remediation section',
    () {
      // Seeds the exact bug this PR fixes: the old appending code left TWO
      // remediation sections in tasks.md. The strip must remove every one and
      // the append must leave exactly one fresh section.
      final feature = _miniFeature(
        ws,
        'mini-dup-remediate',
        spec: '- [ ] AC-1: dup remediate\n',
        rows: [
          [
            'C2',
            'needs remediation',
            'AC-1',
            'example',
            'DONE',
            'test/fixtures/mini-dup-remediate/c2_test.dart',
          ],
        ],
        cycleIds: [], // no red cycle -> findings on every run, so a fresh block is written
      );
      File(p.join(feature.path, 'tasks.md')).writeAsStringSync(
        '# Tasks: mini-dup-remediate\n'
        '- [X] C2 needs remediation\n'
        '\n'
        '## TDD remediation\n'
        'Remediate finding 1 (stale)\n'
        '- stale item one\n'
        '\n'
        '## TDD remediation\n'
        'Remediate finding 2 (stale)\n'
        '- stale item two\n',
      );
      runAudit(
        repoRoot: ws.path,
        featureDir: feature.path,
        modifiers: (quick: true, deep: false, branch: false, noTasks: false),
        verifiedAtOverride: 'deadbeef',
        writeReport: false,
        writeTasks: true,
      );
      final tasks = File(p.join(feature.path, 'tasks.md')).readAsStringSync();
      expect(
        tasks.split('## TDD remediation').length - 1,
        1,
        reason:
            'a pre-duplicated tasks.md must be healed to exactly one section',
      );
      expect(tasks, contains('Remediate finding 1')); // the fresh block
      expect(tasks, isNot(contains('stale item one')));
      expect(tasks, isNot(contains('stale item two')));
    },
  );

  group('branch audit', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('zfa-branch-audit-');
      _git(repo, ['init', '-q', '-b', 'main']);
      _git(repo, ['config', 'user.email', 'test@example.com']);
      _git(repo, ['config', 'user.name', 'Test']);
      _write(repo, 'README.md', '# fixture\n');
      _commit(repo, 'chore: init');
    });

    tearDown(() {
      if (repo.existsSync()) repo.deleteSync(recursive: true);
    });

    test(
      'a test that landed before its behaviour is TEST_FIRST and passes',
      () {
        _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
        final testSha = _commit(repo, 'test: pin foo');
        _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
        final libSha = _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.passed, isTrue);
        expect(audit.verdict, Verdict.pass);
        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'lib/foo.dart');
        expect(file.test, 'test/foo_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
        expect(file.sourceCommit, libSha);
        expect(
          audit.evidenceLine,
          'zfa tdd verify --branch: PASS (1/1 lib file(s) test-first, '
          'base ${audit.base}, head ${audit.head})',
        );
      },
    );

    test('a behaviour that landed before its test is TEST_AFTER and names '
        'the file and commit order', () {
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      final libSha = _commit(repo, 'feat: foo');
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      final testSha = _commit(repo, 'test: pin foo');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

      expect(audit.passed, isFalse);
      expect(audit.verdict, Verdict.fail);
      final file = audit.files.single;
      expect(file.source, 'lib/foo.dart');
      expect(file.evidence, BranchEvidence.testAfter);
      expect(file.sourceCommit, libSha);
      expect(file.testCommit, testSha);
      expect(file.detail, contains(libSha));
      expect(file.detail, contains(testSha));
      expect(
        file.detail.indexOf(libSha),
        lessThan(file.detail.indexOf(testSha)),
        reason: 'the detail must name the behaviour commit before the test',
      );
      expect(
        audit.evidenceLine,
        'zfa tdd verify --branch: FAIL (0/1 lib file(s) test-first, '
        'base ${audit.base}, head ${audit.head})',
      );
    });

    test('test and behaviour in one commit is SAME_COMMIT, a gap not a '
        'failure', () {
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'feat: foo with its test');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.passed, isTrue);
      expect(audit.verdict, Verdict.passWithGaps);
      expect(audit.files.single.evidence, BranchEvidence.sameCommit);
    });

    test('a behaviour with no paired test is NO_TEST and fails', () {
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.passed, isFalse);
      final file = audit.files.single;
      expect(file.evidence, BranchEvidence.noTest);
      expect(file.test, 'test/foo_test.dart');
    });

    test('generated parts are not behaviour changes', () {
      _write(repo, 'lib/foo.g.dart', '// generated\n');
      _commit(repo, 'chore: regenerate');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.files, isEmpty);
      expect(audit.passed, isTrue);
    });

    test('a regenerated generated source with an untouched generated test is '
        'exempt, not EXISTING_TEST', () {
      const header = '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n';
      _write(
        repo,
        'lib/src/domain/usecases/apply_registry.dart',
        '${header}class ApplyRegistry {}\n',
      );
      _write(
        repo,
        'test/domain/usecases/apply_registry_test.dart',
        '${header}void main() { expect(1, 1); }\n',
      );
      _commit(repo, 'feat: generated use case');
      _write(
        repo,
        'lib/src/domain/usecases/apply_registry.dart',
        '${header}class ApplyRegistry { int version = 2; }\n',
      );
      _commit(repo, 'chore: regenerate');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.files, isEmpty);
      expect(audit.passed, isTrue);
      expect(audit.verdict, Verdict.pass);
    });

    test('a hand-written source is still graded beside an exempt generated '
        'one', () {
      const header = '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n';
      _write(
        repo,
        'lib/src/domain/usecases/apply_registry.dart',
        '${header}class ApplyRegistry {}\n',
      );
      _write(repo, 'lib/src/domain/entities/order.dart', 'class Order {}\n');
      _commit(repo, 'feat: registry + order');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.passed, isFalse);
      final file = audit.files.single;
      expect(file.source, 'lib/src/domain/entities/order.dart');
      expect(file.evidence, BranchEvidence.noTest);
    });

    test('the generated marker only exempts from the file header', () {
      _write(
        repo,
        'lib/foo.dart',
        'int foo() => 1;\n// GENERATED BY zuraffa_codegen\n',
      );
      _commit(repo, 'feat: foo');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.files, hasLength(1));
      expect(audit.files.single.evidence, BranchEvidence.noTest);
    });

    test('a bare GENERATED header does not exempt a source', () {
      _write(repo, 'lib/foo.dart', '// GENERATED\nint foo() => 1;\n');
      _commit(repo, 'feat: foo');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.files, hasLength(1));
      expect(audit.files.single.evidence, BranchEvidence.noTest);
    });

    group('issue 2046: a deleted or unasserted test cannot earn testFirst', () {
      late Directory repo;
      late String initSha;

      setUp(() {
        repo = Directory.systemTemp.createTempSync('zfa-branch-gate-');
        _git(repo, ['init', '-q', '-b', 'main']);
        _git(repo, ['config', 'user.email', 'test@example.com']);
        _git(repo, ['config', 'user.name', 'Test']);
        _write(repo, 'README.md', '# fixture\n');
        initSha = _commit(repo, 'chore: init');
      });

      tearDown(() {
        if (repo.existsSync()) repo.deleteSync(recursive: true);
      });

      test(
        'a deleted test commit (D) cannot grant BranchEvidence.testFirst',
        () {
          _write(repo, 'test/a_test.dart', 'void main() { expect(1, 1); }\n');
          final pinSha = _commit(repo, 'test: pin a');
          _git(repo, ['rm', '-q', 'test/a_test.dart']);
          _commit(repo, 'test: remove a');
          _write(repo, 'lib/src/a.dart', 'int a() => 1;\n');
          _commit(repo, 'feat: a');

          final audit = runBranchAudit(repoRoot: repo.path, base: pinSha);

          final file = audit.files.singleWhere(
            (f) => f.source == 'lib/src/a.dart',
          );
          expect(
            file.evidence,
            isNot(BranchEvidence.testFirst),
            reason:
                'a deleted test must not prove the later source was '
                'test-first',
          );
          expect(audit.passed, isFalse);
        },
      );

      test("an empty test('...', () {}) file without assertions fails the "
          'branch audit', () {
        _write(
          repo,
          'test/b_test.dart',
          "void main() { test('todo', () {}); }\n",
        );
        _commit(repo, 'test: stub b');
        _write(repo, 'lib/src/b.dart', 'int b() => 1;\n');
        _commit(repo, 'feat: b');

        final audit = runBranchAudit(repoRoot: repo.path, base: initSha);

        final file = audit.files.singleWhere(
          (f) => f.source == 'lib/src/b.dart',
        );
        expect(
          file.evidence,
          isNot(BranchEvidence.testFirst),
          reason: 'a stub test with no assertions is not a proof',
        );
        expect(
          audit.passed,
          isFalse,
          reason: 'an unasserted paired test must fail the branch audit',
        );
      });

      test(
        '// NOT GENERATED BY zuraffa_codegen does not skip the branch audit',
        () {
          _write(
            repo,
            'lib/src/c.dart',
            '// NOT GENERATED BY zuraffa_codegen\nint c() => 1;\n',
          );
          _commit(repo, 'feat: c');

          final audit = runBranchAudit(repoRoot: repo.path, base: initSha);

          expect(audit.files, hasLength(1));
          expect(audit.files.single.source, 'lib/src/c.dart');
          expect(audit.files.single.evidence, BranchEvidence.noTest);
          expect(audit.passed, isFalse);
        },
      );

      test('a renamed lib source is audited under its new path '
          '(renames must not fall through the status gate)', () {
        _write(repo, 'lib/src/a.dart', 'int a() => 1;\n');
        _write(repo, 'test/a_test.dart', 'void main() { expect(a(), 1); }\n');
        final pinSha = _commit(repo, 'feat: pin a');
        _git(repo, ['mv', 'lib/src/a.dart', 'lib/src/z.dart']);
        _git(repo, ['mv', 'test/a_test.dart', 'test/z_test.dart']);
        _commit(repo, 'refactor: rename a to z');

        final audit = runBranchAudit(repoRoot: repo.path, base: pinSha);

        final renamed = audit.files.where((f) => f.source == 'lib/src/z.dart');
        expect(
          renamed,
          hasLength(1),
          reason: 'a rename must still produce a row for the new path',
        );
        expect(
          renamed.single.evidence,
          BranchEvidence.sameCommit,
          reason: 'the source and its test rename in one commit',
        );
        expect(audit.passed, isTrue);
      });
    });

    test('a source change with a pre-existing, untouched test is '
        'EXISTING_TEST and blocks', () {
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pin foo');
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      final libSha = _commit(repo, 'feat: foo');

      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

      expect(audit.passed, isFalse);
      expect(audit.verdict, Verdict.fail);
      final file = audit.files.single;
      expect(file.evidence, BranchEvidence.existingTest);
      expect(file.testCommit, isNull);
      expect(file.sourceCommit, libSha);
      expect(file.detail, contains('untouched'));
      expect(
        audit.evidenceLine,
        'zfa tdd verify --branch: FAIL (0/1 lib file(s) test-first, '
        'base ${audit.base}, head ${audit.head})',
      );
    });

    test('a subdirectory is resolved to the repository root', () {
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pin foo');
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');
      final sub = Directory(p.join(repo.path, 'lib'))
        ..createSync(recursive: true);

      final audit = runBranchAudit(repoRoot: sub.path, base: 'HEAD~2');

      expect(audit.files, hasLength(1));
      expect(audit.files.single.source, 'lib/foo.dart');
      expect(audit.files.single.evidence, BranchEvidence.testFirst);
    });

    test('a monorepo package audits its own lib/, not only the repo-root '
        'lib/', () {
      _write(repo, 'packages/zik_zak_v8/pubspec.yaml', 'name: zik_zak_v8\n');
      _commit(repo, 'chore: package scaffold');
      _write(
        repo,
        'packages/zik_zak_v8/test/foo_test.dart',
        'void main() { expect(1, 1); }\n',
      );
      final testSha = _commit(repo, 'test: pin foo');
      _write(repo, 'packages/zik_zak_v8/lib/foo.dart', 'int foo() => 1;\n');
      final libSha = _commit(repo, 'feat: foo');

      final audit = runBranchAudit(
        repoRoot: p.join(repo.path, 'packages/zik_zak_v8'),
        base: 'HEAD~2',
      );

      expect(audit.files, hasLength(1));
      final file = audit.files.single;
      expect(file.source, 'packages/zik_zak_v8/lib/foo.dart');
      expect(file.test, 'packages/zik_zak_v8/test/foo_test.dart');
      expect(file.evidence, BranchEvidence.testFirst);
      expect(file.testCommit, testSha);
      expect(file.sourceCommit, libSha);
    });

    test('a monorepo package audits from a subdirectory by walking up to its '
        'pubspec', () {
      _write(repo, 'packages/zik_zak_v8/pubspec.yaml', 'name: zik_zak_v8\n');
      _write(repo, 'packages/zik_zak_v8/lib/src/.keep', '');
      _commit(repo, 'chore: package scaffold');
      _write(
        repo,
        'packages/zik_zak_v8/test/foo_test.dart',
        'void main() { expect(1, 1); }\n',
      );
      _commit(repo, 'test: pin foo');
      _write(repo, 'packages/zik_zak_v8/lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');

      for (final sub in ['lib', 'lib/src', 'lib/.']) {
        final audit = runBranchAudit(
          repoRoot: p.join(repo.path, 'packages/zik_zak_v8', sub),
          base: 'HEAD~2',
        );

        expect(audit.files, hasLength(1), reason: sub);
        expect(
          audit.files.single.source,
          'packages/zik_zak_v8/lib/foo.dart',
          reason: sub,
        );
        expect(
          audit.files.single.test,
          'packages/zik_zak_v8/test/foo_test.dart',
          reason: sub,
        );
        expect(
          audit.files.single.evidence,
          BranchEvidence.testFirst,
          reason: sub,
        );
      }
    });

    test('a monorepo package ignores a sibling package lib/ change', () {
      _write(repo, 'packages/a/pubspec.yaml', 'name: a\n');
      _write(repo, 'packages/b/pubspec.yaml', 'name: b\n');
      _commit(repo, 'chore: packages');
      _write(repo, 'packages/b/lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: b foo');

      final audit = runBranchAudit(
        repoRoot: p.join(repo.path, 'packages/a'),
        base: 'HEAD~1',
      );

      expect(audit.files, isEmpty);
      expect(audit.passed, isTrue);
    });

    test('a directory that is not a git repository is a misuse error, never '
        'an empty pass', () {
      final plain = Directory.systemTemp.createTempSync('zfa-not-a-repo-');
      addTearDown(() => plain.deleteSync(recursive: true));

      expect(
        () => runBranchAudit(repoRoot: plain.path, base: 'HEAD'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('a fallback that finds no base ref is a misuse error, never an '
        'empty pass', () {
      _git(repo, ['branch', '-m', 'main', 'trunk']);

      expect(
        () => runBranchAudit(repoRoot: repo.path),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('an unresolvable base is reported, never a silent empty pass', () {
      expect(
        () => runBranchAudit(repoRoot: repo.path, base: 'no-such-ref'),
        throwsA(isA<Exception>()),
      );
    });

    group('test-after waiver', () {
      test('a recorded exact-path waiver accepts a TEST_AFTER row and stays '
          'visible in the verdict', () {
        _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');
        _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
        _commit(repo, 'test: pin foo');
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          '# accepted test-after\n'
              'lib/foo.dart  behaviour-preserving move; the red test '
              'follows in #1234\n',
        );
        _commit(repo, 'chore: record waiver');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~3');

        expect(audit.passed, isTrue);
        expect(audit.verdict, Verdict.passWithGaps);
        final file = audit.files.single;
        expect(file.evidence, BranchEvidence.testAfter);
        expect(file.waived, isTrue);
        expect(file.waiverReason, contains('behaviour-preserving'));
        expect(file.detail, contains('waived'));
        expect(file.detail, contains('behaviour-preserving'));
        expect(
          audit.evidenceLine,
          contains('1 waived'),
          reason: 'a waiver must be visible in the verdict, never silent',
        );
      });

      test('a glob waiver records every matching row', () {
        _write(repo, 'lib/src/legacy/a.dart', 'int a() => 1;\n');
        _write(repo, 'lib/src/legacy/b.dart', 'int b() => 1;\n');
        _commit(repo, 'feat: legacy pair');
        _write(
          repo,
          'test/src/legacy/a_test.dart',
          'void main() { expect(1, 1); }\n',
        );
        _write(
          repo,
          'test/src/legacy/b_test.dart',
          'void main() { expect(1, 1); }\n',
        );
        _commit(repo, 'test: legacy pair');
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          'lib/src/legacy/*.dart  accepted: the tests landed in the '
              'follow-up\n',
        );
        _commit(repo, 'chore: record waiver');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~3');

        expect(audit.files, hasLength(2));
        expect(audit.files.every((f) => f.waived), isTrue);
        expect(audit.passed, isTrue);
      });

      test('a waiver accepts NO_TEST and EXISTING_TEST rows too', () {
        _write(repo, 'test/existing_test.dart', 'void main() {}\n');
        final base = _commit(repo, 'test: pre-existing pair');
        _write(repo, 'lib/untested.dart', 'int u() => 1;\n');
        _write(repo, 'lib/existing.dart', 'int e() => 1;\n');
        _commit(repo, 'feat: two rows');
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          'lib/untested.dart  accepted\n'
              'lib/existing.dart  accepted\n',
        );
        _commit(repo, 'chore: record waivers');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        expect(
          audit.files.map((f) => f.evidence),
          unorderedEquals([BranchEvidence.noTest, BranchEvidence.existingTest]),
        );
        expect(audit.files.every((f) => f.waived), isTrue);
        expect(audit.passed, isTrue);
      });

      test('an unrecorded red row still fails the branch', () {
        _write(repo, 'lib/a.dart', 'int a() => 1;\n');
        _write(repo, 'lib/b.dart', 'int b() => 1;\n');
        _commit(repo, 'feat: pair');
        _write(repo, 'test/a_test.dart', 'void main() { expect(1, 1); }\n');
        _write(repo, 'test/b_test.dart', 'void main() { expect(1, 1); }\n');
        _commit(repo, 'test: pair');
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          'lib/a.dart  accepted test-after\n',
        );
        _commit(repo, 'chore: record waiver');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~3');

        expect(audit.passed, isFalse);
        expect(audit.verdict, Verdict.fail);
        expect(
          audit.files.singleWhere((f) => f.source == 'lib/a.dart').waived,
          isTrue,
        );
        expect(
          audit.files.singleWhere((f) => f.source == 'lib/b.dart').waived,
          isFalse,
        );
      });

      test('a waiver entry with no reason is a misuse error, never a silent '
          'waive', () {
        _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');
        _write(repo, '.zfa/tdd-waiver.txt', 'lib/foo.dart\n');
        _commit(repo, 'chore: record waiver');

        expect(
          () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~2'),
          throwsA(isA<ZfaMisuseError>()),
        );
      });

      test('a waiver entry with an invalid glob is a misuse error naming '
          'its file and line', () {
        _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          '# accepted\n'
              'lib/[abc  accepted\n',
        );
        _commit(repo, 'chore: record waiver');

        expect(
          () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~2'),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (e) => e.message,
                  'message',
                  contains('.zfa/tdd-waiver.txt:2'),
                )
                .having((e) => e.message, 'message', contains('invalid glob')),
          ),
        );
      });

      test('a crashed audit is never waived', () {
        _write(repo, '.zfa/tdd-waiver.txt', 'lib/foo.dart  accepted\n');
        _commit(repo, 'chore: record waiver');

        expect(
          () => runBranchAudit(repoRoot: repo.path, base: 'no-such-ref'),
          throwsA(isA<ZfaMisuseError>()),
        );
      });

      test('a non-git directory is never waived by a waiver file', () {
        final plain = Directory.systemTemp.createTempSync('zfa-not-a-repo-');
        addTearDown(() => plain.deleteSync(recursive: true));
        File(p.join(plain.path, '.zfa/tdd-waiver.txt'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('lib/foo.dart  accepted\n');

        expect(
          () => runBranchAudit(repoRoot: plain.path, base: 'HEAD'),
          throwsA(isA<ZfaMisuseError>()),
        );
      });
    });

    group('non-mirror test layouts', () {
      test(
        'a flat feature suite resolves the test that imports the source',
        () {
          _write(repo, 'pubspec.yaml', 'name: app\n');
          _write(
            repo,
            'test/features/checkout/checkout_test.dart',
            "import 'package:app/src/checkout/checkout_service.dart';\n"
                '\n'
                'void main() { expect(1, 1); }\n',
          );
          final testSha = _commit(repo, 'test: checkout');
          _write(
            repo,
            'lib/src/checkout/checkout_service.dart',
            'int checkout() => 1;\n',
          );
          final libSha = _commit(repo, 'feat: checkout');

          final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

          expect(audit.files, hasLength(1));
          final file = audit.files.single;
          expect(file.test, 'test/features/checkout/checkout_test.dart');
          expect(file.evidence, BranchEvidence.testFirst);
          expect(file.testCommit, testSha);
          expect(file.sourceCommit, libSha);
          expect(audit.verdict, Verdict.pass);
        },
      );

      test('a flat suite that imports the barrel resolves the exported '
          'source', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/app.dart', "export 'src/listing/listing.dart';\n");
        _commit(repo, 'chore: barrel');
        _write(
          repo,
          'test/listing_test.dart',
          "import 'package:app/app.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: listing');
        _write(repo, 'lib/src/listing/listing.dart', 'int listing() => 1;\n');
        _commit(repo, 'feat: listing');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'lib/src/listing/listing.dart');
        expect(file.test, 'test/listing_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
      });

      test('a monorepo package resolves a flat suite by its package '
          'import', () {
        _write(repo, 'packages/shop/pubspec.yaml', 'name: shop\n');
        _commit(repo, 'chore: package scaffold');
        _write(
          repo,
          'packages/shop/test/features/cart_test.dart',
          "import 'package:shop/src/cart/cart.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: cart');
        _write(
          repo,
          'packages/shop/lib/src/cart/cart.dart',
          'int cart() => 1;\n',
        );
        _commit(repo, 'feat: cart');

        final audit = runBranchAudit(
          repoRoot: p.join(repo.path, 'packages/shop'),
          base: 'HEAD~2',
        );

        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'packages/shop/lib/src/cart/cart.dart');
        expect(file.test, 'packages/shop/test/features/cart_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
      });

      test('a relative import from a flat suite resolves the source', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(
          repo,
          'test/features/deep/foo_test.dart',
          "import '../../../lib/src/foo.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        _commit(repo, 'test: foo');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.files.single.evidence, BranchEvidence.testFirst);
      });

      test('a flat suite that landed after its behaviour keeps TEST_AFTER', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        final libSha = _commit(repo, 'feat: foo');
        _write(
          repo,
          'test/features/foo_test.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        final file = audit.files.single;
        expect(file.evidence, BranchEvidence.testAfter);
        expect(file.sourceCommit, libSha);
        expect(file.testCommit, testSha);
        expect(file.detail, contains(libSha));
        expect(file.detail, contains(testSha));
      });

      test('a flat suite in the same commit keeps SAME_COMMIT', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _write(
          repo,
          'test/features/foo_test.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        _commit(repo, 'feat: foo with its test');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

        expect(audit.files.single.evidence, BranchEvidence.sameCommit);
      });

      test(
        'a pre-existing untouched flat suite is EXISTING_TEST and blocks',
        () {
          _write(repo, 'pubspec.yaml', 'name: app\n');
          _write(
            repo,
            'test/features/foo_test.dart',
            "import 'package:app/src/foo.dart';\n"
                '\n'
                'void main() { expect(1, 1); }\n',
          );
          _commit(repo, 'test: foo');
          _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
          _commit(repo, 'feat: foo');

          final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

          expect(audit.files.single.evidence, BranchEvidence.existingTest);
          expect(audit.passed, isFalse);
        },
      );

      test('a flat suite importing an unrelated source does not cover', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/other.dart', 'int other() => 1;\n');
        _write(
          repo,
          'test/other_test.dart',
          "import 'package:app/src/other.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        _commit(repo, 'test: other with its source');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');

        final file = audit.files.single;
        expect(file.source, 'lib/src/foo.dart');
        expect(file.evidence, BranchEvidence.noTest);
        expect(file.test, 'test/foo_test.dart');
      });

      test('a part is covered by a flat suite importing its owner', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/owner.dart', 'int owner() => 1;\n');
        _commit(repo, 'chore: owner');
        _write(
          repo,
          'test/features/owner_test.dart',
          "import 'package:app/src/owner.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: owner');
        _write(
          repo,
          'lib/src/owner_part.dart',
          "part of 'owner.dart';\n"
              '\n'
              'int ownerPart() => 2;\n',
        );
        _commit(repo, 'feat: owner part');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'lib/src/owner_part.dart');
        expect(file.test, 'test/features/owner_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
      });

      test('a flat suite reaches the source through a shared harness', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(
          repo,
          'test/harness.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void harness() {}\n',
        );
        _commit(repo, 'test: harness');
        _write(
          repo,
          'test/features/foo_test.dart',
          "import '../harness.dart';\n"
              '\n'
              'void main() { harness(); }\n',
        );
        final testSha = _commit(repo, 'test: foo via harness');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~3');

        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'lib/src/foo.dart');
        expect(file.test, 'test/features/foo_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
      });

      test('the earliest touched resolved test decides the evidence', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(
          repo,
          'test/features/first_test.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final firstSha = _commit(repo, 'test: first');
        _write(
          repo,
          'test/features/second_test.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void main() { expect(2, 2); }\n',
        );
        _commit(repo, 'test: second');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~3');

        final file = audit.files.single;
        expect(file.test, 'test/features/first_test.dart');
        expect(file.testCommit, firstSha);
        expect(file.evidence, BranchEvidence.testFirst);
      });

      test('the resolved order is the sorted test-file order, not index '
          'insertion order', () {
        // Neither covering test lands after base, so the chosen test is the
        // first existing one in resolved order; a scrambled index would pick
        // zzz instead of mmm.
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _write(
          repo,
          'test/mmm_test.dart',
          "import 'package:app/src/foo.dart';\n"
              'void main() { expect(1, 1); }\n',
        );
        _write(
          repo,
          'test/zzz_test.dart',
          "import 'package:app/src/foo.dart';\n"
              'void main() { expect(2, 2); }\n',
        );
        final base = _commit(repo, 'chore: foo and its covering tests');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 3;\n');
        _commit(repo, 'feat: change foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        final file = audit.files.singleWhere(
          (f) => f.source == 'lib/src/foo.dart',
        );

        // resolved order is [mirror (absent), test/mmm_test.dart,
        // test/zzz_test.dart]; no covering test landed after base, so the
        // pick is the first in that order — testFiles sorted order.
        expect(file.test, 'test/mmm_test.dart');
      });

      test('a part with no mirror is covered by its owner suites in sorted '
          'order', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/owner.dart', 'int owner() => 1;\n');
        _write(
          repo,
          'test/zzz_owner_test.dart',
          "import 'package:app/src/owner.dart';\n"
              'void main() { expect(1, 1); }\n',
        );
        _write(
          repo,
          'test/aaa_owner_test.dart',
          "import 'package:app/src/owner.dart';\n"
              'void main() { expect(2, 2); }\n',
        );
        final base = _commit(repo, 'chore: owner and its suites');
        _write(
          repo,
          'lib/src/owner_part.dart',
          "part of 'owner.dart';\n"
              '\n'
              'int ownerPart() => 2;\n',
        );
        _commit(repo, 'feat: owner part');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        final file = audit.files.singleWhere(
          (f) => f.source == 'lib/src/owner_part.dart',
        );

        // The part has no mirror; both suites reach it through the owner. No
        // suite landed after base, so the pick is the first covering test in
        // sorted order — aaa, not zzz — and not the missing mirror.
        expect(file.test, 'test/aaa_owner_test.dart');
      });

      test('an umbrella barrel does not cover a part, but a single-export '
          'facade does', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/owner.dart', 'int owner() => 1;\n');
        _write(repo, 'lib/src/other.dart', 'int other() => 1;\n');
        _write(repo, 'lib/src/facade_owner.dart', 'int facadeOwner() => 1;\n');
        _write(
          repo,
          'lib/umbrella.dart',
          "export 'src/owner.dart';\n"
              "export 'src/other.dart';\n",
        );
        _write(repo, 'lib/facade.dart', "export 'src/facade_owner.dart';\n");
        final base = _commit(repo, 'chore: sources, umbrella and facade');
        _write(
          repo,
          'test/umbrella_test.dart',
          "import 'package:app/umbrella.dart';\n"
              'void main() { expect(1, 1); }\n',
        );
        _write(
          repo,
          'test/facade_test.dart',
          "import 'package:app/facade.dart';\n"
              'void main() { expect(2, 2); }\n',
        );
        _commit(repo, 'test: barrels');
        _write(
          repo,
          'lib/src/owner_part.dart',
          "part of 'owner.dart';\n"
              '\n'
              'int ownerPart() => 2;\n',
        );
        _write(
          repo,
          'lib/src/facade_part.dart',
          "part of 'facade_owner.dart';\n"
              '\n'
              'int facadePart() => 3;\n',
        );
        _commit(repo, 'feat: parts');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        final part = audit.files.singleWhere(
          (f) => f.source == 'lib/src/owner_part.dart',
        );
        final facadePart = audit.files.singleWhere(
          (f) => f.source == 'lib/src/facade_part.dart',
        );

        // Two-export umbrella: its exports are not traversed, so its part has
        // no covering test. Single-export facade: traversed, so its part is
        // covered by the facade suite — the sibling distinction survives.
        expect(part.evidence, BranchEvidence.noTest);
        expect(facadePart.evidence, BranchEvidence.testFirst);
        expect(facadePart.test, 'test/facade_test.dart');
      });

      test('the mirror is the first resolved candidate and wins the '
          'untouched degenerate pick', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _write(
          repo,
          'test/src/foo_test.dart',
          "import 'package:app/src/foo.dart';\n"
              'void main() { expect(1, 1); }\n',
        );
        _write(
          repo,
          'test/zzz_test.dart',
          "import 'package:app/src/foo.dart';\n"
              'void main() { expect(2, 2); }\n',
        );
        final base = _commit(
          repo,
          'chore: foo with its mirror and a second suite',
        );
        _write(repo, 'lib/src/foo.dart', 'int foo() => 3;\n');
        _commit(repo, 'feat: change foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        final file = audit.files.singleWhere(
          (f) => f.source == 'lib/src/foo.dart',
        );

        // resolved order = [mirror, test/zzz_test.dart]; neither test landed
        // after base, so the pick is the mirror — first in resolved order.
        expect(file.test, 'test/src/foo_test.dart');
      });
    });

    group('flutter test layouts', () {
      test('a widget suite under test_flutter/ pairs a Flutter-bound source '
          'test-first', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(
          repo,
          'test_flutter/output_widget_test.dart',
          "import 'package:app/src/presentation/output/output_widget.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: output widget');
        _write(
          repo,
          'lib/src/presentation/output/output_widget.dart',
          "import 'package:flutter/widgets.dart';\n"
              '\n'
              'class OutputWidget extends StatelessWidget {\n'
              '  int build() => 1;\n'
              '}\n',
        );
        final libSha = _commit(repo, 'feat: output widget');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.files, hasLength(1));
        final file = audit.files.single;
        expect(file.source, 'lib/src/presentation/output/output_widget.dart');
        expect(file.test, 'test_flutter/output_widget_test.dart');
        expect(file.evidence, BranchEvidence.testFirst);
        expect(file.testCommit, testSha);
        expect(file.sourceCommit, libSha);
        expect(audit.verdict, Verdict.pass);
      });

      test('a test_flutter/ suite that landed after its behaviour is '
          'TEST_AFTER', () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        final libSha = _commit(repo, 'feat: foo');
        _write(
          repo,
          'test_flutter/foo_test.dart',
          "import 'package:app/src/foo.dart';\n"
              '\n'
              'void main() { expect(1, 1); }\n',
        );
        final testSha = _commit(repo, 'test: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~2');

        expect(audit.passed, isFalse);
        final file = audit.files.single;
        expect(file.test, 'test_flutter/foo_test.dart');
        expect(file.evidence, BranchEvidence.testAfter);
        expect(file.sourceCommit, libSha);
        expect(file.testCommit, testSha);
      });

      test(
        'a monorepo package resolves test_flutter/ under its own prefix',
        () {
          _write(repo, 'packages/app/pubspec.yaml', 'name: app\n');
          _commit(repo, 'chore: package scaffold');
          _write(
            repo,
            'packages/app/test_flutter/foo_test.dart',
            "import 'package:app/src/foo.dart';\n"
                '\n'
                'void main() { expect(1, 1); }\n',
          );
          final testSha = _commit(repo, 'test: foo');
          _write(repo, 'packages/app/lib/src/foo.dart', 'int foo() => 1;\n');
          _commit(repo, 'feat: foo');

          final audit = runBranchAudit(
            repoRoot: p.join(repo.path, 'packages/app'),
            base: 'HEAD~2',
          );

          expect(audit.files, hasLength(1));
          final file = audit.files.single;
          expect(file.source, 'packages/app/lib/src/foo.dart');
          expect(file.test, 'packages/app/test_flutter/foo_test.dart');
          expect(file.evidence, BranchEvidence.testFirst);
          expect(file.testCommit, testSha);
        },
      );
    });
  });

  group('barrel fan-out and waivers', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('zfa-barrel-');
      _git(repo, ['init', '-q', '-b', 'main']);
      _git(repo, ['config', 'user.email', 'test@example.com']);
      _git(repo, ['config', 'user.name', 'Test']);
      _write(repo, 'README.md', '# fixture\n');
      _commit(repo, 'chore: init');
    });

    tearDown(() {
      if (repo.existsSync()) repo.deleteSync(recursive: true);
    });

    test('a test importing only an umbrella barrel does not cover an unrelated lib file', () {
      _write(repo, 'pubspec.yaml', 'name: app\n');
      _write(
        repo,
        'lib/umbrella.dart',
        "export 'src/a.dart';\nexport 'src/unrelated.dart';\n",
      );
      _write(repo, 'lib/src/a.dart', 'int a() => 1;\n');
      final base = _commit(repo, 'chore: scaffold umbrella');
      _write(
        repo,
        'test/umbrella_test.dart',
        "import 'package:app/umbrella.dart';\n"
            'void main() { expect(1, 1); }\n',
      );
      _commit(repo, 'test: umbrella barrel');
      _write(repo, 'lib/src/unrelated.dart', 'int unrelated() => 1;\n');
      _commit(repo, 'feat: unrelated source');

      final audit = runBranchAudit(repoRoot: repo.path, base: base);
      final unrelated = audit.files.singleWhere(
        (f) => f.source == 'lib/src/unrelated.dart',
      );
      // Unfixed: the umbrella barrel's exports cover unrelated.dart for the
      // barrel test, so it reads TEST_FIRST. The fix refuses to follow a
      // re-export barrel that re-exports more than one file, so the unrelated
      // source has no covering test and the branch fails.
      expect(unrelated.evidence, isNot(BranchEvidence.testFirst));
      expect(unrelated.evidence, BranchEvidence.noTest);
      expect(audit.passed, isFalse);
    });

    test(
      'an integration_test/ suite is indexed and can prove a source test-first',
      () {
        _write(repo, 'pubspec.yaml', 'name: app\n');
        final base = _commit(repo, 'chore: scaffold');
        _write(
          repo,
          'integration_test/foo_test.dart',
          "import 'package:app/src/foo.dart';\n"
              'void main() { expect(1, 1); }\n',
        );
        _commit(repo, 'test: foo (integration)');
        _write(repo, 'lib/src/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final audit = runBranchAudit(repoRoot: repo.path, base: base);
        expect(audit.files, hasLength(1));
        expect(audit.files.single.source, 'lib/src/foo.dart');
        expect(audit.files.single.test, 'integration_test/foo_test.dart');
        expect(audit.files.single.evidence, BranchEvidence.testFirst);
      },
    );

    test('a bare "*" waiver is rejected as a usage error', () {
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');
      _write(repo, '.zfa/tdd-waiver.txt', '* accepted test-after\n');
      _commit(repo, 'chore: blanket waiver');
      expect(
        () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~2'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('a bare "**" waiver is rejected as a usage error', () {
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');
      _write(repo, '.zfa/tdd-waiver.txt', '** accepted test-after\n');
      _commit(repo, 'chore: blanket waiver');
      expect(
        () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~2'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('issue 2148: commit-scoped waivers (#2148)', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('zfa-2148-');
      _git(repo, ['init', '-q', '-b', 'main']);
      _git(repo, ['config', 'user.email', 'test@example.com']);
      _git(repo, ['config', 'user.name', 'Test']);
      _write(repo, 'README.md', '# fixture\n');
    });

    tearDown(() {
      if (repo.existsSync()) repo.deleteSync(recursive: true);
    });

    /// commit0 is the audited base; lib/a.dart is TEST_AFTER in base..head
    /// (source commit2 before test commit3). [outOfRange] is a commit that is
    /// NOT in base..head, [inRange] one that is.
    ({String base, String outOfRange, String inRange}) shaFixture() {
      final outOfRange = _commit(repo, 'chore: before base');
      _write(repo, 'BASE.txt', 'base\n');
      final base = _commit(repo, 'chore: base');
      _write(repo, 'lib/a.dart', 'int a() => 1;\n');
      final inRange = _commit(repo, 'feat: a');
      _write(repo, 'test/a_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pin a');
      return (base: base, outOfRange: outOfRange, inRange: inRange);
    }

    test('a waiver scoped to a commit inside base..head waives the row', () {
      final f = shaFixture();
      _write(
        repo,
        '.zfa/tdd-waiver.txt',
        'lib/a.dart accepted test-after: scoped to the source commit '
            'commit=${f.inRange}\n',
      );
      final audit = runBranchAudit(repoRoot: repo.path, base: f.base);
      expect(audit.passed, isTrue);
      expect(audit.files.single.waived, isTrue);
    });

    test('a waiver scoped to a commit outside base..head does NOT waive the '
        'row (the permanent-exemption defect)', () {
      final f = shaFixture();
      _write(
        repo,
        '.zfa/tdd-waiver.txt',
        'lib/a.dart accepted test-after: stale scope from a merged commit '
            'commit=${f.outOfRange}\n',
      );
      final audit = runBranchAudit(repoRoot: repo.path, base: f.base);
      // The scoped waiver must not apply outside its range, so the TEST_AFTER
      // row blocks the branch. Unfixed code treated the row as an unscoped
      // waiver and passed this fixture.
      expect(audit.files.single.waived, isFalse);
      expect(audit.passed, isFalse);
      expect(audit.verdict, Verdict.fail);
    });

    test(
      'a malformed commit= token is a misuse error, never a silent waiver',
      () {
        final f = shaFixture();
        _write(
          repo,
          '.zfa/tdd-waiver.txt',
          'lib/a.dart accepted commit=not-a-sha\n',
        );
        expect(
          () => runBranchAudit(repoRoot: repo.path, base: f.base),
          throwsA(isA<ZfaMisuseError>()),
        );
      },
    );

    test('an unscoped waiver still waives (backwards-compatible negative '
        'control)', () {
      final f = shaFixture();
      _write(
        repo,
        '.zfa/tdd-waiver.txt',
        'lib/a.dart accepted test-after: no commit scope\n',
      );
      final audit = runBranchAudit(repoRoot: repo.path, base: f.base);
      expect(audit.passed, isTrue);
      expect(audit.files.single.waived, isTrue);
    });
  });

  group('scripts/tdd_verify_ci.sh PR-body waiver gate (#2148)', () {
    late Directory stubBin;
    late String bodyFile;
    late String script;

    setUp(() {
      script = p.join(Directory.current.path, 'scripts', 'tdd_verify_ci.sh');
      stubBin = Directory.systemTemp.createTempSync('zfa-ci-stubs-');
      bodyFile = p.join(stubBin.path, 'body.md');
      _writeExe(stubBin, 'dart', r'''
#!/usr/bin/env bash
if [ "${STUB_DART_EXIT:-1}" = "0" ]; then
  printf 'zfa tdd verify --branch: PASS (1/1 lib file(s) test-first, base origin/master, head deadbeef)\\n'
  exit 0
fi
printf 'zfa tdd verify --branch: FAIL (0/1 lib file(s) test-first, base origin/master, head deadbeef)\\n'
exit 1
''');
      _writeExe(stubBin, 'gh', r'''
#!/usr/bin/env bash
case "$*" in
  *"pr view"*"--json body"*) cat "$STUB_BODY_FILE" ;;
  *"pr list"*) echo 7 ;;
  *) exit 0 ;;
esac
''');
      _writeExe(stubBin, 'git', r'''
#!/usr/bin/env bash
case "$1" in
  branch) echo "test-branch" ;;
  fetch) exit 0 ;;
  *) exit 0 ;;
esac
''');
    });

    tearDown(() {
      if (stubBin.existsSync()) stubBin.deleteSync(recursive: true);
    });

    Future<int> runGate(String body, {int dartExit = 1}) async {
      File(bodyFile).writeAsStringSync(body);
      final env = <String, String>{
        ...Platform.environment,
        'PATH':
            '${stubBin.path}:${Platform.environment['PATH'] ?? '/usr/bin:/bin'}',
        'GITHUB_BASE_REF': 'master',
        'STUB_BODY_FILE': bodyFile,
        'STUB_DART_EXIT': '$dartExit',
      }..remove('GITHUB_EVENT_PATH');
      final r = await Process.run('bash', [script], environment: env);
      return r.exitCode;
    }

    test(
      'a real, non-fenced waiver line waives a red verdict (control)',
      () async {
        expect(await runGate('test-after waiver: real reason\n'), 0);
      },
    );

    test(
      'a blank-reason waiver line does not waive a red verdict (#2148)',
      () async {
        // Unfixed: the grep honoured the blank line and exited 0.
        expect(await runGate('test-after waiver:\n'), isNot(0));
      },
    );

    test('a waiver line inside a fenced block does not waive a red verdict '
        '(#2148)', () async {
      // Unfixed: the grep honoured the fenced line and exited 0.
      expect(
        await runGate('```\ntest-after waiver: faked reason\n```\n'),
        isNot(0),
      );
    });

    test(
      'a real waiver line beside a fenced one still waives (edge)',
      () async {
        expect(
          await runGate(
            '```\ntest-after waiver: faked\n```\n'
            'test-after waiver: real reason\n',
          ),
          0,
        );
      },
    );

    test('a green verdict passes without any waiver (control)', () async {
      expect(await runGate('no waiver here\n', dartExit: 0), 0);
    });
  });
}

void _copyTree(Directory src, String dest) {
  for (final e in src.listSync(recursive: true)) {
    final rel = p.relative(e.path, from: src.path);
    final target = p.join(dest, rel);
    if (e is Directory) {
      Directory(target).createSync(recursive: true);
    } else if (e is File) {
      File(target)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(e.readAsStringSync());
    }
  }
}

String _git(Directory repo, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: repo.path);
  if (r.exitCode != 0) {
    throw StateError('git ${args.join(' ')} failed: ${r.stderr}');
  }
  return r.stdout as String;
}

String _commit(Directory repo, String message) {
  _git(repo, ['add', '-A']);
  _git(repo, ['commit', '-q', '-m', message]);
  return _git(repo, ['rev-parse', '--short', 'HEAD']).trim();
}

void _write(Directory repo, String path, String body) {
  File(p.join(repo.path, path))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(body);
}

/// A process manager whose git calls report one touched source file and whose
/// mutation command answers [output], so a test can pin how a sweep summary is
/// parsed.
FakeZfaProcessManager _mutationFake(String output) => FakeZfaProcessManager(
  onRun: (executable, arguments, workingDirectory) {
    if (executable == 'git') {
      if (arguments.first == 'log' && arguments.contains('--name-status')) {
        return const ZfaProcessResult(exitCode: 0, stdout: 'M\tlib/a.dart\n');
      }
      if (arguments.first == 'log') {
        return const ZfaProcessResult(
          exitCode: 0,
          stdout: 'abc1234\nabc1233\n',
        );
      }
    }
    if (executable == 'dart') {
      return ZfaProcessResult(exitCode: 0, stdout: output);
    }
    return const ZfaProcessResult(exitCode: 0);
  },
);

/// A minimal feature directory under [ws]/test/fixtures/`<name>` with a spec, a
/// test list, a red cycle per [cycleIds] (none when empty), and a tasks.md.
/// Each row's test path (ws-relative) is created under [ws] with a passing
/// assertion when absent. Returns the feature directory.
Directory _miniFeature(
  Directory ws,
  String name, {
  required String spec,
  required List<List<String>> rows, // [id, text, traces, kind, state, test]
  required List<String> cycleIds,
}) {
  final dir = p.join(ws.path, 'test', 'fixtures', name);
  Directory(dir).createSync(recursive: true);
  Directory(p.join(dir, 'tdd')).createSync(recursive: true);
  File(p.join(dir, 'spec.md'))
      .writeAsStringSync('# Feature: $name\n\n## Acceptance criteria\n\n$spec');
  final list = StringBuffer(
    '# Test List: $name\n\n'
    '| id | behavior | traces | kind | state | test |\n'
    '| --- | --- | --- | --- | --- | --- |\n',
  );
  final tasks = StringBuffer('# Tasks: $name\n');
  for (final r in rows) {
    list.writeln(
      '| ${r[0]} | ${r[1]} | ${r[2]} | ${r[3]} | ${r[4]} | `${r[5]}` |',
    );
    tasks.writeln('- [X] ${r[0]} ${r[1]}');
    final rel = r[5];
    if (rel.isEmpty) continue;
    final file = File(p.join(ws.path, rel));
    if (!file.existsSync()) {
      file
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          "import 'package:test/test.dart';\n"
          "void main() { test('${r[0]}', () { expect(1, 1); }); }\n",
        );
    }
  }
  File(p.join(dir, 'tdd', 'test-list.md')).writeAsStringSync(list.toString());
  File(p.join(dir, 'tasks.md')).writeAsStringSync(tasks.toString());
  final cycles = StringBuffer('# Cycle Log: $name\n\n');
  for (final id in cycleIds) {
    cycles.writeln('## Cycle 1: $id\n\n- red: expected failure\n');
  }
  File(p.join(dir, 'tdd', 'cycle-log.md')).writeAsStringSync(cycles.toString());
  return Directory(dir);
}

/// A [FakeZfaProcessManager] scripted for a non-branch audit: two commits, a
/// `--name-status` stdout with its exit code, and a HEAD sha.
FakeZfaProcessManager _gitFake({
  required String nameStatus,
  int nameStatusExit = 0,
  String commits = 'ccc1111\nbbb2222\n',
}) => FakeZfaProcessManager(
  onRunSync: (executable, arguments, workingDirectory) {
    if (executable == 'git') {
      if (arguments.contains('--name-status')) {
        return ZfaProcessResult(exitCode: nameStatusExit, stdout: nameStatus);
      }
      if (arguments.contains('--format=%h')) {
        return ZfaProcessResult(exitCode: 0, stdout: commits);
      }
      if (arguments.contains('rev-parse')) {
        return const ZfaProcessResult(exitCode: 0, stdout: 'abc1234\n');
      }
    }
    return const ZfaProcessResult(exitCode: 0);
  },
);

/// A [FakeZfaProcessManager] that models COMMIT ORDER for a non-branch audit:
/// `commitsNewestFirst` is a list of per-commit `--name-status` blocks in
/// newest-first order. When the audit passes `--reverse` the blocks are emitted
/// oldest-first, like real git; otherwise newest-first, like unfixed git. This
/// lets a test observe which commit a touched path was FIRST seen in.
FakeZfaProcessManager _gitFakeOrdered({
  required List<String> commitsNewestFirst,
  List<String> commitShas = const ['ccc1111', 'bbb2222'],
}) => FakeZfaProcessManager(
  onRunSync: (executable, arguments, workingDirectory) {
    if (executable == 'git') {
      if (arguments.contains('--name-status')) {
        final blocks = arguments.contains('--reverse')
            ? commitsNewestFirst.reversed.toList()
            : commitsNewestFirst;
        return ZfaProcessResult(exitCode: 0, stdout: blocks.join());
      }
      if (arguments.contains('--format=%h')) {
        return ZfaProcessResult(
          exitCode: 0,
          stdout: '${commitShas.join('\n')}\n',
        );
      }
      if (arguments.contains('rev-parse')) {
        return const ZfaProcessResult(exitCode: 0, stdout: 'abc1234\n');
      }
    }
    return const ZfaProcessResult(exitCode: 0);
  },
);

void _writeExe(Directory dir, String name, String content) {
  final f = File(p.join(dir.path, name))..writeAsStringSync(content);
  Process.runSync('chmod', ['+x', f.path]);
}
