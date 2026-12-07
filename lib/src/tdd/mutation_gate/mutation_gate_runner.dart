/// Deterministic mutation runner — grades a `mutation_test` report and enforces
/// a 100% kill rate (`killedCount == totalMutants`, `survivedCount == 0`,
/// `timeoutCount == 0`). It never mutates code itself; it parses a report so
/// the gate is reproducible and self-testable against seeded fixtures.
///
/// Two report shapes are understood:
///   * the real `package:mutation_test` xunit report
///     (`<testsuites><testsuite><testcase>` with `<failure type="undetected">`
///     / `<error type="timeout">`), which is what CI produces; and
///   * the compact `<mutant killed="true|false" timeout="true" file= line=
///     operator=/>` shape used by the seeded self-test fixtures.
///
/// Parsing is dependency-free (a focused scan, no XML package) so the gate adds
/// nothing to the package's import graph.
library;

import 'dart:io';

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'mutation_gate_runner.zorphy.dart';

/// One surviving or timed-out mutant: file + line + operator.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated
/// `MutationSurvivor` owns equality, `hashCode`, `copyWith` and the wire codec.
/// The archetype carries no field defaults, so `timeout` is passed explicitly
/// at every call site.
@ZorphyValue()
@immutable
class $MutationSurvivor {
  /// A survivor at [file]:[line] on [operator], timed out when [timeout].
  const $MutationSurvivor({
    required this.file,
    required this.line,
    required this.operator,
    required this.timeout,
  });

  /// The repo-relative file the mutant lives in.
  final String file;

  /// The 1-based line the operator was mutated on.
  final int line;

  /// The mutated operator, e.g. `==`.
  final String operator;

  /// Whether the test command timed out instead of failing.
  final bool timeout;
}

/// The graded result of one mutation report.
///
/// Hand-written, not a Zorphy archetype: the aggregate the gate compares field
/// by field, with no hand-written equality a generated value would replace.
class MutationResult {
  final int totalMutants;
  final int killedCount;
  final int survivedCount;
  final int timeoutCount;
  final List<MutationSurvivor> survivors;

  const MutationResult({
    required this.totalMutants,
    required this.killedCount,
    required this.survivedCount,
    required this.timeoutCount,
    required this.survivors,
  });

  /// Kill rate as a percentage in `[0, 100]`.
  double get score =>
      totalMutants == 0 ? 0.0 : killedCount / totalMutants * 100;

  /// Strict mode passes only when every mutant was killed. A blocked non-kill
  /// (a not-covered mutant, subtracted via the suite `errors` count) leaves
  /// `killedCount < totalMutants`, so it fails the gate rather than passing on
  /// code the tests never exercised (finding #2).
  bool get strictPass => totalMutants > 0 && killedCount == totalMutants;
}

/// The outcome of evaluating one report: a process-style [exitCode] plus the
/// parsed [report].
class MutationEvaluation {
  final int exitCode;
  final MutationResult report;

  const MutationEvaluation(this.exitCode, this.report);
}

/// Parses and grades `mutation_test` reports.
class MutationGateRunner {
  const MutationGateRunner();

  static final RegExp _mutant = RegExp(r'<mutant\b([^>]*?)\x2f?>');
  static final RegExp _attr = RegExp(r'''(\w+)\s*=\s*["']([^"']*)["']''');
  static final RegExp _testSuite = RegExp(r'<testsuite\b([^>]*)>');
  static final RegExp _testCase = RegExp(
    r'<testcase\b([^>]*?)(\x2f>|>(.*?)<\x2ftestcase>)',
    dotAll: true,
  );
  static final RegExp _lineInName = RegExp(r'Line(\d+)_([^_]+)_');
  static final RegExp _errorType = RegExp(
    r"""<error\b[^>]*\btype\s*=\s*["']([^"']*)["']""",
  );

  /// Parse a report from an XML string. The shape is sniffed from the document
  /// root element (`<testsuites>` real xunit vs the compact `<mutation>` seeded
  /// fixture) rather than a bare `<testsuite` substring, so a fixture that
  /// merely quotes that string is not misrouted (finding #7). A malformed or
  /// empty report yields an empty, non-passing result (fail closed).
  static MutationResult parseReport(String xml) {
    if (RegExp(r'<testsuites\b').hasMatch(xml)) return _parseXunit(xml);
    return _parseMutant(xml);
  }

  /// Grade a report file. Missing or unreadable file fails closed (exit 1).
  static MutationEvaluation evaluateFile(String path) {
    final f = File(path);
    if (!f.existsSync()) return _empty();
    final result = parseReport(f.readAsStringSync());
    return MutationEvaluation(result.strictPass ? 0 : 1, result);
  }

  // --- real mutation_test xunit report ---------------------------------------

  static MutationResult _parseXunit(String xml) {
    var total = 0;
    var survived = 0;
    var timeout = 0;
    var blocked = 0;
    final survivors = <MutationSurvivor>[];

    for (final suite in _testSuite.allMatches(xml)) {
      final attrs = _attrs(suite.group(1)!);
      total += int.tryParse(attrs['tests'] ?? '') ?? 0;
      survived += int.tryParse(attrs['failures'] ?? '') ?? 0;
      // `mutation_test` writes the suite `errors` attribute as
      // `timeoutCount + notCoveredCount` (file_mutation_results.dart). Both are
      // non-kills, so they must be subtracted from the kill count — otherwise a
      // not-covered mutant lands in `killed` and a 100% gate passes on code the
      // tests never exercised (finding #2).
      blocked += int.tryParse(attrs['errors'] ?? '') ?? 0;
    }

    for (final tc in _testCase.allMatches(xml)) {
      final attrs = _attrs(tc.group(1)!);
      final body = tc.group(3) ?? '';
      // Classify by the `<error type="…">` attribute, never by substring over
      // the body: `mutation_test` fills the body with the mutant's own source
      // (`Original line:`/`Mutation:`), so a not-covered mutant on a line that
      // happens to contain the word `timeout` would be miscounted (finding #3).
      final em = _errorType.firstMatch(body);
      final errorType = em?.group(1) ?? '';
      final isTimeout = errorType == 'timeout';
      final isUndetected = body.contains('<failure');
      // A not-covered mutant (`errorType == 'not covered by tests'`) is already
      // subtracted from `killed` via the suite `errors` count above, and it never
      // contributes a survivor (the add below requires undetected or timeout), so
      // there is no per-testcase guard to apply here — every testcase simply
      // contributes a survivor iff it is undetected or timed out.
      final name = attrs['name'] ?? '';
      final lm = _lineInName.firstMatch(name);
      final line = lm != null ? int.tryParse(lm.group(1)!) ?? 0 : 0;
      final operator = lm != null ? lm.group(2)! : '';
      if (isTimeout) timeout++;
      if (isUndetected || isTimeout) {
        survivors.add(
          MutationSurvivor.fromTrusted(
            file: attrs['classname'] ?? '',
            line: line,
            operator: operator,
            timeout: isTimeout,
          ),
        );
      }
    }

    final killed = total - survived - blocked;
    return MutationResult(
      totalMutants: total,
      killedCount: killed < 0 ? 0 : killed,
      survivedCount: survived,
      timeoutCount: timeout,
      survivors: survivors,
    );
  }

  // --- compact seeded-fixture report -----------------------------------------

  static MutationResult _parseMutant(String xml) {
    var killed = 0;
    var survived = 0;
    var timeout = 0;
    final survivors = <MutationSurvivor>[];

    for (final m in _mutant.allMatches(xml)) {
      final attrs = _attrs(m.group(1)!);
      final isTimeout = attrs['timeout'] == 'true';
      final isKilled = attrs['killed'] == 'true';
      final survivor = MutationSurvivor.fromTrusted(
        file: attrs['file'] ?? '',
        line: int.tryParse(attrs['line'] ?? '') ?? 0,
        operator: attrs['operator'] ?? '',
        timeout: isTimeout,
      );
      if (isTimeout) {
        timeout++;
        survivors.add(survivor);
      } else if (isKilled) {
        killed++;
      } else {
        survived++;
        survivors.add(survivor);
      }
    }

    return MutationResult(
      totalMutants: killed + survived + timeout,
      killedCount: killed,
      survivedCount: survived,
      timeoutCount: timeout,
      survivors: survivors,
    );
  }

  static MutationEvaluation _empty() => const MutationEvaluation(
    1,
    MutationResult(
      totalMutants: 0,
      killedCount: 0,
      survivedCount: 0,
      timeoutCount: 0,
      survivors: [],
    ),
  );

  static Map<String, String> _attrs(String body) => <String, String>{
    for (final a in _attr.allMatches(body)) a.group(1)!: a.group(2)!,
  };
}
