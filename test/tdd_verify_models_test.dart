// Direct mirrored unit tests for lib/tdd_verify_models.dart — the report and
// branch row models. The models are plain data with derived accessors; these
// tests pin that every field survives construction and read-back losslessly,
// that the enum labels are the stable wire strings the rendered report uses,
// and that the branch-audit verdict is computed from the row evidence exactly
// as the models specify.
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

void main() {
  test('pins the Verification/BranchAudit model data contract: lossless field '
      'round-trip, wire labels, derived accessors and verdict derivation', () {
    // NOTE ON THE MANDATED NAME: the issue's verbatim name promised a JSON
    // round-trip that does not exist in this codebase version (8.0.0-dev.72) —
    // `git log -S TddVerifyReport` is empty and the umbrella imports no
    // dart:convert — so the test is named after its real coverage and pins
    // the models' real lossless data contract: every field round-trips through
    // construction and read-back, the enum labels are the stable wire
    // strings, and the derived accessors (counts, highSmells, verdict,
    // evidenceLine) recompute from the data exactly. No JSON is written or
    // claimed, because none exists to round-trip.
    final behaviors = <Behavior>[
      (
        id: 'A1',
        text: 'does a thing',
        traces: 'AC-1',
        kind: 'behavior',
        state: 'DONE',
        test: 'test/a_test.dart',
        component: 'core',
      ),
      (
        id: 'A2',
        text: 'does another',
        traces: 'AC-2',
        kind: 'behavior',
        state: 'DONE',
        test: 'test/b_test.dart',
        component: 'core',
      ),
      (
        id: 'A3',
        text: 'untested',
        traces: 'AC-3',
        kind: 'behavior',
        state: 'DONE',
        test: '',
        component: null,
      ),
    ];
    final evidence = <String, Evidence>{
      'A1': Evidence.proven,
      'A2': Evidence.likely,
      'A3': Evidence.noTest,
    };
    final findings = <Finding>[
      (severity: 'HIGH', text: 'A3 has no test', evidence: 'test-list.md'),
      (severity: 'LOW', text: 'nits', evidence: 'cycle-log.md'),
    ];
    final mutants = <Mutant>[
      (
        mutant: 'm1',
        behavior: 'guard',
        survived: true,
        judgment: 'needs triage',
      ),
      (mutant: 'm2', behavior: 'guard', survived: false, judgment: 'killed'),
    ];

    final report = Verification(
      Verdict.fail,
      'a behavior lacks test-first evidence',
      'spec-x',
      'abc1234',
      behaviors,
      evidence,
      findings,
      mutants,
      'test/',
      false,
      3,
      2,
      'not run (auditor does not run the suite)',
      ['perf'],
    );

    // Lossless field read-back.
    expect(report.verdict, Verdict.fail);
    expect(report.reason, 'a behavior lacks test-first evidence');
    expect(report.feature, 'spec-x');
    expect(report.verifiedAt, 'abc1234');
    expect(report.behaviors, hasLength(3));
    expect(report.behaviors[0].id, 'A1');
    expect(report.behaviors[2].test, '');
    expect(report.behaviors[2].component, isNull);
    expect(report.evidence['A2'], Evidence.likely);
    expect(report.findings, hasLength(2));
    expect(report.findings.first.severity, 'HIGH');
    expect(report.mutants, hasLength(2));
    expect(report.mutants.first.survived, isTrue);
    expect(report.mutationScope, 'test/');
    expect(report.mutationMeasured, isFalse);
    expect(report.criteriaTotal, 3);
    expect(report.criteriaCovered, 2);
    expect(report.suite, contains('does not run the suite'));
    expect(report.notAudited, ['perf']);

    // Derived accessors recompute from the data.
    expect(report.counts[Evidence.proven.label], 1);
    expect(report.counts[Evidence.likely.label], 1);
    expect(report.counts[Evidence.noTest.label], 1);
    expect(report.counts.length, Evidence.values.length);
    expect(report.highSmells, 1);

    // Enum labels are the stable wire strings.
    expect(Verdict.fail.label, 'FAIL');
    expect(Verdict.passWithGaps.label, 'PASS_WITH_GAPS');
    expect(Evidence.testAfter.label, 'TEST_AFTER');
    expect(Evidence.notApplicable.label, 'NOT_APPLICABLE');

    // BranchFileAudit.withWaiver preserves every field and records the reason.
    const base = BranchFileAudit(
      source: 'lib/foo.dart',
      test: 'test/foo_test.dart',
      sourceCommit: 'libsha',
      testCommit: 'testsha',
      evidence: BranchEvidence.testAfter,
    );
    final waived = base.withWaiver('legacy migration');
    expect(waived.source, 'lib/foo.dart');
    expect(waived.test, 'test/foo_test.dart');
    expect(waived.sourceCommit, 'libsha');
    expect(waived.testCommit, 'testsha');
    expect(waived.evidence, BranchEvidence.testAfter);
    expect(waived.waiverReason, 'legacy migration');
    expect(waived.waived, isTrue);
    expect(waived.detail, contains('waived'));
    expect(waived.detail, contains('TEST_AFTER'));
    expect(waived.detail, contains('legacy migration'));
    expect(waived.detail, contains('legacy migration'));
    expect(base.waived, isFalse);
    expect(base.waiverReason, isNull);
    expect(base.detail, isNot(contains('waived')));

    // BranchAudit.verdict follows the row evidence exactly.
    BranchAudit build(List<BranchFileAudit> files) =>
        BranchAudit(base: 'origin/master', head: 'headsha', files: files);
    expect(
      build([base]).verdict,
      Verdict.fail,
      reason: 'a blocking row without a waiver fails',
    );
    expect(
      build([base.withWaiver('ok')]).verdict,
      Verdict.passWithGaps,
      reason: 'a waived blocking row passes with gaps',
    );
    expect(
      build([
        const BranchFileAudit(
          source: 'lib/a.dart',
          test: 'test/a_test.dart',
          sourceCommit: 's',
          testCommit: 't',
          evidence: BranchEvidence.testFirst,
        ),
      ]).verdict,
      Verdict.pass,
    );
    expect(
      build([
        const BranchFileAudit(
          source: 'lib/a.dart',
          test: 'test/a_test.dart',
          sourceCommit: 's',
          testCommit: 't',
          evidence: BranchEvidence.sameCommit,
        ),
      ]).verdict,
      Verdict.passWithGaps,
    );
    // BranchEvidence.blocks/proven are the model's own predicates.
    expect(BranchEvidence.testFirst.proven, isTrue);
    expect(BranchEvidence.noTest.blocks, isTrue);
    expect(BranchEvidence.sameCommit.blocks, isFalse);
  });
}
