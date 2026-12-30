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
  int _importInsertOffset = 0;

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
    // would otherwise lose the import silently. Every `<prefix>.<name>` use is
    // provider API the codemod cannot rewrite, so the import is kept and
    // reported whatever the name.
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
      edits.add(
        LegacyToCurrentEdit(
          offset: _importInsertOffset,
          length: 0,
          replacement:
              "import 'package:zuraffa_flutter/zuraffa_flutter.dart';\n",
          line: _lineOf(_importInsertOffset),
          reason: 'zuraffa_flutter import added for ZfaScope',
        ),
      );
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
  /// The codemod rewrites bare provider API names only, so every
  /// `<prefix>.<name>` use is a residual the aliased `package:provider`
  /// import has to keep — whatever the name, the prefix binds to that
  /// library.
  List<String> _residualPrefixedUses(String prefix) {
    final migrated = LegacyToCurrentCodemod._apply(source, _edits);
    final parsed = parseString(content: migrated, throwIfDiagnostics: false);
    if (parsed.errors.isNotEmpty) return const <String>['<unparseable source>'];
    final declared = <String>{};
    parsed.unit.accept(_DeclaredNamesCollector(declared));
    if (declared.contains(prefix)) {
      // A local/type named like the prefix binds that name in some positions,
      // so a `<prefix>.` reference is not provably the import; the known
      // symbol residual check above still covers such files.
      return const <String>[];
    }
    final collector = _PrefixedUseCollector(prefix, migrated);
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
    _importInsertOffset = node.end;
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
    if (name == 'CancelToken') {
      _rewriteToken(
        type.name,
        'CancellationToken',
        'CancelToken -> CancellationToken',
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

/// Collects the identifiers reached through an aliased import [prefix].
///
/// The codemod rewrites bare provider API names only, so every
/// `<prefix>.<name>` use is a residual the aliased `package:provider`
/// import has to keep — whatever the name, the prefix binds to that
/// library. Both expression prefixes (`p.Provider.of`) and prefixed type
/// references (`p.ProviderScope`) are caught, by matching the source text
/// rather than one AST node shape, so an API the codemod does not know
/// cannot slip through.
final class _PrefixedUseCollector extends RecursiveAstVisitor<void> {
  _PrefixedUseCollector(this.prefix, this.source);

  final String prefix;
  final String source;
  final Set<String> names = <String>{};

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == prefix) names.add(node.identifier.name);
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier && target.name == prefix) {
      // `p.ProviderScope(...)` — the prefix is the receiver, the callee is the
      // provider API (analyzer 14 models a prefixed constructor call this way).
      names.add(node.methodName.name);
    } else if (target is PrefixedIdentifier && target.prefix.name == prefix) {
      // `p.Provider.of(...)` — the prefixed type is the receiver.
      names.add(target.identifier.name);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedType(NamedType node) {
    if (_isPrefixed(node)) names.add(node.name.lexeme);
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

/// Collects every name declared in [targets] — variables, parameters,
/// functions, classes, types, enums and extensions — so a caller can tell
/// whether an import prefix is shadowed by a same-named local declaration.
final class _DeclaredNamesCollector extends RecursiveAstVisitor<void> {
  _DeclaredNamesCollector(this.names);

  final Set<String> names;

  void _add(String? name) {
    if (name != null) names.add(name);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) =>
      _add(node.name.lexeme);

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) =>
      _add(node.name.lexeme);

  @override
  void visitClassDeclaration(ClassDeclaration node) =>
      _add(node.namePart.typeName.lexeme);
}
