// zci-manifest-check: ignore-file — migration codemod — names the v7 symbols it intentionally rewrites
part of 'legacy_to_current_codemod.dart';

/// The rewrites split out of [LegacyToCurrentCodemod]'s visitor to keep every
/// hand-written module inside the repo's module-size ceiling.
extension _LegacyToCurrentRewrites on _LegacyToCurrentVisitor {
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
      LegacyToCurrentEdit(
        offset: offset,
        length: length,
        replacement: replacement,
        line: _lineOf(offset),
        reason: reason,
      ),
    );
  }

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
    // A named lookup (`GetIt.I.get<T>(instanceName: 'x')`) resolves a
    // different service and is not equivalent to a scope read; only a bare
    // default read migrates.
    if (node.argumentList.arguments.isNotEmpty) return false;
    final contextName = _buildContextParameterName(node);
    if (contextName == null) return false;
    final type = _span(typeArguments.single);
    _rewrite(
      node,
      'ZfaScope.of<$type>($contextName)',
      'GetIt read<$type>() -> ZfaScope.of<$type>($contextName)',
    );
    _usesZfaScope = true;
    _getItMigrated++;
    _rewrittenSpans.add((node.offset, node.end));
    return true;
  }

  /// The name of the enclosing method/function's `BuildContext`-typed
  /// parameter, or null when no enclosing scope declares one (walking up past
  /// closures).
  ///
  /// The parameter's TYPE decides — a pure-Dart `ZfaContext context` is not a
  /// Flutter build context and must not trigger a `ZfaScope` rewrite — and the
  /// parameter's NAME is spliced into the replacement.
  String? _buildContextParameterName(AstNode node) {
    AstNode? current = node.parent;
    while (current != null) {
      final parameters = switch (current) {
        MethodDeclaration() => current.parameters,
        FunctionExpression() => current.parameters,
        _ => null,
      };
      if (parameters != null) {
        for (final parameter in parameters.parameters) {
          final type = parameter.type;
          if (type is NamedType && type.name.lexeme == 'BuildContext') {
            return parameter.name?.lexeme;
          }
        }
      }
      if (current is CompilationUnit) return null;
      current = current.parent;
    }
    return null;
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
    // v7's `Provider.of<T>(context, {listen})` takes the context positionally
    // and one named `listen` (true|false). The context is spliced from the
    // source rather than assumed to be named `context`, and `listen: true`
    // (the default) is accepted like its absence; anything else is not
    // mechanically migratable.
    final positional = [
      for (final argument in args)
        if (argument is! NamedArgument) argument,
    ];
    final named = [
      for (final argument in args)
        if (argument is NamedArgument) argument,
    ];
    final listen = named.length == 1 ? named.single : null;
    final listenValue = listen == null
        ? null
        : _span(listen.argumentExpression);
    if (positional.length != 1 ||
        named.length > 1 ||
        (listen != null && listen.name.lexeme != 'listen') ||
        (listenValue != null &&
            listenValue != 'true' &&
            listenValue != 'false')) {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'Provider.of with unsupported arguments cannot be migrated',
      );
      return;
    }
    final ctxExpr = _span(positional.single);
    final listening = listenValue == null || listenValue == 'true';
    _rewrite(
      node,
      listening
          ? 'ZfaScope.of<$type>($ctxExpr)'
          : '$ctxExpr.getInheritedWidgetOfExactType<ZfaScope<$type>>()!.value',
      'Provider.of<$type>($ctxExpr) -> ZfaScope',
    );
    _usesZfaScope = true;
  }

  void _migrateContextMember(MethodInvocation node, String method) {
    if (method == 'select') {
      _providerFlagged++;
      _diagnose(
        BoundaryRule.v7Locator,
        node.offset,
        'context.select has no mechanical v8 equivalent',
      );
      return;
    }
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
      if (functionBody is! ExpressionFunctionBody) {
        _providerFlagged++;
        _diagnose(
          BoundaryRule.v7Locator,
          node.offset,
          'Provider(create:) has a block body; ZfaScope takes a value',
        );
        return;
      }
      final body = functionBody.expression;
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

/// The identifier a receiver expression ultimately names.
///
/// `token`, `token!` and `(token)` all name `token`; anything else (a call,
/// a property chain) is not a declared token and returns `null`.
String? _receiverName(Expression? target) => switch (target) {
  SimpleIdentifier() => target.name,
  PostfixExpression() =>
    target.operator.type == TokenType.BANG
        ? _receiverName(target.operand)
        : null,
  ParenthesizedExpression() => _receiverName(target.expression),
  _ => null,
};

/// Collects the names of variables, parameters and fields declared as a
/// cancellation token, so member rewrites never touch an unrelated receiver.
final class _TokenReceiverCollector extends RecursiveAstVisitor<void> {
  _TokenReceiverCollector(this.names);

  final Set<String> names;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final list = node.parent;
    final type = list is VariableDeclarationList ? list.type : null;
    final explicitTokenType =
        type is NamedType && _isTokenName(type.name.lexeme);
    // `final token = CancelToken();` infers the type from the initializer;
    // track it so the member rewrites still apply to it. The analyzer parses a
    // bare `CancelToken()` either as an instance creation or as a receiver-less
    // method invocation, so both shapes are checked.
    final inferredToken = _isTokenInitializer(node.initializer);
    if (explicitTokenType || inferredToken) {
      names.add(node.name.lexeme);
    }
    super.visitVariableDeclaration(node);
  }

  static bool _isTokenInitializer(Expression? expression) {
    if (expression is InstanceCreationExpression) {
      return _isTokenName(expression.constructorName.type.name.lexeme);
    }
    return expression is MethodInvocation &&
        expression.target == null &&
        _isTokenName(expression.methodName.name);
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

/// The provider package's exported API names (a trailing digit covers the
/// numbered variants: `ProxyProvider2`, `Consumer3`, `Selector0`, …).
///
/// [ChangeNotifier] and [ValueNotifier] are Flutter's, not provider's, so they
/// stay out: the visitor reports them itself.
final RegExp _providerSymbol = RegExp(
  r'^(?:Provider|MultiProvider|InheritedProvider|DeferredInheritedProvider|'
  r'ListenableProvider|ListenableProxyProvider|ValueListenableProvider|'
  r'FutureProvider|StreamProvider|ProxyProvider|ChangeNotifierProvider|'
  r'ChangeNotifierProxyProvider|Consumer|Selector|ProviderNotFoundException|'
  r'ProviderNullException|InheritedContext|ProviderBinding|'
  r'ReassembleHandler|ProviderBuilder|ProxyProviderBuilder)\d*$',
);

/// Collects every provider API name the migrated source still references.
final class _ProviderSymbolCollector extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_providerSymbol.hasMatch(node.name)) names.add(node.name);
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitNamedType(NamedType node) {
    final name = node.name.lexeme;
    if (_providerSymbol.hasMatch(name)) names.add(name);
    super.visitNamedType(node);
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
