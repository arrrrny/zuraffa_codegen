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

/// One source span the codemod replaces with [replacement].
final class V7ToV8Edit {
  /// Creates an edit.
  const V7ToV8Edit({
    required this.offset,
    required this.length,
    required this.replacement,
    required this.line,
    required this.reason,
  });

  /// The 0-based offset of the span in the source.
  final int offset;

  /// The length of the span.
  final int length;

  /// The text written in place of the span.
  final String replacement;

  /// The 1-based line of the span, for the report.
  final int line;

  /// What the edit did, in one line.
  final String reason;

  /// The exclusive end offset.
  int get end => offset + length;
}

/// One v7 site the codemod could not rewrite mechanically.
final class V7ToV8Diagnostic {
  /// Creates a diagnostic.
  const V7ToV8Diagnostic({
    required this.rule,
    required this.line,
    required this.column,
    required this.message,
  });

  /// The proof rule whose code and fix hint the diagnostic carries.
  final BoundaryRule rule;

  /// The 1-based source line.
  final int line;

  /// The 1-based source column.
  final int column;

  /// What is left to migrate, in one line.
  final String message;

  /// The stable `ZFA0NN` wire code.
  String get code => rule.code;

  /// The full report line, ending with the `--> fix:` prescription.
  String get reportLine =>
      '$code $line:$column: $message\n--> fix: ${rule.fixHint}';
}

/// The codemod's result for one file.
final class V7ToV8FileResult {
  /// Creates a result.
  const V7ToV8FileResult({
    required this.path,
    required this.input,
    required this.output,
    required this.edits,
    required this.diagnostics,
  });

  /// The repo-relative file path.
  final String path;

  /// The source as read.
  final String input;

  /// The migrated source ([input] when nothing matched).
  final String output;

  /// The span edits applied, in source order.
  final List<V7ToV8Edit> edits;

  /// The sites left for a human, sorted by line then column.
  final List<V7ToV8Diagnostic> diagnostics;

  /// Whether the codemod changed the file.
  bool get changed => output != input;

  /// One report line per edit, then one per diagnostic.
  List<String> get reportLines => <String>[
    for (final edit in edits) 'rewrite $path:${edit.line}: ${edit.reason}',
    for (final diagnostic in diagnostics)
      '${diagnostic.code} $path:${diagnostic.line}:${diagnostic.column}: '
          '${diagnostic.message}\n--> fix: ${diagnostic.rule.fixHint}',
  ];
}

/// The v7 -> v8 codemod.
final class V7ToV8Codemod {
  /// Creates a codemod.
  ///
  /// [zuraffaMajorVersion] is the major version of the `zuraffa` package the
  /// migrated app resolves (read from `.dart_tool/package_config.json` by the
  /// CLI). When it is `7`, every `package:zuraffa` import is also reported as
  /// `ZFA017`; `null` means the caller cannot resolve it and only the removed
  /// sub-library imports are handled.
  const V7ToV8Codemod({this.zuraffaMajorVersion});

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
  V7ToV8FileResult migrate({required String path, required String source}) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    final lineInfo = parsed.lineInfo;
    if (parsed.errors.isNotEmpty) {
      return V7ToV8FileResult(
        path: path,
        input: source,
        output: source,
        edits: const <V7ToV8Edit>[],
        diagnostics: _sorted(<V7ToV8Diagnostic>[
          for (final error in parsed.errors)
            V7ToV8Diagnostic(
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
    final visitor = _V7ToV8Visitor(
      path: path,
      source: source,
      lineInfo: lineInfo,
      tokenReceivers: receivers,
      zuraffaMajorVersion: zuraffaMajorVersion,
    );
    parsed.unit.accept(visitor);
    final edits = visitor.finalEdits();
    final diagnostics = _sorted(visitor.diagnostics);
    return V7ToV8FileResult(
      path: path,
      input: source,
      output: _apply(source, edits),
      edits: edits,
      diagnostics: diagnostics,
    );
  }

  /// [diagnostics] sorted by position, then deduplicated.
  static List<V7ToV8Diagnostic> _sorted(List<V7ToV8Diagnostic> diagnostics) {
    final sorted = List<V7ToV8Diagnostic>.of(diagnostics)
      ..sort((a, b) {
        final byLine = a.line.compareTo(b.line);
        if (byLine != 0) return byLine;
        final byColumn = a.column.compareTo(b.column);
        if (byColumn != 0) return byColumn;
        return a.code.compareTo(b.code);
      });
    final seen = <String>{};
    return <V7ToV8Diagnostic>[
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
  static String _apply(String source, List<V7ToV8Edit> edits) {
    if (edits.isEmpty) return source;
    final ordered = List<V7ToV8Edit>.of(edits)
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

/// Collects the names of variables, parameters and fields declared as a
/// cancellation token, so member rewrites never touch an unrelated receiver.
final class _TokenReceiverCollector extends RecursiveAstVisitor<void> {
  _TokenReceiverCollector(this.names);

  final Set<String> names;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final type = node.parent is VariableDeclarationList
        ? (node.parent as VariableDeclarationList).type
        : null;
    if (type is NamedType && _isTokenName(type.name.lexeme)) {
      names.add(node.name.lexeme);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final type = node.type;
    final name = node.name?.lexeme;
    if (name != null && type is NamedType && _isTokenName(type.name.lexeme)) {
      names.add(name);
    }
    super.visitRegularFormalParameter(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    final type = node.fields.type;
    if (type is NamedType && _isTokenName(type.name.lexeme)) {
      for (final variable in node.fields.variables) {
        names.add(variable.name.lexeme);
      }
    }
    super.visitFieldDeclaration(node);
  }

  static bool _isTokenName(String name) =>
      name == 'CancelToken' || name == 'CancellationToken';
}

/// The single-pass rewriting visitor.
final class _V7ToV8Visitor extends RecursiveAstVisitor<void> {
  _V7ToV8Visitor({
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

  final List<V7ToV8Edit> _edits = <V7ToV8Edit>[];
  final List<V7ToV8Diagnostic> diagnostics = <V7ToV8Diagnostic>[];

  ImportDirective? _providerImport;
  ImportDirective? _getItImport;
  bool _hasZfaFlutterImport = false;
  int _providerFlagged = 0;
  int _getItSites = 0;
  int _getItMigrated = 0;
  final List<(int, int)> _rewrittenSpans = <(int, int)>[];
  bool _usesZfaScope = false;
  int _importInsertOffset = 0;

  /// The edits plus the import bookkeeping computed after the traversal.
  List<V7ToV8Edit> finalEdits() {
    final edits = List<V7ToV8Edit>.of(_edits);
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
        V7ToV8Edit(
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
    if (providerImport != null && _providerFlagged == 0) {
      final keep = _usesZfaScope && !_hasZfaFlutterImport;
      edits.add(
        V7ToV8Edit(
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
        V7ToV8Edit(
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

  void _diagnose(BoundaryRule rule, int offset, String message) {
    final location = lineInfo.getLocation(offset);
    diagnostics.add(
      V7ToV8Diagnostic(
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

  void _rewriteToken(Token token, String replacement, String reason) =>
      _rewriteSpan(
        offset: token.offset,
        length: token.length,
        replacement: replacement,
        reason: reason,
      );

  void _rewriteSpan({
    required int offset,
    required int length,
    required String replacement,
    required String reason,
  }) {
    _edits.add(
      V7ToV8Edit(
        offset: offset,
        length: length,
        replacement: replacement,
        line: _lineOf(offset),
        reason: reason,
      ),
    );
  }

  String _span(AstNode node) => source.substring(node.offset, node.end);

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    _importInsertOffset = node.end;
    if (uri == 'package:provider/provider.dart') {
      _providerImport = node;
    }
    if (uri == 'package:get_it/get_it.dart') {
      _getItImport = node;
    }
    if (uri == 'package:zuraffa_flutter/zuraffa_flutter.dart') {
      _hasZfaFlutterImport = true;
    }
    if (uri != null) {
      final rewritten = V7ToV8Codemod.importRewrites[uri];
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
      final inPresentation = path.split('/').contains('presentation');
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
  bool _migrateGetItRead(MethodInvocation node) {
    final target = node.target;
    if (target is! PrefixedIdentifier) return false;
    if (target.prefix.name != 'GetIt') return false;
    if (target.identifier.name != 'instance' && target.identifier.name != 'I') {
      return false;
    }
    if (node.methodName.name != 'get') return false;
    final typeArguments = node.typeArguments?.arguments;
    if (typeArguments == null || typeArguments.length != 1) return false;
    if (!_hasContextParameter(node)) return false;
    final type = _span(typeArguments.single);
    _rewrite(
      node,
      'ZfaScope.of<$type>(context)',
      'GetIt read<$type>() -> ZfaScope.of<$type>(context)',
    );
    _usesZfaScope = true;
    _getItMigrated++;
    _rewrittenSpans.add((node.offset, node.end));
    return true;
  }

  /// Whether the enclosing method or function declares a `context` parameter.
  bool _hasContextParameter(AstNode node) {
    AstNode? current = node.parent;
    while (current != null) {
      final parameters = switch (current) {
        MethodDeclaration() => current.parameters,
        FunctionExpression() => current.parameters,
        _ => null,
      };
      if (parameters != null) {
        return parameters.parameters.any(
          (parameter) => parameter.name?.lexeme == 'context',
        );
      }
      if (current is CompilationUnit) return false;
      current = current.parent;
    }
    return false;
  }

  /// Whether [offset] sits inside a span this codemod rewrites.
  bool _isRewritten(int offset) =>
      _rewrittenSpans.any((span) => offset >= span.$1 && offset < span.$2);

  void _migrateTokenMember(MethodInvocation node, String receiver) {
    switch (node.methodName.name) {
      case 'createChild':
        _rewrite(
          node.methodName,
          'newChild',
          'CancelToken.createChild() -> CancellationToken.newChild()',
        );
      case 'linkTo':
        _diagnose(
          BoundaryRule.v7Cancellation,
          node.offset,
          '$receiver.linkTo(...) has no v8 equivalent: construct the child '
          'with CancellationToken.childOf(parent)',
        );
    }
  }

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

  /// The identifier a receiver expression ultimately names.
  ///
  /// `token`, `token!` and `(token)` all name `token`; anything else (a call,
  /// a property chain) is not a declared token and returns `null`.
  static String? _receiverName(Expression? target) => switch (target) {
    SimpleIdentifier() => target.name,
    PostfixExpression() =>
      target.operator.type == TokenType.BANG
          ? _receiverName(target.operand)
          : null,
    ParenthesizedExpression() => _receiverName(target.expression),
    _ => null,
  };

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

  void _migrateProviderOf(MethodInvocation node) {
    final typeArguments = node.typeArguments?.arguments;
    if (typeArguments == null || typeArguments.length != 1) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'Provider.of without one explicit type argument cannot be migrated',
      );
      return;
    }
    final type = _span(typeArguments.single);
    final args = node.argumentList.arguments;
    final nonListening = args.any(
      (argument) =>
          argument is NamedArgument &&
          argument.name.lexeme == 'listen' &&
          _span(argument.argumentExpression) == 'false',
    );
    if (args.length > 1 && !nonListening) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'Provider.of with extra arguments cannot be migrated',
      );
      return;
    }
    _rewrite(
      node,
      nonListening
          ? 'context.getInheritedWidgetOfExactType<ZfaScope<$type>>()!.value'
          : 'ZfaScope.of<$type>(context)',
      'Provider.of<$type>(context) -> ZfaScope',
    );
    _usesZfaScope = true;
  }

  void _migrateContextMember(MethodInvocation node, String method) {
    if (method != 'watch' && method != 'read') return;
    final typeArguments = node.typeArguments?.arguments;
    if (typeArguments == null || typeArguments.length != 1) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'context.$method without one explicit type argument cannot be '
        'migrated',
      );
      return;
    }
    final type = _span(typeArguments.single);
    _rewrite(
      node,
      method == 'watch'
          ? 'ZfaScope.of<$type>(context)'
          : 'context.getInheritedWidgetOfExactType<ZfaScope<$type>>()!.value',
      'context.$method<$type>() -> ZfaScope',
    );
    _usesZfaScope = true;
  }

  void _migrateProviderNode({
    required AstNode node,
    required List<TypeAnnotation>? typeArguments,
    required List<Argument> arguments,
    required bool isValueConstructor,
  }) {
    final type = typeArguments != null && typeArguments.length == 1
        ? _span(typeArguments.single)
        : null;
    if (type == null) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'Provider without one explicit type argument cannot be migrated',
      );
      return;
    }
    NamedArgument? valueArg;
    NamedArgument? createArg;
    NamedArgument? childArg;
    for (final argument in arguments) {
      if (argument is! NamedArgument) continue;
      switch (argument.name.lexeme) {
        case 'value':
          valueArg = argument;
        case 'create':
          createArg = argument;
        case 'child':
          childArg = argument;
      }
    }
    final child = childArg;
    final value = valueArg;
    final create = createArg;
    if (child == null) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'Provider without a child cannot be migrated to ZfaScope',
      );
      return;
    }
    if (value != null) {
      _rewrite(
        node,
        'ZfaScope<$type>(value: ${_span(value.argumentExpression)}, '
            'child: ${_span(child.argumentExpression)})',
        'Provider<$type>(value:) -> ZfaScope<$type>',
      );
      _usesZfaScope = true;
      return;
    }
    if (create != null && !isValueConstructor) {
      final callback = create.argumentExpression;
      if (callback is! FunctionExpression ||
          callback.parameters == null ||
          callback.parameters!.parameters.length != 1) {
        _providerFlagged++;
        _diagnose(
          BoundaryRule.v7Locator,
          node.offset,
          'Provider(create:) is not a one-parameter callback',
        );
        return;
      }
      final parameter = callback.parameters!.parameters.single;
      final parameterName = parameter.name?.lexeme;
      final functionBody = callback.body;
      final body = functionBody is ExpressionFunctionBody
          ? functionBody.expression
          : functionBody;
      if (parameterName != null &&
          parameterName != '_' &&
          _mentions(body, parameterName)) {
        _providerFlagged++;
        _diagnose(
          BoundaryRule.v7Locator,
          node.offset,
          'Provider(create:) uses its BuildContext; ZfaScope has none to give',
        );
        return;
      }
      _rewrite(
        node,
        'ZfaScope<$type>(value: ${_span(body)}, '
            'child: ${_span(child.argumentExpression)})',
        'Provider<$type>(create:) -> ZfaScope<$type>',
      );
      _usesZfaScope = true;
      return;
    }
    _providerFlagged++;
    _diagnose(
      BoundaryRule.v7Locator,
      node.offset,
      'Provider<$type> constructor shape has no mechanical v8 equivalent',
    );
  }

  /// Whether [node]'s source names the identifier [name].
  bool _mentions(AstNode node, String name) {
    final visitor = _IdentifierMentions(name);
    node.accept(visitor);
    return visitor.found;
  }
}

/// Whether an identifier named [name] appears under the visited node.
final class _IdentifierMentions extends RecursiveAstVisitor<void> {
  _IdentifierMentions(this.name);

  final String name;
  bool found = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == name) found = true;
    super.visitSimpleIdentifier(node);
  }
}
