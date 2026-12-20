/// Locks the #838 hygiene cleanup: this package's hand-written sources hold no
/// `dynamic` type annotation and no bare `catch` clause.
///
/// `on Object catch` is deliberately not flagged: unlike a bare `catch`, it
/// names what it catches, so every remaining clause is an explicit decision at
/// a protocol boundary (MCP transports, CLI exit paths, generation
/// transactions), not an implicit catch-all. Tightening the gate to
/// `on Object` would first need a recorded exemption list for those sites.
///
/// `ZFA011` already forbids `dynamic` in audited project sources, but it is
/// exempt on the generator's own self-host tree (issue #143 scoping ruling), so
/// nothing stopped the exemption from growing into permanent debt. The
/// exemption is a migration window, not a verdict: this gate keeps the tree at
/// zero so lifting the exemption later needs no second cleanup.
///
/// Generated parts (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) are builder
/// output and exempt, exactly as they are from the boundary audit.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// An untyped catch inside an emitted code string: a closing brace followed
/// by `catch (`, with no `on <Type>` between them (issue #1165).
final RegExp _untypedCatchEmission = RegExp(r'}\s*catch\s*\(');

final class _HygieneVisitor extends RecursiveAstVisitor<void> {
  _HygieneVisitor({
    required this.path,
    required this.lineInfo,
    required this.findings,
  });

  final String path;
  final LineInfo lineInfo;
  final List<String> findings;

  int _line(int offset) => lineInfo.getLocation(offset).lineNumber;

  @override
  void visitNamedType(NamedType node) {
    if (node.name.lexeme == 'dynamic') {
      findings.add('$path:${_line(node.offset)}: dynamic type annotation');
    }
    super.visitNamedType(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    if (node.exceptionType == null) {
      findings.add('$path:${_line(node.offset)}: bare catch clause');
    }
    super.visitCatchClause(node);
  }
}

void main() {
  test(
    'no dynamic annotations or bare catches in hand-written lib sources',
    () {
      final findings = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (_generatedPart.hasMatch(entity.path)) continue;
        final parsed = parseString(
          content: entity.readAsStringSync(),
          path: entity.path,
          throwIfDiagnostics: false,
        );
        parsed.unit.accept(
          _HygieneVisitor(
            path: p.posix.joinAll(p.split(p.relative(entity.path))),
            lineInfo: parsed.lineInfo,
            findings: findings,
          ),
        );
      }
      expect(findings, isEmpty, reason: findings.join('\n'));
    },
  );

  test('no template emits an untyped catch clause', () {
    final offenders = <String>[];
    // Interpolations are stripped before matching: `${a(ref)} catch (` ends in
    // a `}` that closes the interpolation, not a block, and the clause after
    // it is typed (`on <interpolated type> catch`).
    final interpolation = RegExp(r'\$\{[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*');
    for (final entity in Directory('lib/src').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index].replaceAll(interpolation, '');
        if (_untypedCatchEmission.hasMatch(line)) {
          offenders.add('${entity.path}:${index + 1}: ${lines[index].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
