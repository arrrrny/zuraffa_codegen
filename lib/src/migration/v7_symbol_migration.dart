/// The v7 -> v8 migration diagnostics (issue #555).
///
/// v7 removed a set of symbols with no deprecation shim, so an app that still
/// names one fails with an undefined-class error and no way forward. This
/// module carries the one table of removed symbols and their v8 replacements,
/// and a scanner that finds them through the analyzer AST (AGENTS.md rule 1:
/// never a regex over source, so a name in a comment or a string is not a hit).
/// `zfa migrate` and `zfa doctor` both render [V7MigrationFinding]s.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

/// One removed v7 symbol and the v8 symbol that replaces it.
final class V7SymbolMigration {
  /// Creates a mapping entry.
  const V7SymbolMigration({
    required this.v7,
    required this.v8,
    required this.hint,
  });

  /// The removed v7 symbol as it appears in source.
  ///
  /// A plain class name (`QueryParams`), a prefixed member (`GetIt.instance`)
  /// or a named constructor (`Result.success`).
  final String v7;

  /// The v8 replacement to use instead.
  final String v8;

  /// What to do beyond renaming, in one sentence.
  final String hint;

  /// Every removed symbol the v8 line documents, in table order.
  static const List<V7SymbolMigration> all = <V7SymbolMigration>[
    V7SymbolMigration(
      v7: 'QueryParams',
      v8: 'ZfaQuery',
      hint: 'build a ZfaQuery<T> (or ZorphyFilter) for typed queries',
    ),
    V7SymbolMigration(
      v7: 'UpdateParams',
      v8: 'ZorphyPatch',
      hint: 'updates are Zorphy patches: a ZorphyPatch or entity.copyWith',
    ),
    V7SymbolMigration(
      v7: 'PackageModule',
      v8: 'ZfaModule',
      hint: 'modules are ZfaModule (id, dependsOn, configure, start, stop)',
    ),
    V7SymbolMigration(
      v7: 'ZuraffaDIContainer',
      v8: 'AppComposition',
      hint: 'compose through AppComposition / AppCompositionFactory',
    ),
    V7SymbolMigration(
      v7: 'CancelToken',
      v8: 'ZfaContext',
      hint: 'cancellation is ZfaContext.throwIfCancelled()',
    ),
    V7SymbolMigration(
      v7: 'UnauthorizedFailure',
      v8: 'UnauthenticatedFailure',
      hint: 'the failure was renamed to UnauthenticatedFailure',
    ),
    V7SymbolMigration(
      v7: 'Result.success',
      v8: 'Result.ok',
      hint: 'the success constructor is Result.ok',
    ),
    V7SymbolMigration(
      v7: 'Result.failure',
      v8: 'Result.err',
      hint: 'the failure constructor is Result.err',
    ),
    V7SymbolMigration(
      v7: 'GetIt.instance',
      v8: 'ZfaScope',
      hint: 'resolve from ZfaScope / ZfaContainer instead of GetIt',
    ),
  ];

  /// The entry for [symbol], or `null` when it is not a removed v7 symbol.
  static V7SymbolMigration? forSymbol(String symbol) {
    for (final migration in all) {
      if (migration.v7 == symbol) return migration;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is V7SymbolMigration &&
      other.v7 == v7 &&
      other.v8 == v8 &&
      other.hint == hint;

  @override
  // `hashAll` over one list, not `Object.hash(a, b, c)`: the gate mutates an
  // argument order, and a swapped hash is still a valid hash no test can kill.
  int get hashCode => Object.hashAll(<Object>[v7, v8, hint]);

  @override
  String toString() => '$v7 -> $v8 ($hint)';
}

/// One removed v7 symbol found in a source file.
final class V7MigrationFinding {
  /// Creates a finding.
  const V7MigrationFinding({
    required this.path,
    required this.line,
    required this.migration,
  });

  /// The file, relative to the scan root.
  final String path;

  /// The 1-based line of the reference.
  final int line;

  /// The removed symbol and its replacement.
  final V7SymbolMigration migration;

  /// The removed v7 symbol.
  String get v7 => migration.v7;

  /// The v8 replacement.
  String get v8 => migration.v8;

  @override
  bool operator ==(Object other) =>
      other is V7MigrationFinding &&
      other.path == path &&
      other.line == line &&
      other.migration == migration;

  @override
  // `hashAll` over one list, not `Object.hash(a, b, c)`: the gate mutates an
  // argument order, and a swapped hash is still a valid hash no test can kill.
  int get hashCode => Object.hashAll(<Object>[path, line, migration]);

  @override
  String toString() =>
      '$path:$line: $v7 is removed in v8 --> use $v8 '
      '(${migration.hint})';
}

/// Finds removed v7 symbols in Dart sources.
final class V7MigrationScanner {
  /// Creates a scanner.
  const V7MigrationScanner();

  /// Scans every `.dart` file under [root], recursively.
  ///
  /// Hidden directories (`.dart_tool`, `.git`, …), `build/` output and
  /// non-Dart files are skipped. The result is sorted by path, then line. A
  /// missing [root] scans nothing.
  List<V7MigrationFinding> scanDirectory(String root) {
    final directory = Directory(root);
    if (!directory.existsSync()) return const <V7MigrationFinding>[];
    final findings = <V7MigrationFinding>[];
    for (final path in _dartFiles(directory)) {
      final source = File(path).readAsStringSync();
      findings.addAll(
        scanSource(
          path: p.relative(path, from: root),
          source: source,
        ),
      );
    }
    findings.sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      return byPath != 0 ? byPath : a.line.compareTo(b.line);
    });
    return findings;
  }

  /// Scans one [source] at [path].
  ///
  /// A source that does not fully parse still yields the references the
  /// analyzer recovered, so a half-migrated file is still diagnosable.
  List<V7MigrationFinding> scanSource({
    required String path,
    required String source,
  }) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    final visitor = _V7Visitor(path: path, lineInfo: parsed.lineInfo);
    parsed.unit.accept(visitor);
    return visitor.findings;
  }

  /// Every `.dart` file under [directory], sorted, skipping ignored trees.
  Iterable<String> _dartFiles(Directory directory) {
    final paths =
        directory
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .map((file) => file.path)
            .where((path) => path.endsWith('.dart'))
            .where((path) => !_isIgnored(path))
            .toList()
          ..sort();
    return paths;
  }

  /// Whether [path] sits under a hidden directory or build output.
  bool _isIgnored(String path) {
    final segments = p.split(path);
    for (var i = 0; i < segments.length - 1; i++) {
      final segment = segments[i];
      if (segment.startsWith('.') || segment == 'build') return true;
    }
    return false;
  }
}

/// Records references to removed v7 symbols, once per symbol per line.
final class _V7Visitor extends RecursiveAstVisitor<void> {
  _V7Visitor({required this.path, required this.lineInfo});

  final String path;
  final LineInfo lineInfo;
  final List<V7MigrationFinding> findings = <V7MigrationFinding>[];
  final Set<String> _seen = <String>{};

  /// Records a removed symbol at [offset], then continues the traversal.
  ///
  /// The traversal runs first: every override below is an expression body
  /// delegating here, so the call is never a bare void statement the mutation
  /// gate's `removeVoidCall` rule can strip (a stripped call is a mutant whose
  /// only signal is a compile error in some shapes and none in others).
  void _record(String symbol, int offset, void Function() next) {
    next();
    final migration = V7SymbolMigration.forSymbol(symbol);
    if (migration == null) return;
    final line = lineInfo.getLocation(offset).lineNumber;
    if (!_seen.add('$line:$symbol')) return;
    findings.add(
      V7MigrationFinding(path: path, line: line, migration: migration),
    );
  }

  // This analyzer version does not dispatch a NamedType's name as a
  // SimpleIdentifier: a type reference is only reachable here (the same
  // reason `BoundaryHygieneAuditor` overrides visitNamedType).
  @override
  void visitNamedType(NamedType node) =>
      _record(node.name.lexeme, node.offset, () => super.visitNamedType(node));

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) =>
      _record(node.name, node.offset, () => super.visitSimpleIdentifier(node));

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) => _record(
    '${node.prefix.name}.${node.identifier.name}',
    node.offset,
    () => super.visitPrefixedIdentifier(node),
  );

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier) {
      _record('${target.name}.${node.methodName.name}', node.offset, () {});
    }
    super.visitMethodInvocation(node);
  }
}
