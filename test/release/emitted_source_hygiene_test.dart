/// Locks the #1188 emission hygiene: no emitter hand-writes a bare
/// `catch (` clause or a `dynamic` type annotation into the code it generates.
///
/// The AST hygiene gate (`hand_written_source_hygiene_test.dart`) reads this
/// package's own syntax, so it never sees a violation that lives inside a
/// string literal the generator emits later. This gate reads the literals
/// themselves: every string in a hand-written `lib/` source is concatenated
/// the way the emitter concatenates it (adjacent strings joined, interpolation
/// text kept) and scanned for
///
/// - a `catch (` with no `on <Type>` clause before it, and
/// - the `dynamic` type keyword.
///
/// Sites that predate this gate and sit outside #1188's named blast radius are
/// listed in [_allowed] with the reason they are tolerated. Every entry must
/// still be matched: a stale entry fails the gate, so the list stays a record
/// of real sites, never a blanket exemption. A new violation anywhere else
/// fails until it is either fixed or added here with a reason.
///
/// Generated parts (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) are builder
/// output and exempt, exactly as they are from the boundary audit.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');
final RegExp _catchCall = RegExp(r'catch\s*\(');
final RegExp _onClauseBefore = RegExp(
  r'\bon\s+[A-Za-z_$][\w$]*(?:\s*<[^;{}()]*>)?\??\s*$',
);
final RegExp _dynamicWord = RegExp(r'\bdynamic\b');

/// A placeholder a `$expression` interpolates to, so an interpolated type name
/// still reads as an `on <Type>` clause and an interpolated body is not
/// mistaken for a bare catch.
const String _interpolated = 'ZfaInterpolated';

enum _Kind { dynamicAnnotation, bareCatch }

/// One tolerated finding: the file it lives in, what identifies it, and why.
final class _Allowed {
  /// A `dynamic` finding is tolerated only when the whole literal equals
  /// [needle] — a second `dynamic` added to the same literal is a new finding.
  _Allowed.dynamic({
    required this.path,
    required String literal,
    required this.reason,
  }) : kind = _Kind.dynamicAnnotation,
       needle = literal;

  /// A bare-catch finding is tolerated when the literal contains [needle]; the
  /// needle keeps the leading `}` so an `on <Type> catch` never matches it.
  _Allowed.bareCatch({
    required this.path,
    required String clause,
    required this.reason,
  }) : kind = _Kind.bareCatch,
       needle = clause;

  final String path;
  final _Kind kind;
  final String needle;
  final String reason;
  bool matched = false;

  bool tolerates(String literal, _Kind finding) =>
      finding == kind &&
      (kind == _Kind.dynamicAnnotation
          // The unit is the literal: one entry records that literal, and a
          // second keyword inside it is the same non-emission wording.
          ? literal == needle
          // A catch entry is consumed by exactly one occurrence, so two
          // identical clauses need two entries.
          : !matched && literal.contains(needle));
}

List<_Allowed> _allowedEntries() => <_Allowed>[
  _Allowed.dynamic(
    path: 'lib/src/core/dart_reserved_words.dart',
    literal: 'dynamic',
    reason: 'the Dart reserved-word table itself',
  ),
  _Allowed.dynamic(
    path: 'lib/src/core/builder/patterns/skin_patterns.dart',
    literal: 'dynamic',
    reason: 'the Dart reserved-word table itself',
  ),
  _Allowed.dynamic(
    path: 'lib/src/graphql/mapping/dart_type_namer.dart',
    literal: 'dynamic',
    reason: 'the GraphQL reserved-word table itself',
  ),
  _Allowed.dynamic(
    path: 'lib/src/graphql/types/graphql_type.dart',
    literal: 'dynamic',
    reason:
        'unknown GraphQL scalar fallback type — pre-existing emission, out of '
        "#1188's named blast radius",
  ),
  _Allowed.dynamic(
    path: 'lib/src/dda/compiler/ast_scanner.dart',
    literal: 'dynamic',
    reason:
        'fallback type for a decorator field declared without one — '
        "pre-existing, out of #1188's named blast radius",
  ),
  _Allowed.dynamic(
    path: 'lib/src/core/ast/entity_field_resolver.dart',
    literal: 'dynamic',
    reason:
        'fallback type for a fixture field declared without one — '
        "pre-existing, out of #1188's named blast radius",
  ),
  _Allowed.dynamic(
    path: 'lib/src/plugins/agent_tools/agent_tool_emitter_support.dart',
    literal: 'dynamic',
    reason: 'a nullability comparison, not an emission',
  ),
  _Allowed.dynamic(
    path: 'lib/src/proof/boundary_visitors.dart',
    literal: 'dynamic',
    reason: "the ZFA011 detector's own comparison, not an emission",
  ),
  _Allowed.dynamic(
    path: 'lib/src/proof/boundary_visitors.dart',
    literal: 'Untyped `Map<String, dynamic>` / `dynamic` type',
    reason: "the ZFA011 diagnostic message's own wording",
  ),
  _Allowed.dynamic(
    path: 'lib/src/proof/boundary_visitors.dart',
    literal: 'Untyped `dynamic` type annotation',
    reason: "the ZFA011 diagnostic message's own wording",
  ),
  _Allowed.dynamic(
    path: 'lib/src/proof/boundary_rules.dart',
    literal:
        'replace dynamic with Object? and decode payloads with '
        '<Model>.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()',
    reason: "the ZFA011 fix hint's own wording",
  ),
  _Allowed.bareCatch(
    path: 'lib/src/plugins/platform/platform_method_channel.dart',
    clause: '} catch (_) {',
    reason:
        'pre-existing emission in a plugin emitter, out of #1188\'s named '
        'blast radius (the issue names only the flutter_navigation emitters)',
  ),
  _Allowed.bareCatch(
    path: 'lib/src/plugins/browser_rpc/browser_rpc_runtime_emitters.dart',
    clause: '} catch (error) {',
    reason:
        'pre-existing emission in a plugin emitter, out of #1188\'s named '
        'blast radius (the issue names only the flutter_navigation emitters)',
  ),
  _Allowed.bareCatch(
    path: 'lib/src/plugins/browser_rpc/browser_rpc_runtime_emitters.dart',
    clause: '} catch (error) {',
    reason:
        'pre-existing emission in a plugin emitter, out of #1188\'s named '
        'blast radius (the issue names only the flutter_navigation emitters)',
  ),
  _Allowed.bareCatch(
    path: 'lib/src/core/builder/factories/route_navigation_adapter.dart',
    clause: '} catch (error, stackTrace) {',
    reason:
        'pre-existing emission in a builder factory, out of #1188\'s named '
        'blast radius (the issue names only the flutter_navigation emitters)',
  ),
];

String _textOf(StringLiteral literal) => switch (literal) {
  SimpleStringLiteral() => literal.value,
  StringInterpolation() =>
    literal.elements
        .map(
          (element) =>
              element is InterpolationString ? element.value : _interpolated,
        )
        .join(),
  AdjacentStrings() => literal.strings.map(_textOf).join(),
};

final class _EmittedTextVisitor extends RecursiveAstVisitor<void> {
  _EmittedTextVisitor({required this.report});

  final void Function(String text, int offset) report;

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    report(node.strings.map(_textOf).join(), node.offset);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    report(node.value, node.offset);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    report(_textOf(node), node.offset);
    // The placeholder-joined text hides every literal nested inside an
    // interpolation expression (`'${flag ? 'dynamic' : 'Object?'}'`), so the
    // expressions are visited too and their literals reported on their own.
    super.visitStringInterpolation(node);
  }
}

/// Scans one source file's string literals and returns the findings the gate
/// reports for it, consuming the matching entries of [allowed].
List<String> _scanSource(String path, String content, List<_Allowed> allowed) {
  final findings = <String>[];
  final parsed = parseString(
    content: content,
    path: path,
    throwIfDiagnostics: false,
  );

  void record(String text, int offset, _Kind kind, int matchStart) {
    final line = parsed.lineInfo.getLocation(offset + matchStart).lineNumber;
    final entry = allowed
        .where((candidate) => candidate.path == path)
        .where((candidate) => candidate.tolerates(text, kind))
        .firstOrNull;
    if (entry != null) {
      entry.matched = true;
      return;
    }
    findings.add(switch (kind) {
      _Kind.bareCatch => '$path:$line: bare catch clause in emitted source',
      _Kind.dynamicAnnotation =>
        '$path:$line: dynamic type annotation in emitted source',
    });
  }

  void scan(String text, int offset) {
    for (final match in _catchCall.allMatches(text)) {
      if (_onClauseBefore.hasMatch(text.substring(0, match.start))) {
        continue;
      }
      record(text, offset, _Kind.bareCatch, match.start);
    }
    for (final match in _dynamicWord.allMatches(text)) {
      record(text, offset, _Kind.dynamicAnnotation, match.start);
    }
  }

  parsed.unit.accept(_EmittedTextVisitor(report: scan));
  return findings;
}

void main() {
  test('no emitted bare catch or dynamic type annotation in lib sources', () {
    final allowed = _allowedEntries();
    final findings = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (_generatedPart.hasMatch(entity.path)) continue;
      final path = p.posix.joinAll(p.split(p.relative(entity.path)));
      findings.addAll(_scanSource(path, entity.readAsStringSync(), allowed));
    }

    final stale = allowed
        .where((entry) => !entry.matched)
        .map(
          (entry) =>
              '${entry.path}: allowlisted ${entry.needle} no longer occurs '
              '(${entry.reason})',
        );
    expect(
      findings,
      isEmpty,
      reason:
          'emitted source must name its catch type (`on Object catch`) and '
          'use `Object?` instead of `dynamic`:\n${findings.join('\n')}',
    );
    expect(
      stale,
      isEmpty,
      reason: 'remove stale entries from _allowed:\n${stale.join('\n')}',
    );
  });

  test('a literal nested inside an interpolation is scanned', () {
    const source = "final emitted = '\${flag ? 'dynamic' : 'Object?'}';";
    expect(
      _scanSource('fixture.dart', source, <_Allowed>[]),
      contains('fixture.dart:1: dynamic type annotation in emitted source'),
    );
  });

  test('an on Object? clause is not a bare catch', () {
    const source = "final emitted = '} on Object? catch (error) {';";
    expect(_scanSource('fixture.dart', source, <_Allowed>[]), isEmpty);
  });

  test('a bare catch is still reported', () {
    const source = "final emitted = '} catch (error) {';";
    expect(_scanSource('fixture.dart', source, <_Allowed>[]), [
      'fixture.dart:1: bare catch clause in emitted source',
    ]);
  });
}
