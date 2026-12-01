import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_report.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_runner.dart';

/// RED-first coverage for [MutationGateReport]: survivor diagnostics and the
/// summary line, plus the clean-report shape when nothing survives.
void main() {
  test('renders survivor diagnostics and a summary line', () {
    final report = MutationGateRunner.parseReport('''
<mutation>
  <mutants>
    <mutant killed="false" file="lib/src/foo.dart" line="42" operator="EqualityOperatorReplacement"/>
  </mutants>
</mutation>
''');
    final text = MutationGateReport.render(report);

    expect(text, contains('SURVIVED'));
    expect(text, contains('lib/src/foo.dart:42'));
    expect(text, contains('EqualityOperatorReplacement'));
    expect(text, contains('survivedCount: 1'));
    expect(text, contains('score: 0.0%'));
  });

  test('renders a clean summary when nothing survives', () {
    final report = MutationGateRunner.parseReport('''
<mutation>
  <mutants>
    <mutant killed="true" file="lib/src/foo.dart" line="10" operator="ConditionalExpressionDeletion"/>
  </mutants>
</mutation>
''');
    final text = MutationGateReport.render(report);

    expect(text, contains('survivedCount: 0'));
    expect(text, contains('score: 100.0%'));
    expect(text, isNot(contains('SURVIVED')));
  });

  test('renders the verdict line for pass and fail', () {
    final pass = MutationGateReport.render(
      MutationGateRunner.parseReport(
        '<mutation><mutants>'
        '<mutant killed="true" file="a.dart" line="1" operator="x"/>'
        '</mutants></mutation>',
      ),
    );
    expect(pass, contains('verdict: PASS'));

    final fail = MutationGateReport.render(
      MutationGateRunner.parseReport(
        '<mutation><mutants>'
        '<mutant killed="false" file="a.dart" line="1" operator="x"/>'
        '</mutants></mutation>',
      ),
    );
    expect(fail, contains('verdict: FAIL'));
  });
}
