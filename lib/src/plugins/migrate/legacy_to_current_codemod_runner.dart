part of 'legacy_to_current_codemod.dart';

/// The v7 -> v8 codemod.
final class LegacyToCurrentCodemod {
  /// Creates a codemod.
  ///
  /// [zuraffaMajorVersion] is the major version of the `zuraffa` package the
  /// migrated app resolves (read from `.dart_tool/package_config.json` by the
  /// CLI). When it is `7`, every `package:zuraffa` import is also reported as
  /// `ZFA017`; `null` means the caller cannot resolve it and only the removed
  /// sub-library imports are handled.
  const LegacyToCurrentCodemod({this.zuraffaMajorVersion});

  /// The resolved `zuraffa` major version, or `null` when unknown.
  final int? zuraffaMajorVersion;

  /// Removed v7 `zuraffa` sub-library imports and their v8 home.
  ///
  /// v8 collapsed the v7 shards onto two public libraries: the runtime barrel
  /// `zuraffa.dart` and the test-only `zuraffa_testing.dart`.
  static const Map<String, String> importRewrites = <String, String>{
    'package:zuraffa/agent.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/zuraffa/agent.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/feature_flags.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/skin.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/zap.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/mock.dart': 'package:zuraffa/zuraffa_testing.dart',
    'package:zuraffa/simulation.dart': 'package:zuraffa/zuraffa_testing.dart',
  };

  /// Migrates one [source] at [path].
  ///
  /// A source that does not parse is returned unchanged with one `ZFA000`
  /// diagnostic per parser error: a file that does not parse cannot be
  /// proven, so it is never half-rewritten.
  LegacyToCurrentFileResult migrate({
    required String path,
    required String source,
  }) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    final lineInfo = parsed.lineInfo;
    if (parsed.errors.isNotEmpty) {
      return LegacyToCurrentFileResult(
        path: path,
        input: source,
        output: source,
        edits: const <LegacyToCurrentEdit>[],
        diagnostics: _sorted(<LegacyToCurrentDiagnostic>[
          for (final error in parsed.errors)
            LegacyToCurrentDiagnostic(
              rule: BoundaryRule.syntaxError,
              line: lineInfo.getLocation(error.offset).lineNumber,
              column: lineInfo.getLocation(error.offset).columnNumber,
              message: error.message,
            ),
        ]),
      );
    }
    final receivers = <String>{};
    parsed.unit.accept(_TokenReceiverCollector(receivers));
    final visitor = _LegacyToCurrentVisitor(
      path: path,
      source: source,
      lineInfo: lineInfo,
      tokenReceivers: receivers,
      zuraffaMajorVersion: zuraffaMajorVersion,
    );
    parsed.unit.accept(visitor);
    final edits = visitor.finalEdits();
    final diagnostics = _sorted(visitor.diagnostics);
    return LegacyToCurrentFileResult(
      path: path,
      input: source,
      output: _apply(source, edits),
      edits: edits,
      diagnostics: diagnostics,
    );
  }

  /// [diagnostics] sorted by position, then deduplicated.
  static List<LegacyToCurrentDiagnostic> _sorted(
    List<LegacyToCurrentDiagnostic> diagnostics,
  ) {
    final sorted = List<LegacyToCurrentDiagnostic>.of(diagnostics)
      ..sort((a, b) {
        final byLine = a.line.compareTo(b.line);
        if (byLine != 0) return byLine;
        final byColumn = a.column.compareTo(b.column);
        if (byColumn != 0) return byColumn;
        return a.code.compareTo(b.code);
      });
    final seen = <String>{};
    return <LegacyToCurrentDiagnostic>[
      for (final diagnostic in sorted)
        if (seen.add(
          '${diagnostic.code}:${diagnostic.line}:${diagnostic.column}:'
          '${diagnostic.message}',
        ))
          diagnostic,
    ];
  }

  /// Applies [edits] to [source].
  ///
  /// Edits are applied from the end so earlier offsets stay valid, and an edit
  /// overlapping one already applied (a nested span) is skipped: the outer
  /// edit owns the region.
  static String _apply(String source, List<LegacyToCurrentEdit> edits) {
    if (edits.isEmpty) return source;
    final unique = <LegacyToCurrentEdit>[];
    final seen = <String>{};
    for (final edit in edits) {
      if (seen.add('${edit.offset}:${edit.length}')) unique.add(edit);
    }
    // Keep the outermost span: an edit strictly inside a longer one is dropped
    // here, so the outer edit owns the region (a second migration pass, which
    // the command's drift exit invites, completes the inner rewrite).
    final outer = <LegacyToCurrentEdit>[
      for (final edit in unique)
        if (edit.length == 0 ||
            !unique.any(
              (other) =>
                  other.length > edit.length &&
                  other.offset <= edit.offset &&
                  other.end >= edit.end,
            ))
          edit,
    ];
    final ordered = outer
      ..sort((a, b) {
        final byOffset = b.offset.compareTo(a.offset);
        return byOffset != 0 ? byOffset : b.length.compareTo(a.length);
      });
    var buffer = source;
    var appliedStart = source.length + 1;
    for (final edit in ordered) {
      if (edit.end > appliedStart) continue;
      buffer =
          '${buffer.substring(0, edit.offset)}${edit.replacement}'
          '${buffer.substring(edit.end)}';
      appliedStart = edit.offset;
    }
    return buffer;
  }
}

/// A scope from which a name is visible, tracked so a `<prefix>.<name>`
/// reference is only provider API when no enclosing scope shadows [prefix].
class _PrefixScope {
  _PrefixScope(this.start, this.end);

  final int start;
  final int end;

  /// Whether a binding equal to the import prefix is declared inside.
  bool declaresPrefix = false;

  bool contains(int offset) => offset >= start && offset < end;
}

/// Collects the identifiers reached through an aliased import [prefix].
///
/// The codemod rewrites bare provider API names only, so every
/// `<prefix>.<name>` use the prefix still binds to that library is a residual
/// the import has to keep. Whether a use binds to the import is decided by
/// the scope stack, not by a flat name set: a local or parameter that shadows
/// the prefix inside one function is not a provider use (reporting it produced
/// a false `ZFA016` and left an unused import), while a library-scope
/// declaration equal to the prefix makes every use ambiguous, so all are
/// retained and reported rather than deleting the import silently.
///
/// Class members are deliberately not modeled as prefix-shadowing scopes: a
/// class field or method named like the prefix would risk treating a real
/// prefixed use as shadowed and dropping a needed import. Under-modeling a
/// scope fails toward retaining and flagging — the fail-closed direction —
/// where over-modeling would fail toward a silent deletion.
final class _PrefixedUseCollector extends RecursiveAstVisitor<void> {
  _PrefixedUseCollector(this.prefix, this.unit, this.source)
    : _libraryShadows = _declaresAtLibraryLevel(unit, prefix);

  final String prefix;
  final CompilationUnit unit;
  final String source;
  final Set<String> names = <String>{};

  final List<_PrefixScope> _scopes = <_PrefixScope>[];

  /// A library-scope declaration equal to the prefix shadows it for the whole
  /// library, so every reference is ambiguous: retain and report them all.
  final bool _libraryShadows;

  @override
  void visitBlock(Block node) {
    _scopes.add(_PrefixScope(node.offset, node.end));
    super.visitBlock(node);
    _scopes.removeLast();
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _scopes.add(_PrefixScope(node.offset, node.end));
    super.visitFunctionDeclaration(node);
    _scopes.removeLast();
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    _scopes.add(_PrefixScope(node.offset, node.end));
    super.visitFunctionExpression(node);
    _scopes.removeLast();
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _scopes.add(_PrefixScope(node.offset, node.end));
    super.visitMethodDeclaration(node);
    _scopes.removeLast();
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    _scopes.add(_PrefixScope(node.offset, node.end));
    super.visitConstructorDeclaration(node);
    _scopes.removeLast();
  }

  /// Marks the innermost scope as shadowing [prefix] — a local, parameter or
  /// other binding named like the alias hides it within that scope.
  void _shadowCurrentScope() {
    if (_scopes.isNotEmpty) _scopes.last.declaresPrefix = true;
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.name.lexeme == prefix) _shadowCurrentScope();
    super.visitVariableDeclaration(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    if (node.name?.lexeme == prefix) _shadowCurrentScope();
    super.visitRegularFormalParameter(node);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    if (node.name.lexeme == prefix) _shadowCurrentScope();
    super.visitFieldFormalParameter(node);
  }

  bool _isShadowed(int offset) =>
      !_libraryShadows &&
      _scopes.any((scope) => scope.declaresPrefix && scope.contains(offset));

  bool _reportsUse(int offset) => _libraryShadows || !_isShadowed(offset);

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == prefix && _reportsUse(node.offset)) {
      names.add(node.identifier.name);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier &&
        target.name == prefix &&
        _reportsUse(node.offset)) {
      // `p.ProviderScope(...)` — the prefix is the receiver, the callee is the
      // provider API (analyzer 14 models a prefixed constructor call this way).
      names.add(node.methodName.name);
    } else if (target is PrefixedIdentifier &&
        target.prefix.name == prefix &&
        _reportsUse(node.offset)) {
      // `p.Provider.of(...)` — the prefixed type is the receiver.
      names.add(target.identifier.name);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedType(NamedType node) {
    if (_isPrefixed(node) && _reportsUse(node.offset)) {
      names.add(node.name.lexeme);
    }
    super.visitNamedType(node);
  }

  /// True when [node] is referenced through [prefix] — the prefix text
  /// immediately precedes the type node (the analyzer's `NamedType` offset
  /// starts at the simple name, so the prefix is looked up behind it).
  bool _isPrefixed(NamedType node) {
    final before = node.offset - prefix.length - 1;
    return before >= 0 && source.startsWith('$prefix.', before);
  }
}

/// The top-level names declared in [unit] — every name of a multi-variable
/// declaration (`final a = 1, b = 2;`) included.
Set<String> _topLevelNames(CompilationUnit unit) {
  final names = <String>{};
  for (final declaration in unit.declarations) {
    if (declaration is ClassDeclaration) {
      names.add(declaration.namePart.typeName.lexeme);
    } else if (declaration is FunctionDeclaration) {
      names.add(declaration.name.lexeme);
    } else if (declaration is EnumDeclaration) {
      names.add(declaration.namePart.typeName.lexeme);
    } else if (declaration is TypeAlias) {
      names.add(declaration.name.lexeme);
    } else if (declaration is TopLevelVariableDeclaration) {
      for (final variable in declaration.variables.variables) {
        names.add(variable.name.lexeme);
      }
    }
  }
  return names;
}

/// Whether [unit] declares [name] at library scope, which shadows an import
/// prefix with that name everywhere.
///
/// Extensions are excluded on purpose: an extension name is not a prefix and
/// does not participate in `<prefix>.<name>` resolution, so it never shadows
/// an aliased import that way.
bool _declaresAtLibraryLevel(CompilationUnit unit, String name) =>
    _topLevelNames(unit).contains(name);
