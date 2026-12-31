// zci-manifest-check: ignore-file — migration codemod — names the v7 symbols it intentionally rewrites
/// The v7 -> v8 migration diagnostics (issue #555).
///
/// v7 removed a set of symbols with no deprecation shim, so an app that still
/// names one fails with an undefined-class error and no way forward. This
/// module carries the one table of removed symbols and their v8 replacements,
/// and a scanner that finds them through the analyzer AST (AGENTS.md rule 1:
/// never a regex over source, so a name in a comment or a string is not a hit).
/// `zfa migrate` and `zfa doctor` both render [LegacyMigrationFinding]s.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

/// One removed v7 symbol and the v8 symbol that replaces it.
final class LegacySymbolMigration {
  /// Creates a mapping entry.
  const LegacySymbolMigration({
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
  static const List<LegacySymbolMigration> all = <LegacySymbolMigration>[
    LegacySymbolMigration(
      v7: 'QueryParams',
      v8: 'ZfaQuery',
      hint: 'build a ZfaQuery<T> (or ZorphyFilter) for typed queries',
    ),
    LegacySymbolMigration(
      v7: 'UpdateParams',
      v8: 'ZorphyPatch',
      hint: 'updates are Zorphy patches: a ZorphyPatch or entity.copyWith',
    ),
    LegacySymbolMigration(
      v7: 'PackageModule',
      v8: 'ZfaModule',
      hint: 'modules are ZfaModule (id, dependsOn, configure, start, stop)',
    ),
    LegacySymbolMigration(
      v7: 'ZuraffaDIContainer',
      v8: 'AppComposition',
      hint: 'compose through AppComposition / AppCompositionFactory',
    ),
    LegacySymbolMigration(
      v7: 'CancelToken',
      v8: 'CancellationToken',
      hint: 'cancellation is CancellationToken, exposed through ZfaContext.cancellation',
    ),
    LegacySymbolMigration(
      v7: 'UnauthorizedFailure',
      v8: 'UnauthenticatedFailure',
      hint: 'the failure was renamed to UnauthenticatedFailure',
    ),
    LegacySymbolMigration(
      v7: 'Result.success',
      v8: 'Result.ok',
      hint: 'the success constructor is Result.ok',
    ),
    LegacySymbolMigration(
      v7: 'Result.failure',
      v8: 'Result.err',
      hint: 'the failure constructor is Result.err',
    ),
    LegacySymbolMigration(
      v7: 'GetIt.instance',
      v8: 'ZfaScope',
      hint: 'resolve from ZfaScope / ZfaContainer instead of GetIt',
    ),
    LegacySymbolMigration(
      v7: 'GetIt.I',
      v8: 'ZfaScope',
      hint: 'resolve from ZfaScope / ZfaContainer instead of GetIt',
    ),
  ];

  /// The entry for [symbol], or `null` when it is not a removed v7 symbol.
  static LegacySymbolMigration? forSymbol(String symbol) {
    for (final migration in all) {
      if (migration.v7 == symbol) return migration;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is LegacySymbolMigration &&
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
final class LegacyMigrationFinding {
  /// Creates a finding.
  const LegacyMigrationFinding({
    required this.path,
    required this.line,
    required this.migration,
  });

  /// The file, relative to the scan root.
  final String path;

  /// The 1-based line of the reference.
  final int line;

  /// The removed symbol and its replacement.
  final LegacySymbolMigration migration;

  /// The removed v7 symbol.
  String get v7 => migration.v7;

  /// The v8 replacement.
  String get v8 => migration.v8;

  @override
  bool operator ==(Object other) =>
      other is LegacyMigrationFinding &&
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
final class LegacyMigrationScanner {
  /// Creates a scanner.
  const LegacyMigrationScanner();

  /// Scans every `.dart` file under [root], recursively.
  ///
  /// Hidden directories (`.dart_tool`, `.git`, …), `build/` output and
  /// non-Dart files are skipped. The result is sorted by path, then line. A
  /// missing [root] scans nothing.
  List<LegacyMigrationFinding> scanDirectory(String root) {
    final directory = Directory(root);
    if (!directory.existsSync()) return const <LegacyMigrationFinding>[];
    final findings = <LegacyMigrationFinding>[];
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
  List<LegacyMigrationFinding> scanSource({
    required String path,
    required String source,
  }) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    final visitor = _LegacySymbolVisitor(path: path, lineInfo: parsed.lineInfo);
    parsed.unit.accept(visitor);
    return visitor.findings;
  }

  /// Every `.dart` file under [directory], sorted, skipping ignored trees.
  ///
  /// Ignore is decided on the path RELATIVE to [directory] — only the segments
  /// inside the scanned root — so a root that itself is `.` or sits under a
  /// `.worktrees/`/`build/` ancestor does not mark every file ignored.
  Iterable<String> _dartFiles(Directory directory) {
    final paths =
        directory
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .map((file) => file.path)
            .where((path) => path.endsWith('.dart'))
            .where(
              (path) => !isIgnoredRelativePath(
                p.relative(path, from: directory.path),
              ),
            )
            .toList()
          ..sort();
    return paths;
  }
}

/// Whether [relativePath] — a path relative to its scanned root — sits under a
/// hidden directory or `build/` output.
///
/// Only the segments inside the scanned root are checked (`0 ..
/// segments.length - 2`, the file name itself is never a directory), so a
/// leading `.` or an ancestor such as `.worktrees/` in the absolute path does
/// not mark every file under a root that itself starts with `.` as ignored.
bool isIgnoredRelativePath(String relativePath) {
  final segments = p.split(relativePath);
  for (var i = 0; i < segments.length - 1; i++) {
    final segment = segments[i];
    if (segment.startsWith('.') || segment == 'build') return true;
  }
  return false;
}

/// Records references to removed v7 symbols, once per symbol per line.
final class _LegacySymbolVisitor extends RecursiveAstVisitor<void> {
  _LegacySymbolVisitor({required this.path, required this.lineInfo});

  final String path;
  final LineInfo lineInfo;
  final List<LegacyMigrationFinding> findings = <LegacyMigrationFinding>[];
  final Set<String> _seen = <String>{};

  /// Records a removed symbol at [offset], then continues the traversal.
  ///
  /// The traversal runs first: every override below is an expression body
  /// delegating here, so the call is never a bare void statement the mutation
  /// gate's `removeVoidCall` rule can strip (a stripped call is a mutant whose
  /// only signal is a compile error in some shapes and none in others).
  void _record(String symbol, int offset, void Function() next) {
    next();
    final migration = LegacySymbolMigration.forSymbol(symbol);
    if (migration == null) return;
    final line = lineInfo.getLocation(offset).lineNumber;
    if (!_seen.add('$line:$symbol')) return;
    findings.add(
      LegacyMigrationFinding(path: path, line: line, migration: migration),
    );
  }

  // This analyzer version does not dispatch a NamedType's name as a
  // SimpleIdentifier: a type reference is only reachable here (the same
  // reason `BoundaryHygieneAuditor` overrides visitNamedType).
  @override
  void visitNamedType(NamedType node) =>
      _record(node.name.lexeme, node.offset, () => super.visitNamedType(node));

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // Only a bare identifier that is not part of a larger reference is a
    // symbol use. A dotted name is recorded whole by visitPrefixedIdentifier
    // and an invocation callee by visitMethodInvocation, so their parts must
    // not be recorded here — that is what false-positived on `obj.QueryParams`
    // and `obj.CancelToken()`. Declaration names and named-argument labels are
    // not SimpleIdentifier references in analyzer 14 (they are tokens/other
    // nodes), so they never reach this method.
    if (_isBareSymbolUse(node)) {
      _record(node.name, node.offset, () => super.visitSimpleIdentifier(node));
    }
  }

  /// Whether [node] is a bare identifier use of a symbol rather than one part
  /// of a larger dotted name or an invocation callee (both recorded whole by
  /// their own visitors).
  bool _isBareSymbolUse(SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is PrefixedIdentifier) return false;
    if (parent is MethodInvocation) return false;
    return true;
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) => _record(
    '${node.prefix.name}.${node.identifier.name}',
    node.offset,
    () => super.visitPrefixedIdentifier(node),
  );

  @override
  void visitConstructorName(ConstructorName node) => _record(
    _constructorDottedName(node),
    node.offset,
    () => super.visitConstructorName(node),
  );

  /// The dotted name a [ConstructorName] denotes, e.g. `Result.failure`.
  ///
  /// analyzer 14 folds a named constructor written with the `new` keyword into
  /// the type — the class lands in `importPrefix` and the constructor in
  /// `name` — so both shapes are reconstructed here. `type` is a [NamedType]
  /// for every ConstructorName in analyzer 14.
  String _constructorDottedName(ConstructorName node) {
    final type = node.type;
    final prefix = type.importPrefix?.toSource() ?? '';
    final typeName = type.name.lexeme;
    final classPrefix = prefix.replaceAll('.', '');
    final constructor = node.name?.name;
    final head = classPrefix.isEmpty ? typeName : '$classPrefix.$typeName';
    return constructor == null ? head : '$head.$constructor';
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier) {
      _record('${target.name}.${node.methodName.name}', node.offset, () {});
    } else if (target == null) {
      // An unqualified call: the callee is the whole expression (a bare
      // `CancelToken()`); visitMethodInvocation owns it so visitSimpleIdentifier
      // does not also record the name as a bare identifier.
      _record(node.methodName.name, node.offset, () {});
    }
    // Constructor calls are standalone ConstructorName nodes in analyzer 14
    // (not MethodInvocation targets, which cannot promote from `Expression?`),
    // so they are handled by visitConstructorName; a TypeLiteral target does
    // not occur in a method invocation either.
    super.visitMethodInvocation(node);
  }
}
