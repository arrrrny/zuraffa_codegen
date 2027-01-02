part of 'boundary_hygiene_auditor.dart';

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

  /// When set, a `fromWire`/`fromTrusted` use whose offset falls inside a
  /// constructor/factory the predicate accepts is skipped: a presentation
  /// @ZorphyState value model building itself from trusted, in-memory data is
  /// value construction, not pure-layer decoding (issue #2781). Every other
  /// use — real decoding in a method, any domain path — still reports.
  final bool Function(int offset)? skipWireUse;

  _FromWireVisitor({this.skipWireUse});

  bool _skip(int offset) => skipWireUse?.call(offset) ?? false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if ((name == 'fromWire' || name == 'fromTrusted') && !_skip(node.offset)) {
      names.add(name);
    }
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
    if ((name == 'fromWire' || name == 'fromTrusted') && !_skip(node.offset)) {
      names.add(name);
    }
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
    if ((name == 'fromWire' || name == 'fromTrusted') && !_skip(node.offset)) {
      names.add(name);
    }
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

/// Whether [node] carries an explicit `@ZorphyState` annotation — the primary
/// state-model signal — as opposed to the `*State`-name + Zuraffa-base
/// fallback in `_isStateModel` (#756), which is the behavioral pattern.
bool _hasZorphyStateAnnotation(ClassDeclaration node) {
  for (final annotation in node.metadata) {
    if (annotation.name.name == 'ZorphyState') return true;
  }
  return false;
}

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
