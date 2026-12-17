import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// Pairing test for the boundary rule model (AGENTS.md rule 11): the codes,
/// fix hints and the report extension every auditor finding goes through.
void main() {
  test('every rule carries a unique stable ZFA0NN code', () {
    final codes = BoundaryRule.values.map((rule) => rule.code).toList();
    expect(codes.toSet(), hasLength(codes.length));
    for (final code in codes) {
      expect(code, matches(RegExp(r'^ZFA0\d\d$')));
    }
    expect(codes, containsAll(['ZFA000', 'ZFA004', 'ZFA009', 'ZFA020']));
  });

  test('every rule states a fix hint', () {
    for (final rule in BoundaryRule.values) {
      expect(rule.fixHint, isNotEmpty, reason: rule.code);
    }
  });

  test('a violation reports its code, path and fix line', () {
    const violation = BoundaryViolation(
      rule: BoundaryRule.noImpl,
      path: 'lib/src/a_impl.dart',
      message: 'a class ends Impl',
    );
    expect(violation.code, 'ZFA003');
    expect(violation.ruleId, 'ZFA003');
    expect(violation.filePath, 'lib/src/a_impl.dart');
    expect(
      violation.reportLine,
      startsWith('ZFA003 lib/src/a_impl.dart: a class ends Impl\n--> fix: '),
    );
  });

  test('only ZFA009 grades as a warning outside --strict', () {
    BoundaryViolation violation(BoundaryRule rule) =>
        BoundaryViolation(rule: rule, path: 'x.dart', message: 'm');

    expect(
      violation(BoundaryRule.durableTaskIdentity)
          .toDiagnostic(strict: false)
          .severity,
      ProofSeverity.warning,
    );
    expect(
      violation(BoundaryRule.durableTaskIdentity)
          .toDiagnostic(strict: true)
          .severity,
      ProofSeverity.error,
    );
    for (final rule in BoundaryRule.values.where(
      (rule) => rule != BoundaryRule.durableTaskIdentity,
    )) {
      expect(
        violation(rule).toDiagnostic(strict: false).severity,
        ProofSeverity.error,
        reason: rule.code,
      );
    }
  });
}
