part of 'boundary_hygiene_auditor.dart';

/// Collects `.fromWire` / `.fromTrusted` invocations in a subtree.
/// Finds every `ZfaTask(...)` construction (a call, a `const` instance
/// creation, or a named constructor) and audits its `extractIdentity` argument.
///
/// `parseString` represents `ZfaTask<I, O>(...)` as a [MethodInvocation] and
/// `const ZfaTask(...)` as an [InstanceCreationExpression]; visiting both keeps
/// a syntax-only [BoundaryHygieneAuditor.auditSource] and a type-resolved tree
/// audit in exact parity.
final class _ZfaTaskInvocationVisitor extends RecursiveAstVisitor<void> {
  final CompilationUnit unit;
  final String filePath;
  final Map<String, FunctionExpression> localFunctions;
  final List<BoundaryViolation> violations;
  final Set<String> _reported = <String>{};

  _ZfaTaskInvocationVisitor({
    required this.unit,
    required this.filePath,
    required this.localFunctions,
    required this.violations,
  });

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_isZfaTaskName(node.methodName.name)) {
      _auditArgumentList(node.argumentList);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final rawType = node.constructorName.type.toSource();
    final simpleTypeName = rawType.split('<').first.split('.').last.trim();
    if (_isZfaTaskName(simpleTypeName)) {
      _auditArgumentList(node.argumentList);
    }
    super.visitInstanceCreationExpression(node);
  }

  bool _isZfaTaskName(String name) => name == 'ZfaTask';

  void _auditArgumentList(ArgumentList argumentList) {
    for (final argument in argumentList.arguments) {
      if (argument is NamedArgument &&
          argument.name.lexeme == 'extractIdentity') {
        auditExtractIdentityExpression(argument.argumentExpression);
      }
    }
  }

  void auditExtractIdentityExpression(Expression expression) {
    if (expression is FunctionExpression) {
      final intentParamNames = _extractParameterNames(expression.parameters);
      _scanIdentityBody(expression.body, intentParamNames);
      return;
    }

    if (expression is SimpleIdentifier) {
      final targetFn = localFunctions[expression.name];
      if (targetFn != null) {
        final intentParamNames = _extractParameterNames(targetFn.parameters);
        _scanIdentityBody(targetFn.body, intentParamNames);
      }
    }
  }

  /// Runs the single shared ZFA009 detector over one `extractIdentity` body
  /// and reports each non-deterministic token as a `ZFA009` violation at its
  /// own line and column. The auditor, the proof-chain source seam and the
  /// usecase emitter all scan through `scanIdentityDeterminism`, so the rule
  /// cannot drift per path.
  void _scanIdentityBody(FunctionBody body, Set<String> intentParamNames) {
    for (final finding in scanIdentityDeterminism(
      body,
      intentParamNames: intentParamNames,
    )) {
      if (!_reported.add('${finding.offset}:${finding.token}')) continue;
      final location = unit.lineInfo.getLocation(finding.offset);
      violations.add(
        BoundaryViolation(
          rule: BoundaryRule.durableTaskIdentity,
          path: filePath,
          line: location.lineNumber,
          column: location.columnNumber,
          message:
              "Non-deterministic expression '${finding.token}' in "
              'ZfaTask.extractIdentity; durable task identities must depend '
              'solely on canonical domain input fields',
        ),
      );
    }
  }

  Set<String> _extractParameterNames(FormalParameterList? parameterList) {
    if (parameterList == null) return const <String>{};
    final names = <String>{};
    for (final param in parameterList.parameters) {
      final name = param.name?.lexeme;
      if (name != null && name.isNotEmpty) {
        names.add(name);
      }
    }
    return names;
  }
}

/// Collects the `extractIdentity` argument expressions inside a `buildTask`
/// body (ZFA009).
final class _ExtractIdentityFinder extends RecursiveAstVisitor<void> {
  final List<Expression> expressions = [];

  @override
  void visitNamedArgument(NamedArgument node) {
    if (node.name.lexeme == 'extractIdentity') {
      expressions.add(node.argumentExpression);
    }
    super.visitNamedArgument(node);
  }
}

/// Walks one `extractIdentity` body and reports every non-deterministic token
/// on [violations] as `ZFA009`.
///
/// Property accesses rooted on an intent parameter name are canonical domain
/// input and pass; the same member on a context receiver (`context.deadline`,
/// `ctx.traceId`, `this.context.spanId`) is ephemeral and is flagged. Reporting
/// returns early at the root of a chain (`context.clock` inside
/// `context.clock.nowMillis`, `Uuid` inside `Uuid().v4()`) so one expression
/// yields one finding, never a stack of noise.
/// Walks a compilation unit for the additive hygiene rules of
/// `action_plan/41.md`.
///
///  * `ZFA011` — every `dynamic` type annotation. A `Map<String, dynamic>`
///    value position is the canonical offence, so it is named in the message.
///  * `ZFA012` — `fromJson` / `toJson` as a declared method, a named
///    constructor, an invocation, a constructor creation or a bare tear-off
///    (`items.map(Order.fromJson)`).
///  * `ZFA013` — a `HiveCePersistenceDescriptor` type reference, a
///    `.hiveCe(...)` call on `ZfaPersistenceDescriptor`, or a bare
///    `ZfaPersistenceDescriptor.hiveCe` tear-off (or an unresolvable target,
///    which is reported rather than guessed at).
///  * `ZFA014` — `// ignore:` and `// ignore_for_file:` comments, found by
///    walking the token stream's leading comment trivia (a regex over the
///    source would also match a suppression quoted inside a string literal).
final class _AdditiveHygieneVisitor extends RecursiveAstVisitor<void> {
  static final RegExp _ignoreDirectivePattern = RegExp(
    r'^\s*//\s*(ignore_for_file|ignore)\s*:',
  );

  static const Set<String> _legacyJsonNames = <String>{'fromJson', 'toJson'};

  static const String _hiveDescriptorTypeName = 'HiveCePersistenceDescriptor';

  static const String _persistenceDescriptorTypeName =
      'ZfaPersistenceDescriptor';

  final String filePath;
  final LineInfo lineInfo;
  final List<BoundaryViolation> out;

  /// Whether the audited tree is the generator's own self-host tree. On it
  /// ZFA012 is exempt (issue #143 scoping ruling) while ZFA011 now applies
  /// too — the self-host exemption was lifted in #2200 now that the tree is
  /// free of `dynamic` — and ZFA013 / ZFA014 still apply.
  final bool selfHost;

  /// Whether the unit is builder output: a generated file name carrying a
  /// generator's provenance header. ZFA011 / ZFA012 / ZFA014 are exempt there
  /// (#1246): the consumer is told not to edit the file, so a suppression or
  /// an untyped annotation is unactionable. ZFA013 still applies everywhere.
  final bool builderOutput;

  _AdditiveHygieneVisitor({
    required this.filePath,
    required this.lineInfo,
    required this.out,
    this.selfHost = false,
    this.builderOutput = false,
  });

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _auditLintSuppressions(node);
    super.visitCompilationUnit(node);
  }

  // ZFA011 — `dynamic` type annotations (project sources and the generator's
  // own tree; builder output is the only exemption, #2200).
  @override
  void visitNamedType(NamedType node) {
    if (!builderOutput && node.name.lexeme == 'dynamic') {
      final parent = node.parent;
      final isMapValueDynamic =
          parent is TypeArgumentList &&
          parent.parent is NamedType &&
          (parent.parent! as NamedType).name.lexeme == 'Map';
      final detail = isMapValueDynamic
          ? 'Untyped `Map<String, dynamic>` / `dynamic` type'
          : 'Untyped `dynamic` type annotation';
      _report(
        node,
        BoundaryRule.noDynamic,
        '$detail; use `Object?` and strict Zorphy wire codecs instead',
      );
    } else if (node.name.lexeme == _hiveDescriptorTypeName) {
      // ZFA013 — the Hive descriptor type itself.
      _report(
        node,
        BoundaryRule.noHivePersistence,
        'Forbidden `HiveCePersistenceDescriptor` reference; the Hive backend '
        'is out of scope',
      );
    }
    super.visitNamedType(node);
  }

  // ZFA012 — declared `fromJson` / `toJson` methods (project sources only).
  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!selfHost && !builderOutput) {
      _checkLegacyJsonMember(token: node.name, memberKind: 'method');
    }
    super.visitMethodDeclaration(node);
  }

  // ZFA012 — `SomeType.fromJson(...)` / `.toJson(...)` named constructors.
  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    final name = node.name;
    if (!selfHost && !builderOutput && name != null) {
      _checkLegacyJsonMember(token: name, memberKind: 'constructor');
    }
    super.visitConstructorDeclaration(node);
  }

  // ZFA012 — `SomeType.fromJson(...)` / `.toJson()` invocations.
  // ZFA013 — `ZfaPersistenceDescriptor.hiveCe(...)`.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (!selfHost && !builderOutput && _legacyJsonNames.contains(name)) {
      _report(
        node.methodName,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON call `$name`; use strict Zorphy wire codecs '
        'instead',
      );
    } else if (name == _hiveDescriptorTypeName && node.target == null) {
      // ZFA013 — a bare `HiveCePersistenceDescriptor(...)` construction parses
      // as an unresolved MethodInvocation (target null, method = the type
      // name); `visitNamedType` never sees it, so it is reported here.
      _report(
        node.methodName,
        BoundaryRule.noHivePersistence,
        'Forbidden `HiveCePersistenceDescriptor` construction; the Hive '
        'backend is out of scope',
      );
    } else if (name == 'hiveCe') {
      final target = node.target;
      final isDescriptorTarget =
          target == null ||
          (target is SimpleIdentifier &&
              target.name == _persistenceDescriptorTypeName) ||
          (target is PrefixedIdentifier &&
              target.identifier.name == _persistenceDescriptorTypeName);
      if (isDescriptorTarget) {
        // Located at the receiver (`ZfaPersistenceDescriptor`), not the
        // `.hiveCe` member: the whole qualified call is the offence, and the
        // type start is where the fix — swapping in `.sqlite(...)` — lands.
        _report(
          target ?? node.methodName,
          BoundaryRule.noHivePersistence,
          'Forbidden `ZfaPersistenceDescriptor.hiveCe` call; the Hive backend '
          'is out of scope',
        );
      }
    }
    super.visitMethodInvocation(node);
  }

  // ZFA012 — `SomeType.fromJson(...)` as an instance-creation expression.
  //
  // The parser may fold a named constructor into the type, leaving
  // `ConstructorName.name` null while `type` reads `Order.fromJson`
  // (analyzer 14.x). The trailing `.identifier` of the rendered type is
  // therefore the constructor name; `ConstructorName.name` wins when set.
  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructorName =
        node.constructorName.name?.name ??
        _namedConstructorFromType(node.constructorName.type);
    if (!selfHost &&
        !builderOutput &&
        _legacyJsonNames.contains(constructorName)) {
      _reportOffset(
        node.constructorName.offset,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON constructor `$constructorName`; use strict '
        'Zorphy wire codecs instead',
      );
    }
    super.visitInstanceCreationExpression(node);
  }

  /// The `.identifier` the parser folded into [type], or `''`.
  static String _namedConstructorFromType(NamedType type) {
    final rendered = type.toSource();
    final period = rendered.lastIndexOf('.');
    if (period < 0) return '';
    final candidate = rendered.substring(period + 1);
    return _identifierPattern.hasMatch(candidate) ? candidate : '';
  }

  static final RegExp _identifierPattern = RegExp(
    r'^[A-Za-z_$][A-Za-z0-9_$]*$',
  );

  // ZFA012 — a bare `Order.fromJson` / `Order.toJson` tear-off (a value
  // passed to `map(...)` etc.): a [PrefixedIdentifier], not an invocation
  // (#2085). ZFA013 — a bare `ZfaPersistenceDescriptor.hiveCe` tear-off: same
  // shape, and still specific to the descriptor target.
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    // A callee is reported by visitMethodInvocation; a bare tear-off is not a
    // MethodInvocation and must not be skipped.
    if (_isInvocationCallee(node)) {
      super.visitPrefixedIdentifier(node);
      return;
    }
    if (selfHost || builderOutput) {
      super.visitPrefixedIdentifier(node);
      return;
    }
    final name = node.identifier.name;
    if (_legacyJsonNames.contains(name)) {
      _reportOffset(
        node.offset,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON tear-off `$name`; use strict Zorphy wire '
        'codecs instead',
      );
    } else if (name == 'hiveCe' &&
        _isPersistenceDescriptorTarget(node.prefix)) {
      // Located at the receiver (`ZfaPersistenceDescriptor`), not the trailing
      // `.hiveCe` token: the whole qualified expression is the offence, and
      // the type start is where the fix — swapping in `.sqlite(...)` — lands.
      _reportOffset(
        node.prefix.offset,
        BoundaryRule.noHivePersistence,
        'Forbidden `ZfaPersistenceDescriptor.hiveCe` tear-off; the Hive '
        'backend is out of scope',
      );
    }
    super.visitPrefixedIdentifier(node);
  }

  void _checkLegacyJsonMember({
    required Token token,
    required String memberKind,
  }) {
    final name = token.lexeme;
    if (_legacyJsonNames.contains(name)) {
      _reportOffset(
        token.offset,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON $memberKind `$name`; use strict Zorphy wire '
        'codecs instead',
      );
    }
  }

  // ZFA014 — lint suppression comments, read off the token's comment trivia.
  // Builder output is exempt: its suppressions are emitted, not authored.
  void _auditLintSuppressions(CompilationUnit unit) {
    if (builderOutput) return;
    final seenOffsets = <int>{};
    Token? token = unit.beginToken;
    while (token != null) {
      Token? comment = token.precedingComments;
      while (comment != null) {
        if (seenOffsets.add(comment.offset)) {
          final lexeme = comment.lexeme;
          final match = _ignoreDirectivePattern.firstMatch(lexeme);
          if (match != null) {
            final directive = match.group(1)!;
            final trimmed = lexeme.trim();
            _reportOffset(
              comment.offset,
              BoundaryRule.noLintSuppression,
              'Lint suppression comment (`$directive`) found: `$trimmed`',
            );
          }
        }
        comment = comment.next;
      }
      if (token.isEof) break;
      token = token.next;
    }
  }

  void _report(AstNode node, BoundaryRule rule, String message) =>
      _reportOffset(node.offset, rule, message);

  void _reportOffset(int offset, BoundaryRule rule, String message) {
    final location = lineInfo.getLocation(offset);
    out.add(
      BoundaryViolation(
        rule: rule,
        path: filePath,
        message: message,
        line: location.lineNumber,
        column: location.columnNumber,
      ),
    );
  }
}

/// Whether [node] is the callee of a [MethodInvocation], which the
/// invocation visitor already reports on its own — the bare-tear-off checks
/// must not double-report a call the parser folds into a callee node.
bool _isInvocationCallee(AstNode node) {
  final parent = node.parent;
  return parent is MethodInvocation && identical(parent.methodName, node);
}

/// Whether [expression] is the `ZfaPersistenceDescriptor` type reference (or a
/// qualified chain ending in it) that a `hiveCe` member must sit on — the same
/// target shape the call-form check accepts.
bool _isPersistenceDescriptorTarget(Expression expression) =>
    (expression is SimpleIdentifier &&
        expression.name ==
            _AdditiveHygieneVisitor._persistenceDescriptorTypeName) ||
    (expression is PrefixedIdentifier &&
        expression.identifier.name ==
            _AdditiveHygieneVisitor._persistenceDescriptorTypeName);

final class _FromWireVisitor extends RecursiveAstVisitor<void> {
  final List<String> names = [];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name == 'fromWire' || name == 'fromTrusted') names.add(name);
    super.visitMethodInvocation(node);
  }

  // ZFA004 — a bare `Order.fromWire` / `Order.fromTrusted` tear-off is a
  // [PrefixedIdentifier], not an invocation: it still hands the wire codec
  // to the pure layer as a value (#2085).
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_isInvocationCallee(node)) {
      super.visitPrefixedIdentifier(node);
      return;
    }
    final name = node.identifier.name;
    if (name == 'fromWire' || name == 'fromTrusted') names.add(name);
    super.visitPrefixedIdentifier(node);
  }

  // ZFA004 — `new Order.fromWire(...)` is an [InstanceCreationExpression]
  // with a named constructor, not a [MethodInvocation] (#2085).
  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name =
        node.constructorName.name?.name ??
        _AdditiveHygieneVisitor._namedConstructorFromType(
          node.constructorName.type,
        );
    if (name == 'fromWire' || name == 'fromTrusted') names.add(name);
    super.visitInstanceCreationExpression(node);
  }
}

/// One hand-written wire use found in a `buildTask` body: where it sits and
/// the codec name, so the ZFA004 report points at the exact token (#2085 —
/// tear-offs and named-constructor constructions are collected alongside
/// plain invocations).
typedef _WireUse = ({int offset, String name});

/// Collects `fromWire` / `toWire` invocations AND tear-offs in a `buildTask`
/// body (ZFA004): a bare `Order.fromWire` is a [PrefixedIdentifier] and
/// `new Order.fromWire(...)` an [InstanceCreationExpression], neither of which
/// the invocation-only walk saw (#2085).
final class _WireCodecVisitor extends RecursiveAstVisitor<void> {
  final List<_WireUse> uses = <_WireUse>[];

  void _maybeRecord(String name, int offset) {
    if (name == 'fromWire' || name == 'toWire') {
      uses.add((offset: offset, name: name));
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _maybeRecord(node.methodName.name, node.offset);
    super.visitMethodInvocation(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_isInvocationCallee(node)) {
      super.visitPrefixedIdentifier(node);
      return;
    }
    _maybeRecord(node.identifier.name, node.offset);
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name =
        node.constructorName.name?.name ??
        _AdditiveHygieneVisitor._namedConstructorFromType(
          node.constructorName.type,
        );
    _maybeRecord(name, node.offset);
    super.visitInstanceCreationExpression(node);
  }
}

final _implName = RegExp(r'Impl$');
final _implStem = RegExp(r'_impl$');

bool _isImplName(String name) => _implName.hasMatch(name);
bool _isImplStem(String stem) => _implStem.hasMatch(stem);

bool _isLifecycleBoolean(String name) =>
    name == 'isLoading' || name == 'hasError' || name == 'isSubmitting';

String _typeString(TypeAnnotation? type) {
  if (type == null) return '';
  if (type is NamedType) {
    final prefix = type.name.lexeme;
    final args = type.typeArguments?.arguments ?? const <TypeAnnotation>[];
    if (args.isEmpty) return prefix;
    return '$prefix<${args.map(_typeString).join(', ')}>';
  }
  return type.toSource();
}

/// Whether [type] is a NON-NULLABLE `ZfaContext`. A `?` question mark makes
/// the parameter nullable, which ZFA006 rejects: the trusted-boundary context
/// is required, not optional (#2084). Kept out of [_typeString], whose callers
/// rely on the bare name (no `?`), so nullability is decided here instead.
bool _isZfaContextNonNullable(TypeAnnotation? type) =>
    type is NamedType &&
    type.name.lexeme == 'ZfaContext' &&
    type.question == null;

/// Whether [type] answers the trusted-boundary return half: a `Result<...>`
/// after unwrapping a single async wrapper (`Future`/`Stream`/`FutureOr`).
/// The root type name must be exactly `Result`, so a lookalike such as
/// `MyBadResult<T>` does not count — the old `contains('Result<')` substring
/// accepted it (#2084). Unwrapping the async wrapper keeps the existing
/// `Future<Result<...>>` contract accepted while still rejecting the lookalike.
bool _isResultType(TypeAnnotation? type) {
  var current = type;
  if (current is NamedType) {
    final root = current.name.lexeme;
    if (root == 'Future' || root == 'Stream' || root == 'FutureOr') {
      final args = current.typeArguments?.arguments;
      if (args != null && args.length == 1) current = args.first;
    }
  }
  if (current is! NamedType) return false;
  if (current.name.lexeme != 'Result') return false;
  final args = current.typeArguments?.arguments;
  return args != null && args.isNotEmpty;
}
