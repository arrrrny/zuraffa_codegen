import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_runner.dart';

/// RED-first coverage for [MutationGateRunner]: deterministic parsing of a
/// `mutation_test` XML report and a 100% kill-rate strict gate. Seeded strong
/// vs weak vs timeout fixtures prove the runner exits 0 only when every mutant
/// is killed, and captures each survivor's file + line + operator.
void main() {
  String strongReport() => '''
<mutation>
  <mutants>
    <mutant killed="true" file="lib/src/foo.dart" line="10" operator="ConditionalExpressionDeletion"/>
  </mutants>
</mutation>
''';

  String weakReport() => '''
<mutation>
  <mutants>
    <mutant killed="false" file="lib/src/foo.dart" line="42" operator="EqualityOperatorReplacement"/>
    <mutant killed="false" file="lib/src/bar.dart" line="7" operator="VoidConditionalOperatorDeletion"/>
  </mutants>
</mutation>
''';

  String timeoutReport() => '''
<mutation>
  <mutants>
    <mutant killed="true" file="lib/src/foo.dart" line="1" operator="BinaryOperatorReplacement"/>
    <mutant timeout="true" file="lib/src/loop.dart" line="99" operator="WhileLoopReplacement"/>
  </mutants>
</mutation>
''';

  test('parses killed/survived/timeout counts from a report', () {
    final r = MutationGateRunner.parseReport(strongReport());

    expect(r.totalMutants, 1);
    expect(r.killedCount, 1);
    expect(r.survivedCount, 0);
    expect(r.timeoutCount, 0);
    expect(r.score, 100.0);
    expect(r.survivors, isEmpty);
  });

  test('a surviving mutant is captured with file + line + operator', () {
    final r = MutationGateRunner.parseReport(weakReport());

    expect(r.totalMutants, 2);
    expect(r.killedCount, 0);
    expect(r.survivedCount, 2);
    expect(r.score, 0.0);
    expect(r.survivors, hasLength(2));
    final first = r.survivors.first;
    expect(first.file, 'lib/src/foo.dart');
    expect(first.line, 42);
    expect(first.operator, 'EqualityOperatorReplacement');
  });

  test('a timeout mutant counts as timeout, not killed nor survived', () {
    final r = MutationGateRunner.parseReport(timeoutReport());

    expect(r.totalMutants, 2);
    expect(r.killedCount, 1);
    expect(r.survivedCount, 0);
    expect(r.timeoutCount, 1);
    // Strict mode requires every mutant killed; a timeout is not a kill.
    expect(r.strictPass, isFalse);
    // The timeout mutant is recorded as a survivor (timeout-branch add).
    final timedOut = r.survivors.singleWhere((s) => s.timeout);
    expect(timedOut.file, 'lib/src/loop.dart');
    expect(timedOut.line, 99);
    expect(r.survivors, hasLength(1));
  });

  test('strict gate passes only at a 100% kill rate', () {
    final strong = MutationGateRunner.parseReport(strongReport());
    final weak = MutationGateRunner.parseReport(weakReport());

    expect(strong.strictPass, isTrue);
    expect(weak.strictPass, isFalse);
  });

  test('an empty report is not a strict pass (fail closed)', () {
    final r = MutationGateRunner.parseReport('<mutation></mutation>');

    expect(r.totalMutants, 0);
    expect(r.strictPass, isFalse);
  });

  test('parses the real mutation_test xunit report shape', () {
    // One detected (killed), one undetected (<failure>), one timeout (<error>).
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="builtin.op.eq" tests="3" failures="1" errors="1">
    <testcase name="Line10_builtin.op.eq_0" classname="lib/src/foo.dart"/>
    <testcase name="Line42_builtin.op.eq_0" classname="lib/src/foo.dart">
      <failure type="undetected" message="All tests passed despite changing the code!">x</failure>
    </testcase>
    <testcase name="Line99_builtin.op.eq_0" classname="lib/src/loop.dart">
      <error type="timeout" message="timed out">x</error>
    </testcase>
  </testsuite>
</testsuites>
''');

    expect(r.totalMutants, 3);
    expect(r.killedCount, 1);
    expect(r.survivedCount, 1);
    expect(r.timeoutCount, 1);
    expect(r.strictPass, isFalse);
    final undetected = r.survivors.firstWhere((s) => !s.timeout);
    expect(undetected.file, 'lib/src/foo.dart');
    expect(undetected.line, 42);
    expect(undetected.operator, 'builtin.op.eq');
    // The timeout mutant is recorded too (timeout-branch survivors.add).
    final timedOut = r.survivors.firstWhere((s) => s.timeout);
    expect(timedOut.file, 'lib/src/loop.dart');
    expect(timedOut.line, 99);
  });

  test('a clean xunit report is a strict pass', () {
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="builtin.op.eq" tests="2" failures="0" errors="0">
    <testcase name="Line1_builtin.op.eq_0" classname="lib/src/foo.dart"/>
    <testcase name="Line2_builtin.op.eq_0" classname="lib/src/foo.dart"/>
  </testsuite>
</testsuites>
''');

    expect(r.totalMutants, 2);
    expect(r.killedCount, 2);
    expect(r.strictPass, isTrue);
    expect(r.score, 100.0);
  });

  test('counts accumulate across multiple testsuites', () {
    // Two suites: `+=` must accumulate, not overwrite with the last suite.
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="3" failures="1" errors="0">
    <testcase name="Line1_a_0" classname="lib/src/a.dart"/>
    <testcase name="Line2_a_0" classname="lib/src/a.dart"/>
    <testcase name="Line3_a_0" classname="lib/src/a.dart"><failure type="undetected">x</failure></testcase>
  </testsuite>
  <testsuite name="b" tests="4" failures="2" errors="0">
    <testcase name="Line1_b_0" classname="lib/src/b.dart"/>
    <testcase name="Line2_b_0" classname="lib/src/b.dart"/>
    <testcase name="Line3_b_0" classname="lib/src/b.dart"><failure type="undetected">x</failure></testcase>
    <testcase name="Line4_b_0" classname="lib/src/b.dart"><failure type="undetected">x</failure></testcase>
  </testsuite>
</testsuites>
''');

    expect(r.totalMutants, 7);
    expect(r.survivedCount, 3);
    expect(r.killedCount, 4);
  });

  test('a not-covered <error> is not counted as a timeout', () {
    // `<error type="not covered by tests">` contains `<error` but not
    // `timeout`; `&&` (not `||`) must keep it out of the timeout count.
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="2" failures="0" errors="1">
    <testcase name="Line1_a_0" classname="lib/src/a.dart"/>
    <testcase name="Line2_a_0" classname="lib/src/a.dart">
      <error type="not covered by tests" message="The line is not covered by tests">x</error>
    </testcase>
  </testsuite>
</testsuites>
''');

    expect(r.timeoutCount, 0);
    expect(r.survivedCount, 0);
    // The not-covered mutant is neither killed nor a survivor we track.
    expect(r.survivors, isEmpty);
  });
}
