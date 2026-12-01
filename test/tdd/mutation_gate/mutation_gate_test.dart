import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_report.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_runner.dart';

/// Integration coverage for the mutation gate: [MutationGateRunner.evaluateFile]
/// against on-disk seeded fixtures, proving the end-to-end contract the CLI
/// relies on — a strong (100% kill) report exits 0, a weak report exits 1 with
/// exact [MutationSurvivor] diagnostics, and a missing report fails closed.
///
/// Unit-level parsing lives in `mutation_gate_runner_test.dart` and rendering in
/// `mutation_gate_report_test.dart`; this file exercises them together.
void main() {
  late Directory ws;

  setUp(() {
    ws = Directory.systemTemp.createTempSync('zfa-mutgate-int-');
  });

  tearDown(() {
    if (ws.existsSync()) ws.deleteSync(recursive: true);
  });

  File writeXml(String name, String body) {
    final f = File(p.join(ws.path, name));
    f.writeAsStringSync(body);
    return f;
  }

  test('evaluateFile: strong fixture exits 0, weak fixture exits 1', () {
    final strongFile = writeXml('strong.xml', '''
<mutation>
  <mutants>
    <mutant killed="true" file="lib/src/foo.dart" line="10" operator="ConditionalExpressionDeletion"/>
  </mutants>
</mutation>
''');
    final weakFile = writeXml('weak.xml', '''
<mutation>
  <mutants>
    <mutant killed="false" file="lib/src/foo.dart" line="42" operator="EqualityOperatorReplacement"/>
  </mutants>
</mutation>
''');

    final strongEval = MutationGateRunner.evaluateFile(strongFile.path);
    expect(strongEval.exitCode, 0);
    expect(strongEval.report.survivedCount, 0);

    final weakEval = MutationGateRunner.evaluateFile(weakFile.path);
    expect(weakEval.exitCode, 1);
    expect(weakEval.report.survivedCount, 1);
    expect(weakEval.report.survivors, hasLength(1));

    // The rendered report carries the survivor's exact location.
    final rendered = MutationGateReport.render(weakEval.report);
    expect(rendered, contains('lib/src/foo.dart:42'));
  });

  test('evaluateFile fails closed on a missing report', () {
    final eval = MutationGateRunner.evaluateFile(
      p.join(ws.path, 'does-not-exist.xml'),
    );

    expect(eval.exitCode, 1);
    expect(eval.report.totalMutants, 0);
    expect(eval.report.survivors, isEmpty);
  });
}
