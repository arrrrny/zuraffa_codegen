/// The typed proof diagnostic model shared by every proof producer.
///
/// A [ProofDiagnostic] is what the boundary auditor, the durable-task identity
/// check and the use-case emitter all report: a stable `ZFA0NN` [code], a
/// [severity], the exact source [filePath]/[line]/[column], a one-line
/// [message] and an actionable `--> fix:` [fixHint]. A [ProofReport] is the
/// aggregate a run answers with, and its [ProofReport.toJson] is the wire form
/// `zfa proof check --json` prints.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'proof_diagnostic.zorphy.dart';

/// Severity level for a [ProofDiagnostic] emitted during proof verification.
enum ProofSeverity {
  /// Reported, but does not fail a run unless it is strict.
  warning,

  /// Always fails the run.
  error,
}

/// Single static or durable-workflow proof diagnostic with source location and
/// actionable remediation hint.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ProofDiagnostic`
/// owns equality, `hashCode`, `copyWith` and the wire codec, so the two
/// rendered/wire forms below are behavior over the generated type.
@ZorphyValue()
@immutable
class $ProofDiagnostic {
  /// Creates a diagnostic at [filePath]:[line]:[column].
  const $ProofDiagnostic({
    required this.code,
    required this.severity,
    required this.filePath,
    required this.line,
    required this.column,
    required this.message,
    required this.fixHint,
  });

  /// The stable `ZFA0NN` rule code.
  final String code;

  /// Whether this finding fails a run on its own.
  final ProofSeverity severity;

  /// The file the finding is attributed to. Repo-relative for a tree audit;
  /// a virtual path (`<usecase_spec>`) for a spec validated before emission.
  final String filePath;

  /// The 1-based source line, or `0` when unlocated.
  final int line;

  /// The 1-based source column, or `0` when unlocated.
  final int column;

  /// What is wrong, in one line.
  final String message;

  /// The machine-actionable remediation, beginning with `--> fix:`.
  final String fixHint;
}

/// The report form of a [ProofDiagnostic].
///
/// The generated archetype owns `==`, `hashCode`, `toString`, `copyWith` and
/// `toWire`/`toJson`/`fromWire` — and its `toWire()` emits exactly the keys
/// [ProofReport.toJson] documents (`code`, `severity.name`, `filePath`, `line`,
/// `column`, `message`, `fixHint`), so the wire form needs no hand-written map.
/// The one-line report form is behavior, so it stays here.
extension ProofDiagnosticForms on ProofDiagnostic {
  /// `CODE SEVERITY filePath:line:column - message`, the one-line report form.
  String get reportLine =>
      '[$code] ${severity.name.toUpperCase()} '
      '$filePath:$line:$column - $message';
}

/// Aggregate result of running [ProofChainRunner] over a project workspace.
///
/// Hand-written, not a Zorphy archetype: it normalizes its list in the
/// constructor (`List.unmodifiable`) and derives [errorCount]/[warningCount]
/// from it — behavior a generated field record cannot express.
@immutable
final class ProofReport {
  /// Creates a report of a run over [projectRoot].
  ProofReport({
    required this.projectRoot,
    required this.strict,
    required this.passed,
    required List<ProofDiagnostic> diagnostics,
    this.exitCode = ProofReport.exitClean,
  }) : diagnostics = List<ProofDiagnostic>.unmodifiable(diagnostics);

  /// Exit `0` — clean.
  static const int exitClean = 0;

  /// The proof exit code of the run that produced this report.
  ///
  /// A diagnostics-only run is `0` when [passed] and `1` otherwise; the
  /// receipt phases keep their own codes (`1` drift, `2` boundary, `3` missing
  /// receipt, `4` version skew), mirrored here so a consumer of the report
  /// never has to re-derive them.
  final int exitCode;

  /// The absolute, normalized project root the run covered.
  final String projectRoot;

  /// Whether the run graded warnings as failures.
  final bool strict;

  /// Whether the run passed: no errors, and under [strict] no warnings either.
  final bool passed;

  /// Every finding, deterministically ordered by `(filePath, line, column,
  /// code)`.
  final List<ProofDiagnostic> diagnostics;

  /// How many [diagnostics] are [ProofSeverity.error].
  int get errorCount =>
      diagnostics.where((d) => d.severity == ProofSeverity.error).length;

  /// How many [diagnostics] are [ProofSeverity.warning].
  int get warningCount =>
      diagnostics.where((d) => d.severity == ProofSeverity.warning).length;

  /// How many [diagnostics] carry each `ZFA0NN` code, ordered by code.
  ///
  /// A CI gate reads one map instead of counting the diagnostic list, and the
  /// ordering is by code so the same tree always serializes the same bytes
  /// (AGENTS.md rule 3). Codes with no finding are absent, never zero.
  Map<String, int> get byCode {
    final counts = <String, int>{};
    for (final diagnostic in diagnostics) {
      counts[diagnostic.code] = (counts[diagnostic.code] ?? 0) + 1;
    }
    final codes = counts.keys.toList()..sort();
    return <String, int>{for (final code in codes) code: counts[code]!};
  }

  /// The wire form `zfa proof check --json` prints.
  Map<String, Object?> toJson() => <String, Object?>{
    'projectRoot': projectRoot,
    'strict': strict,
    'passed': passed,
    'exitCode': exitCode,
    'status': passed ? 'PASS' : 'FAIL',
    'summary': <String, Object?>{
      'errors': errorCount,
      'warnings': warningCount,
      'total': diagnostics.length,
    },
    'byCode': byCode,
    'diagnostics': diagnostics.map((d) => d.toJson()).toList(growable: false),
  };

  /// Orders diagnostics by `(filePath, line, column, code)` so the same tree
  /// always yields the same report.
  static int compareDiagnostics(ProofDiagnostic a, ProofDiagnostic b) {
    final fileCmp = a.filePath.compareTo(b.filePath);
    if (fileCmp != 0) return fileCmp;
    final lineCmp = a.line.compareTo(b.line);
    if (lineCmp != 0) return lineCmp;
    final colCmp = a.column.compareTo(b.column);
    if (colCmp != 0) return colCmp;
    return a.code.compareTo(b.code);
  }
}
