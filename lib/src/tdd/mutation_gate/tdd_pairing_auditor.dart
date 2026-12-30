/// TDD file-pairing auditor — the up-front gate that fails any PR whose
/// `lib/src/` Dart file has no paired, asserting `test/<path>_test.dart`.
///
/// A "pair" for `lib/src/foo.dart` is `test/foo_test.dart` (the `lib/src/`
/// prefix is dropped, `_test.dart` is appended). Generated files
/// (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) are never required to pair.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'tdd_pairing_auditor.zorphy.dart';

/// How far a pairing violation blocks the gate.
enum PairingSeverity { high }

/// One pairing violation.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `PairingFinding`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $PairingFinding {
  /// A violation on [source] graded [severity] with a one-line [message].
  const $PairingFinding({
    required this.source,
    required this.severity,
    required this.message,
  });

  /// The repo-relative source file that failed to pair.
  final String source;

  /// How far the violation blocks the gate.
  final PairingSeverity severity;

  /// What is wrong with the pair, in one line.
  final String message;
}

/// The result of one audit pass; [ok] is true only when nothing was flagged.
///
/// Hand-written, not a Zorphy archetype: a positional-constructor result whose
/// [ok] is derived, with no hand-written equality to replace.
class PairingResult {
  final List<PairingFinding> findings;
  final int checked;

  const PairingResult(this.findings, this.checked);

  bool get ok => findings.isEmpty;
}

/// Scans `lib/src/` (or a changed-file set) and pairs each non-generated Dart
/// source with an asserting test file.
class TddPairingAuditor {
  final String repoRoot;

  const TddPairingAuditor({required this.repoRoot});

  /// Audit every non-generated Dart file under `lib/src/`.
  PairingResult auditAll() {
    final dir = Directory(p.join(repoRoot, 'lib', 'src'));
    if (!dir.existsSync()) return const PairingResult([], 0);
    final sources = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => p.relative(f.path, from: repoRoot))
        .where(_isAuditable)
        .toList();
    return _audit(sources);
  }

  /// Audit only the [changed] repo-relative paths that live under `lib/src/`.
  PairingResult auditChanged({required List<String> changed}) {
    final sources = changed.where(_isAuditable).toList();
    return _audit(sources);
  }

  PairingResult _audit(List<String> sources) {
    // A removed source is not an unpaired one: `git diff --name-only` keeps
    // deleted paths, and demanding a test for a file the author deliberately
    // deleted is a gate nobody can pass.
    final present = sources
        .where((s) => File(p.join(repoRoot, s)).existsSync())
        .toList();
    final findings = <PairingFinding>[];
    // Cache each paired test's parsed assertion verdict so a test shared by
    // several sources is AST-parsed once, not once per source (finding #8).
    final assertionCache = <String, bool>{};
    for (final source in present) {
      final testPath = pairedTestPath(source);
      final testFile = File(p.join(repoRoot, testPath));
      if (!testFile.existsSync()) {
        findings.add(
          PairingFinding.fromTrusted(
            source: source,
            severity: PairingSeverity.high,
            message: 'no paired test file (expected `$testPath`)',
          ),
        );
        continue;
      }
      final asserts = assertionCache.putIfAbsent(
        testPath,
        () => _asserts(testFile.readAsStringSync()),
      );
      if (!asserts) {
        findings.add(
          PairingFinding.fromTrusted(
            source: source,
            severity: PairingSeverity.high,
            message: 'paired test `$testPath` has no test()/group() assertion',
          ),
        );
      }
    }
    return PairingResult(findings, present.length);
  }

  /// `lib/src/foo.dart` -> `test/foo_test.dart`. Separators are normalized so
  /// a Windows-style path maps the same as a POSIX one (issue #2047).
  static String pairedTestPath(String source) {
    final norm = source.replaceAll(r'\', '/');
    final rel = p.relative(norm, from: p.join('lib', 'src'));
    final withoutExt = rel.replaceFirst(RegExp(r'\.dart$'), '');
    return p.join('test', '${withoutExt}_test.dart');
  }

  static bool _isAuditable(String path) {
    final norm = path.replaceAll(r'\', '/');
    return norm.startsWith('lib/src/') &&
        norm.endsWith('.dart') &&
        !_isGenerated(norm);
  }

  static bool _isGenerated(String path) => isGeneratedPart(path);

  /// AST-based: true when at least one real assertion call (`expect`,
  /// `expectLater`, `fail`, `verify`, `verifyNever`, `throwsA`) or `assert`
  /// statement is present. A bare `test`/`group`/`testWidgets` is a scaffold,
  /// never an assertion, and a file that does not parse cleanly returns false
  /// (fail closed) — matching `dartTestAsserts` in `lib/tdd_verify.dart` plus
  /// `throwsA` (issue #2047).
  static bool _asserts(String source) {
    final result = parseString(content: source, throwIfDiagnostics: false);
    // Fail closed: an unparseable file proves no assertion, so it must not
    // satisfy a pairing.
    if (result.errors.isNotEmpty) return false;
    const assertionCalls = {
      'expect',
      'expectLater',
      'fail',
      'verify',
      'verifyNever',
      'throwsA',
    };
    var found = false;
    void walk(AstNode node) {
      if (node is MethodInvocation &&
          assertionCalls.contains(node.methodName.name)) {
        found = true;
      }
      if (node is AssertStatement) found = true;
      for (final child in node.childEntities.whereType<AstNode>()) {
        walk(child);
      }
    }

    walk(result.unit);
    return found;
  }
}
