part of 'tdd_verify.dart';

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
enum BranchEvidence {
  testFirst('TEST_FIRST'),
  sameCommit('SAME_COMMIT'),
  testAfter('TEST_AFTER'),
  existingTest('EXISTING_TEST'),
  noTest('NO_TEST');

  final String label;
  const BranchEvidence(this.label);

  /// Whether this evidence blocks a merge: the reverse order, an untouched
  /// paired test, or no test.
  bool get blocks =>
      this == testAfter || this == existingTest || this == noTest;

  /// Whether the test is proven to have landed first.
  bool get proven => this == testFirst;
}

/// One `lib/` behaviour change and the commit order of its paired test.
class BranchFileAudit {
  const BranchFileAudit({
    required this.source,
    required this.test,
    required this.sourceCommit,
    required this.testCommit,
    required this.evidence,
    this.waiverReason,
  });

  /// The same row with its accepted test-after waiver recorded.
  BranchFileAudit withWaiver(String reason) => BranchFileAudit(
    source: source,
    test: test,
    sourceCommit: sourceCommit,
    testCommit: testCommit,
    evidence: evidence,
    waiverReason: reason,
  );

  /// The changed `lib/` path, relative to the repository root.
  final String source;

  /// The covering test path the evidence was read from: the mirror pair
  /// (`lib/src/x/y.dart` -> `test/x/y_test.dart`), or a test that reaches this
  /// source through its import graph.
  final String test;

  /// The earliest commit on the branch that touched [source].
  final String sourceCommit;

  /// The earliest commit on the branch that touched [test], if any.
  final String? testCommit;

  /// What the commit order proves.
  final BranchEvidence evidence;

  /// The reason recorded in `.zfa/tdd-waiver.txt` for accepting this row, or
  /// null when it is not waived.
  final String? waiverReason;

  /// Whether an accepted test-after waiver covers this blocking row.
  bool get waived => waiverReason != null;

  /// The one-line verdict this file's row prints. A waived row keeps its
  /// evidence visible and names the reason, so a waiver is never silent.
  String get detail {
    final evidenceDetail = switch (evidence) {
      BranchEvidence.testFirst =>
        'test commit $testCommit before behaviour commit $sourceCommit ($test)',
      BranchEvidence.sameCommit =>
        'test and behaviour in commit $sourceCommit ($test)',
      BranchEvidence.testAfter =>
        'behaviour commit $sourceCommit before test commit $testCommit ($test)',
      BranchEvidence.existingTest =>
        '$test untouched; behaviour changed in $sourceCommit',
      BranchEvidence.noTest =>
        'no paired test for behaviour commit $sourceCommit (expected $test)',
    };
    final reason = waiverReason;
    return reason == null
        ? evidenceDetail
        : '${evidence.label} waived ($tddWaiverPath): $reason '
              '($evidenceDetail)';
  }
}

/// The test-first evidence over one branch's own commits.
class BranchAudit {
  const BranchAudit({
    required this.base,
    required this.head,
    required this.files,
  });

  /// The ref the branch is audited against.
  final String base;

  /// The branch tip the audit read.
  final String head;

  /// One row per changed `lib/` behaviour source, sorted by path.
  final List<BranchFileAudit> files;

  /// Rows accepted by a recorded test-after waiver.
  List<BranchFileAudit> get waived => files.where((f) => f.waived).toList();

  /// `lib/` changes proven test-first.
  int get provenCount => files.where((f) => f.evidence.proven).length;

  /// Whether no file blocks (the reverse order, an untouched test, or a
  /// missing test) unless a recorded waiver accepted it.
  bool get passed => files.every((f) => !f.evidence.blocks || f.waived);

  /// PASS, PASS_WITH_GAPS (same commit or a waived row) or FAIL.
  Verdict get verdict {
    if (!passed) return Verdict.fail;
    if (files.every((f) => f.evidence.proven)) return Verdict.pass;
    return Verdict.passWithGaps;
  }

  /// The record a pull request body carries as its TDD-gate evidence.
  String get evidenceLine {
    final waivedCount = waived.length;
    final waivedNote = waivedCount == 0 ? '' : ', $waivedCount waived';
    return 'zfa tdd verify --branch: ${verdict.label} '
        '($provenCount/${files.length} lib file(s) test-first$waivedNote, '
        'base $base, head $head)';
  }
}

/// Audits this branch's own commits: for every `lib/` behaviour change, did
/// its failing test land first?
///
/// [repoRoot] may be any directory inside the checkout: the git toplevel is
/// resolved first, so the `lib/` existence checks never join against a
/// subdirectory. The nearest `pubspec.yaml` at or above [repoRoot] scopes the
/// audit to that package's `lib/`, so a monorepo package audits
/// `packages/<pkg>/lib/…` instead of only the repository-root `lib/`.
///
/// [base] defaults to `origin/HEAD`, then `origin/master`, `origin/main`,
/// `master`, `main`. An explicit [base] that does not resolve, and a fallback
/// that finds no base ref at all, is a [ZfaMisuseError], never a silent empty
/// pass.
