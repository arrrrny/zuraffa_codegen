/// Renders a [MutationResult] as the gate's human-readable diagnostic.
///
/// A surviving or timed-out mutant prints a `SURVIVED` line carrying its file,
/// line and mutation operator, followed by a one-line summary. A clean report
/// prints only the summary.
library;

import 'mutation_gate_runner.dart';

/// Stateless renderer for [MutationResult].
class MutationGateReport {
  const MutationGateReport();

  /// Render [report] to a multi-line string (newline-terminated).
  static String render(MutationResult report) {
    final out = <String>[];
    for (final s in report.survivors) {
      final kind = s.timeout ? 'TIMEOUT' : 'SURVIVED';
      out.add('$kind ${s.file}:${s.line} ${s.operator}');
    }
    out.add(
      'totalMutants: ${report.totalMutants} '
      'killedCount: ${report.killedCount} '
      'survivedCount: ${report.survivedCount} '
      'timeoutCount: ${report.timeoutCount}',
    );
    out.add('score: ${report.score.toStringAsFixed(1)}%');
    out.add(report.strictPass ? 'verdict: PASS' : 'verdict: FAIL');
    return '${out.join('\n')}\n';
  }
}
