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

  test(
    'shape detection is not fooled by a quoted <testsuite in a compact report',
    () {
      // A compact fixture whose text happens to quote `<testsuite` must still be
      // routed to the mutant parser, not the xunit one (finding #7).
      final r = MutationGateRunner.parseReport('''
<mutation>
  <!-- a comment that quotes <testsuite name="x"> inline -->
  <mutants>
    <mutant killed="true" file="lib/src/foo.dart" line="10" operator="VoidConditionalOperatorDeletion"/>
  </mutants>
</mutation>
''');

      expect(r.totalMutants, 1);
      expect(r.killedCount, 1);
      expect(r.strictPass, isTrue);
    },
  );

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

  test('a not-covered <error> is a blocked non-kill, not a timeout nor a kill', () {
    // `<error type="not covered by tests">` must not be counted as a timeout
    // (type is parsed, not substring-matched) and must not land in `killed`:
    // the suite `errors` attribute carries it, so it is subtracted. A strict
    // 100% gate therefore fails when tests never covered the code (finding #2).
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
    // The not-covered mutant is neither a timeout nor an attributed survivor,
    // and — crucially — not a kill: killed = tests(2) - failures(0) - errors(1).
    expect(r.killedCount, 1);
    expect(r.survivors, isEmpty);
    expect(r.strictPass, isFalse);
    expect(r.score, 50.0);
  });

  test(
    'a not-covered mutant on a line containing "timeout" is not a timeout',
    () {
      // The mutant's own source is written into the <error> body; a not-covered
      // mutant whose Original line mentions `timeout` must still be classified by
      // the type attribute, not the body substring (finding #3).
      final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="1" failures="0" errors="1">
    <testcase name="Line5_a_0" classname="lib/src/a.dart">
      <error type="not covered by tests" message="not covered">Original line:   int get timeoutCount => _timeoutCount;</error>
    </testcase>
  </testsuite>
</testsuites>
''');

      expect(r.timeoutCount, 0);
      expect(r.killedCount, 0);
      expect(r.strictPass, isFalse);
    },
  );

  test(
    'an <error type="timeout"> is a timeout even when the body omits the word',
    () {
      // Classification keys on type="timeout", so a timeout whose body text does
      // not contain the literal word is still counted as a timeout (finding #3).
      final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="1" failures="0" errors="1">
    <testcase name="Line9_a_0" classname="lib/src/loop.dart">
      <error type="timeout" message="exceeded budget">x</error>
    </testcase>
  </testsuite>
</testsuites>
''');

      expect(r.timeoutCount, 1);
      expect(r.killedCount, 0);
      expect(r.strictPass, isFalse);
    },
  );

  test('errors attribute accumulates across multiple suites (blocked +=)', () {
    // Two suites each with non-zero `errors`: the `+=` on line 122 must
    // accumulate (1+1=2), not overwrite with the last suite's value (1).
    // killed = total(4) - survived(0) - blocked(2) = 2. If `+=` were `=`,
    // blocked would be 1 and killed would be 3.
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="2" failures="0" errors="1">
    <testcase name="Line1_a_0" classname="lib/src/a.dart"/>
    <testcase name="Line2_a_0" classname="lib/src/a.dart">
      <error type="not covered by tests" message="nc">x</error>
    </testcase>
  </testsuite>
  <testsuite name="b" tests="2" failures="0" errors="1">
    <testcase name="Line1_b_0" classname="lib/src/b.dart"/>
    <testcase name="Line2_b_0" classname="lib/src/b.dart">
      <error type="not covered by tests" message="nc">x</error>
    </testcase>
  </testsuite>
</testsuites>
''');

    expect(r.totalMutants, 4);
    expect(r.killedCount, 2);
    expect(r.strictPass, isFalse);
  });

  test('a plain testcase with no error/failure adds no survivor', () {
    // A testcase with no <error> and no <failure> has isTimeout=false and
    // isUndetected=false, so the survivor-add guard `isUndetected || isTimeout`
    // is false and nothing is recorded. The suite has tests=3, failures=1,
    // errors=0: one killed, one undetected, one plain. killed = 3 - 1 - 0 = 2.
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="3" failures="1" errors="0">
    <testcase name="Line1_a_0" classname="lib/src/a.dart"/>
    <testcase name="Line2_a_0" classname="lib/src/a.dart">
      <failure type="undetected" message="survived">x</failure>
    </testcase>
    <testcase name="Line3_a_0" classname="lib/src/a.dart"/>
  </testsuite>
</testsuites>
''');

    expect(r.totalMutants, 3);
    expect(r.killedCount, 2);
    expect(r.survivedCount, 1);
    expect(r.survivors, hasLength(1));
    expect(r.survivors.single.line, 2);
  });

  test('a not-covered errorType adds no survivor and no timeout', () {
    // A testcase with <error type="not covered by tests"> is neither a timeout
    // (isTimeout=false) nor undetected (no <failure>), so it adds no survivor.
    // It is already subtracted from `killed` via the suite `errors` count. Here
    // errors=0 keeps `blocked` at 0 so the survivor count is unambiguous: only
    // the timeout testcase contributes one.
    final r = MutationGateRunner.parseReport('''
<testsuites>
  <testsuite name="a" tests="2" failures="0" errors="0">
    <testcase name="Line1_a_0" classname="lib/src/a.dart">
      <error type="timeout" message="t">x</error>
    </testcase>
    <testcase name="Line2_a_0" classname="lib/src/a.dart">
      <error type="not covered by tests" message="nc">x</error>
    </testcase>
  </testsuite>
</testsuites>
''');

    expect(r.timeoutCount, 1);
    expect(r.killedCount, 2);
    expect(r.survivors, hasLength(1));
    expect(r.survivors.single.timeout, isTrue);
  });
}
