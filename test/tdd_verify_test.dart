import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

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

    final report = File(
      p.join(featureDir, 'tdd/verification.md'),
    ).readAsStringSync();
    final golden = File(
      p.join('test', 'fixtures', 'golden-verification.md'),
    ).readAsStringSync();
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
