// zci-manifest-check: ignore-file — migration codemod — names the v7 symbols it intentionally rewrites
/// The v7 -> v8 analyzer-AST codemod (arrrrny/zuraffa_codegen#741).
///
/// Mirrors `zorphy`'s `migrate_v3`: the transform is span-based over the
/// analyzer's parse tree, so only the matched spans are replaced and file
/// order, comments and unrelated code survive byte-for-byte.
///
/// It rewrites what has an exact v8 equivalent:
///
///  * a removed v7 `zuraffa` sub-library import onto the v8 barrel;
///  * `CancelToken` -> `CancellationToken` (the v8 token `zuraffa_core`
///    exports), `.createChild()` -> `.newChild()` and `.cancelReason` ->
///    `.reason`;
///  * `Provider.of<T>(context)` / `context.watch<T>()` ->
///    `ZfaScope.of<T>(context)`, `context.read<T>()` / a `listen: false`
///    lookup -> a non-subscribing `getInheritedWidgetOfExactType` read, and a
///    `Provider<T>(value:)` / `Provider.value` / unused-context
///    `Provider<T>(create:)` onto `ZfaScope<T>(value:)`.
///
/// Everything else v7 left behind is reported with the exact `ZFA0NN` code
/// and `--> fix:` hint the proof auditor uses ([BoundaryRule] is the single
/// source of truth, so the codemod and `zfa proof check` cannot drift):
/// `ZFA013` Hive persistence descriptors, `ZFA016` remaining `get_it` /
/// `provider` locators and notifier reactivity, and `ZFA017` remaining v7
/// cancellation and 7.x `zuraffa` imports.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../../proof/boundary_hygiene_auditor.dart';
import 'legacy_to_current_models.dart';

export 'legacy_to_current_models.dart';

part 'legacy_to_current_rewrites.dart';
part 'legacy_to_current_codemod_runner.dart';

/// The single-pass rewriting visitor.
final class _LegacyToCurrentVisitor extends RecursiveAstVisitor<void> {
  _LegacyToCurrentVisitor({
    required this.path,
    required this.source,
    required this.lineInfo,
    required this.tokenReceivers,
    required this.zuraffaMajorVersion,
  });

  final String path;
  final String source;
  final LineInfo lineInfo;
  final Set<String> tokenReceivers;
  final int? zuraffaMajorVersion;

  final List<LegacyToCurrentEdit> _edits = <LegacyToCurrentEdit>[];
  final List<LegacyToCurrentDiagnostic> diagnostics =
      <LegacyToCurrentDiagnostic>[];

  ImportDirective? _providerImport;
  ImportDirective? _getItImport;
  String? _providerPrefix;
  bool _hasZfaFlutterImport = false;
  int _providerFlagged = 0;
  int _getItSites = 0;
  int _getItMigrated = 0;
  final List<(int, int)> _rewrittenSpans = <(int, int)>[];
  bool _usesZfaScope = false;
  int _importInsertOffset = -1;
  LibraryDirective? _libraryDirective;
  bool _isPartOf = false;

  /// The edits plus the import bookkeeping computed after the traversal.
  List<LegacyToCurrentEdit> finalEdits() {
    final edits = List<LegacyToCurrentEdit>.of(_edits);
    final getItImport = _getItImport;
    if (getItImport != null && _getItSites > _getItMigrated) {
      _diagnose(
        BoundaryRule.v7Locator,
        getItImport.offset,
        'import "package:get_it/get_it.dart" (v7 service locator)',
      );
    }
    if (getItImport != null && _getItSites == _getItMigrated) {
      edits.add(
        LegacyToCurrentEdit(
          offset: getItImport.offset,
          length: getItImport.length,
          replacement: '',
          line: _lineOf(getItImport.offset),
          reason: 'package:get_it import removed (every read was migrated)',
        ),
      );
    }
    final providerImport = _providerImport;
    if (providerImport != null && _providerFlagged > 0) {
      _diagnose(
        BoundaryRule.v7Locator,
        providerImport.offset,
        'import "package:provider/provider.dart" (v7 reactivity)',
      );
    }
    // `_providerFlagged` only counts the shapes this visitor knows; a provider
    // API it does not (`MultiProvider`, `ProxyProvider2`, `Consumer3`, …)
    // would otherwise lose the import and stop compiling with no report.
    final residualProviderSymbols =
        providerImport != null && _providerFlagged == 0
        ? _residualProviderSymbols()
        : const <String>[];
    if (residualProviderSymbols.isNotEmpty) {
      _diagnose(
        BoundaryRule.v7Locator,
        providerImport!.offset,
        'import "package:provider/provider.dart" still backs '
        '${residualProviderSymbols.join(', ')}',
      );
    }
    // An aliased provider import is flagged through its prefix, not just the
    // known symbol list: an API the list does not name (`p.ProviderScope`)
    // would otherwise lose the import silently. A `<prefix>.<name>` use the
    // codemod cannot rewrite keeps the import and is reported — unless a
    // scope encloses a local or parameter that shadows the prefix, in which
    // case it is not provider API; a library-scope name equal to the prefix
    // is ambiguous, so every use is retained and reported (fail-closed).
    final residualPrefixedUses =
        providerImport != null && _providerPrefix != null
        ? _residualPrefixedUses(_providerPrefix!)
        : const <String>[];
    if (residualPrefixedUses.isNotEmpty) {
      _diagnose(
        BoundaryRule.v7Locator,
        providerImport!.offset,
        'import "package:provider/provider.dart" as $_providerPrefix still '
        'backs ${residualPrefixedUses.join(', ')}',
      );
    }
    if (providerImport != null &&
        _providerFlagged == 0 &&
        residualProviderSymbols.isEmpty &&
        residualPrefixedUses.isEmpty) {
      final keep = _usesZfaScope && !_hasZfaFlutterImport;
      edits.add(
        LegacyToCurrentEdit(
          offset: providerImport.offset,
          length: providerImport.length,
          replacement: keep
              ? "import 'package:zuraffa_flutter/zuraffa_flutter.dart';"
              : '',
          line: _lineOf(providerImport.offset),
          reason: keep
              ? 'package:provider replaced by zuraffa_flutter'
              : 'package:provider import removed (every use was migrated)',
        ),
      );
    } else if (_usesZfaScope && !_hasZfaFlutterImport) {
      final anchor = _importInsertOffset >= 0
          ? _importInsertOffset
          : _libraryDirective == null
          ? (_isPartOf ? -1 : 0)
          : _lineStartAfter(_libraryDirective!.end);
      if (anchor >= 0) {
        edits.add(
          LegacyToCurrentEdit(
            offset: anchor,
            length: 0,
            replacement:
                "import 'package:zuraffa_flutter/zuraffa_flutter.dart';\n",
            line: _lineOf(anchor),
            reason: 'zuraffa_flutter import added for ZfaScope',
          ),
        );
      }
      // No anchor: a `part of` file takes no imports, so the insertion is
      // refused rather than injected where Dart rejects it.
    }
    edits.sort((a, b) => a.offset.compareTo(b.offset));
    return edits;
  }

  int _lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;

  /// The provider API names the rewritten source still references, sorted.
  ///
  /// The rewrites are applied to a copy of the source and the result is
  /// re-parsed: a symbol that survived an edit is exactly what keeps the
  /// provider import alive. An unparseable result keeps it too — nothing can
  /// be proven gone from a file that does not parse.
  List<String> _residualProviderSymbols() {
    final migrated = LegacyToCurrentCodemod._apply(source, _edits);
    final parsed = parseString(content: migrated, throwIfDiagnostics: false);
    if (parsed.errors.isNotEmpty) return const <String>['<unparseable source>'];
    final collector = _ProviderSymbolCollector();
    parsed.unit.accept(collector);
    return collector.names.toList()..sort();
  }

  /// Collects the identifiers reached through an aliased provider import
  /// [prefix], by re-parsing the migrated source.
  ///
  /// A `<prefix>.<name>` use is provider API only when no scope enclosing it
  /// declares [prefix]: a local or parameter that shadows the prefix inside
  /// one function is not a provider use, and the aliased import stays out of
  /// the residual for it. A library-scope declaration equal to [prefix] makes
  /// every use ambiguous, so all of them are retained and reported — the
  /// aliased import is never dropped on a bare-only fallback (the
  /// alias-ambiguity finding on this file).
  List<String> _residualPrefixedUses(String prefix) {
    final migrated = LegacyToCurrentCodemod._apply(source, _edits);
    final parsed = parseString(content: migrated, throwIfDiagnostics: false);
    if (parsed.errors.isNotEmpty) return const <String>['<unparseable source>'];
    final collector = _PrefixedUseCollector(prefix, parsed.unit, migrated);
    parsed.unit.accept(collector);
    return collector.names.toList()..sort();
  }

  void _diagnose(BoundaryRule rule, int offset, String message) {
    final location = lineInfo.getLocation(offset);
    diagnostics.add(
      LegacyToCurrentDiagnostic(
        rule: rule,
        line: location.lineNumber,
        column: location.columnNumber,
        message: message,
      ),
    );
  }

  void _rewrite(AstNode node, String replacement, String reason) =>
      _rewriteSpan(
        offset: node.offset,
        length: node.length,
        replacement: replacement,
        reason: reason,
      );

  String _span(AstNode node) => source.substring(node.offset, node.end);

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    _importInsertOffset = _lineStartAfter(node.end);
    if (uri == 'package:provider/provider.dart') {
      _providerImport = node;
      _providerPrefix = node.prefix?.name;
    }
    if (uri == 'package:get_it/get_it.dart') {
      _getItImport = node;
    }
    if (uri == 'package:zuraffa_flutter/zuraffa_flutter.dart') {
      _hasZfaFlutterImport = true;
    }
    if (uri != null) {
      final rewritten = LegacyToCurrentCodemod.importRewrites[uri];
      if (rewritten != null) {
        _rewrite(
          node.uri,
          "'$rewritten'",
          'v7 zuraffa import $uri -> $rewritten',
        );
      }
      if (zuraffaMajorVersion == 7 && uri.startsWith('package:zuraffa')) {
        _diagnose(
          BoundaryRule.v7Cancellation,
          node.offset,
          'import "$uri" resolves from a 7.x zuraffa package',
        );
      }
    }
    super.visitImportDirective(node);
  }

  @override
  void visitLibraryDirective(LibraryDirective node) {
    _libraryDirective = node;
    super.visitLibraryDirective(node);
  }

  @override
  void visitPartDirective(PartDirective node) {
    // A `part of` file takes no imports; the insertion anchor is refused.
    _isPartOf = true;
    super.visitPartDirective(node);
  }

  /// The offset just past the line terminator after [offset] — the start of
  /// the next line, where a new import is inserted so it stays on its own line
  /// instead of concatenating onto the directive it follows.
  int _lineStartAfter(int offset) {
    var cursor = offset;
    if (cursor < source.length && source[cursor] == '\r') {
      cursor++;
      if (cursor < source.length && source[cursor] == '\n') cursor++;
    } else if (cursor < source.length && source[cursor] == '\n') {
      cursor++;
    }
    return cursor;
  }

  @override
  void visitNamedType(NamedType node) {
    final name = node.name.lexeme;
    if (name == 'CancelToken') {
      _rewriteToken(
        node.name,
        'CancellationToken',
        'CancelToken -> CancellationToken',
      );
    } else if (name == 'HiveCePersistenceDescriptor') {
      _diagnose(
        BoundaryRule.noHivePersistence,
        node.offset,
        'HiveCePersistenceDescriptor is permanently out of scope',
      );
    } else if (name == 'ChangeNotifier' || name == 'ValueNotifier') {
      final inPresentation = path
          .replaceAll(r'\', '/')
          .split('/')
          .contains('presentation');
      if (!inPresentation) {
        _providerFlagged++;
        _diagnose(
          BoundaryRule.v7Locator,
          node.offset,
          '$name reactivity outside presentation/',
        );
      }
    }
    super.visitNamedType(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final method = node.methodName.name;
    final receiver = _receiverName(node.target);

    if (_migrateGetItRead(node)) {
      super.visitMethodInvocation(node);
      return;
    }
    if (method == 'hiveCe') {
      _diagnose(
        BoundaryRule.noHivePersistence,
        node.offset,
        'ZfaPersistenceDescriptor.hiveCe(...) is permanently out of scope',
      );
    }
    if (receiver == null) {
      switch (method) {
        case 'CancelToken':
          _rewrite(
            node.methodName,
            'CancellationToken',
            'CancelToken -> CancellationToken',
          );
        case 'Provider':
          _migrateProviderNode(
            node: node,
            typeArguments: node.typeArguments?.arguments,
            arguments: node.argumentList.arguments,
            isValueConstructor: false,
          );
        case 'ChangeNotifierProvider' ||
            'Consumer' ||
            'Selector' ||
            'ValueListenableBuilder':
          _providerFlagged++;
          _diagnose(
            BoundaryRule.v7Locator,
            node.offset,
            '$method has no mechanical v8 equivalent',
          );
      }
    } else {
      if (tokenReceivers.contains(receiver)) {
        _migrateTokenMember(node, receiver);
      }
      switch (receiver) {
        case 'context':
          _migrateContextMember(node, method);
        case 'Provider':
          if (method == 'of') _migrateProviderOf(node);
          if (method == 'value') {
            _migrateProviderNode(
              node: node,
              typeArguments: node.typeArguments?.arguments,
              arguments: node.argumentList.arguments,
              isValueConstructor: true,
            );
          }
        case 'GetIt':
          _diagnose(
            BoundaryRule.v7Locator,
            node.offset,
            'GetIt.$method(...) (v7 service locator)',
          );
        case 'CancelToken':
          _diagnose(
            BoundaryRule.v7Cancellation,
            node.offset,
            'CancelToken.$method(...) has no v8 equivalent',
          );
      }
    }
    super.visitMethodInvocation(node);
  }

  /// Rewrites `GetIt.instance.get<T>()` / `GetIt.I.get<T>()` to
  /// `ZfaScope.of<T>(context)` when the enclosing method has a `context`.
  ///
  /// A locator read with no `context` in scope has no v8 equivalent the
  /// codemod can invent, so it is left for the `ZFA016` report.
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (tokenReceivers.contains(node.prefix.name) &&
        node.identifier.name == 'cancelReason') {
      _rewrite(
        node.identifier,
        'reason',
        'CancelToken.cancelReason -> CancellationToken.reason',
      );
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final receiver = _receiverName(node.target);
    if (receiver != null &&
        tokenReceivers.contains(receiver) &&
        node.propertyName.name == 'cancelReason') {
      _rewrite(
        node.propertyName,
        'reason',
        'CancelToken.cancelReason -> CancellationToken.reason',
      );
    }
    super.visitPropertyAccess(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == 'GetIt') {
      _getItSites++;
      if (!_isRewritten(node.offset)) {
        _diagnose(
          BoundaryRule.v7Locator,
          node.offset,
          'GetIt (v7 service locator)',
        );
      }
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.constructorName.type;
    final name = type.name.lexeme;
    // A `const` constructor invocation is an InstanceCreationExpression, so
    // the hiveCe diagnosis must live here too — the method-invocation path
    // does not see it. The CancelToken type name is rewritten by
    // visitNamedType (which walks this node's constructor type), so a rewrite
    // here would duplicate the edit.
    if (node.constructorName.name?.name == 'hiveCe' ||
        node.constructorName.type.name.lexeme == 'hiveCe') {
      _diagnose(
        BoundaryRule.noHivePersistence,
        node.offset,
        'ZfaPersistenceDescriptor.hiveCe(...) is permanently out of scope',
      );
    } else if (name == 'Provider') {
      _migrateProviderNode(
        node: node,
        typeArguments: type.typeArguments?.arguments,
        arguments: node.argumentList.arguments,
        isValueConstructor: node.constructorName.name != null,
      );
    } else if (name == 'ChangeNotifierProvider' ||
        name == 'Consumer' ||
        name == 'Selector') {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        '$name has no mechanical v8 equivalent',
      );
    }
    super.visitInstanceCreationExpression(node);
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
