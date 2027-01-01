// zci-manifest-check: ignore-file — proof auditor — names the banned symbols it detects
/// The AST finders behind `zfa proof check --app`'s hygiene rules.
///
/// `AppHygieneAuditor` owns the rules and their reporting; these visitors do
/// the mechanical collection each rule reads: the `CancelToken` references
/// (`ZFA017`), the phase-body closures of a durable task, and the wall-clock /
/// random tokens a phase body reads (`ZFA018`).
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'identity_determinism.dart';

/// The named arguments a durable phase body is passed as.
const Set<String> phaseBodyArguments = <String>{
  'execute',
  'compensate',
  'compensatePending',
};

/// Collects every `CancelToken` reference in a unit: the type annotation, the
/// bare constructor call (parsed as a callee-named invocation until the
/// resolver runs) and the resolved instance creation.
final class CancelTokenFinder extends RecursiveAstVisitor<void> {
  static const String _token = 'CancelToken';

  final List<int> offsets = <int>[];

  void collect(CompilationUnit unit) => unit.accept(this);

  @override
  void visitNamedType(NamedType node) {
    if (node.name.lexeme == _token) offsets.add(node.name.offset);
    super.visitNamedType(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && node.methodName.name == _token) {
      offsets.add(node.methodName.offset);
      return;
    }
    super.visitMethodInvocation(node);
  }
}

/// One `registerExtension` call in a unit, with the guard enclosing it.
final class XrayRegistrationFinding {
  /// Creates a finding for the call at [offset] naming [method].
  const XrayRegistrationFinding({
    required this.offset,
    required this.method,
    required this.guarded,
  });

  /// The offset of the `registerExtension` method name.
  final int offset;

  /// The literal method name, when the first argument is a string literal.
  final String? method;

  /// Whether an `assert` or a `kDebugMode` branch encloses the call.
  final bool guarded;
}

/// Collects the X-Ray registrations and diagnostic-state writes of a unit.
///
/// A write is "guarded" when an `assert` statement or a `kDebugMode` branch
/// encloses it: asserts are compiled out of release builds and `kDebugMode` is
/// `const false` there, so a registration or an assignment that lives only
/// inside one disappears with the branch. That is the release contract
/// `ZFA020` grades.
final class XrayReleaseGuardFinder extends RecursiveAstVisitor<void> {
  /// Creates a finder over the top-level mutable variables named by
  /// [mutableTopLevelNames].
  XrayReleaseGuardFinder({required this.mutableTopLevelNames});

  /// The names of the unit's non-const, non-final top-level variables.
  final Set<String> mutableTopLevelNames;

  /// Every `registerExtension` call seen.
  final List<XrayRegistrationFinding> registrations =
      <XrayRegistrationFinding>[];

  /// The offsets of writes to a top-level mutable variable outside an assert.
  final List<int> unguardedStateWrites = <int>[];

  int _assertDepth = 0;
  int _debugModeDepth = 0;

  bool get _guarded => _assertDepth > 0 || _debugModeDepth > 0;

  /// Whether [expression] is a *positive* `kDebugMode` test — one that can
  /// only hold in a debug build, so a branch guarded by it is release-safe.
  ///
  /// The negated and falsy forms (`!kDebugMode`, `kDebugMode == false`,
  /// `true || kDebugMode`) run in a release build too, so they are not guards
  /// and report `false`.
  static bool _isPositiveDebugGuard(Expression expression) {
    if (expression is ParenthesizedExpression) {
      return _isPositiveDebugGuard(expression.expression);
    }
    if (expression is SimpleIdentifier) return expression.name == 'kDebugMode';
    if (expression is PrefixedIdentifier) {
      return expression.identifier.name == 'kDebugMode';
    }
    if (expression is BinaryExpression) {
      final op = expression.operator.type;
      if (op == TokenType.AMPERSAND_AMPERSAND) {
        // The branch runs only when both operands hold, so a positive
        // `kDebugMode` conjunct anywhere makes the whole condition positive.
        return _isPositiveDebugGuard(expression.leftOperand) ||
            _isPositiveDebugGuard(expression.rightOperand);
      }
      if (op == TokenType.EQ_EQ) {
        return (_isKDebugModeIdent(expression.leftOperand) &&
                expression.rightOperand is BooleanLiteral &&
                (expression.rightOperand as BooleanLiteral).value) ||
            (_isKDebugModeIdent(expression.rightOperand) &&
                expression.leftOperand is BooleanLiteral &&
                (expression.leftOperand as BooleanLiteral).value);
      }
      // `||`, `!=` and every other operator cannot prove a debug-only branch.
      return false;
    }
    return false;
  }

  /// Whether [expression] is the bare `kDebugMode` identifier (possibly
  /// parenthesized), the left or right operand of an `==` test.
  static bool _isKDebugModeIdent(Expression expression) {
    if (expression is ParenthesizedExpression) {
      return _isKDebugModeIdent(expression.expression);
    }
    return (expression is SimpleIdentifier &&
            expression.name == 'kDebugMode') ||
        (expression is PrefixedIdentifier &&
            expression.identifier.name == 'kDebugMode');
  }

  /// Walks [unit].
  void collect(CompilationUnit unit) => unit.accept(this);

  @override
  void visitAssertStatement(AssertStatement node) {
    _assertDepth++;
    super.visitAssertStatement(node);
    _assertDepth--;
  }

  @override
  void visitIfStatement(IfStatement node) {
    final debugMode = _isPositiveDebugGuard(node.expression);
    node.expression.accept(this);
    if (debugMode) _debugModeDepth++;
    node.thenStatement.accept(this);
    if (debugMode) _debugModeDepth--;
    node.elseStatement?.accept(this);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'registerExtension') {
      final arguments = node.argumentList.arguments;
      final first = arguments.isEmpty ? null : arguments.first;
      registrations.add(
        XrayRegistrationFinding(
          offset: node.methodName.offset,
          method: first is SimpleStringLiteral ? first.value : null,
          guarded: _guarded,
        ),
      );
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final left = node.leftHandSide;
    final target = left is SimpleIdentifier
        ? left
        : left is IndexExpression
        ? left.target
        : null;
    if (target is SimpleIdentifier &&
        mutableTopLevelNames.contains(target.name) &&
        !_guarded) {
      unguardedStateWrites.add(node.offset);
    }
    super.visitAssignmentExpression(node);
  }

  /// Records `++x` / `--x` on a top-level mutable identifier — the prefix
  /// forms `visitPostfixExpression` does not cover.
  @override
  void visitPrefixExpression(PrefixExpression node) {
    final operand = node.operand;
    final increments =
        node.operator.type == TokenType.PLUS_PLUS ||
        node.operator.type == TokenType.MINUS_MINUS;
    if (increments &&
        operand is SimpleIdentifier &&
        mutableTopLevelNames.contains(operand.name) &&
        !_guarded) {
      unguardedStateWrites.add(node.offset);
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    final operand = node.operand;
    if (operand is SimpleIdentifier &&
        mutableTopLevelNames.contains(operand.name) &&
        !_guarded) {
      unguardedStateWrites.add(node.offset);
    }
    super.visitPostfixExpression(node);
  }
}

/// Collects the phase-body closures of one durable task class.
final class PhaseBodyFinder extends RecursiveAstVisitor<void> {
  final List<FunctionBody> bodies = <FunctionBody>[];

  void collect(ClassDeclaration node) => node.accept(this);

  @override
  void visitNamedArgument(NamedArgument node) {
    final name = node.name.lexeme;
    final expression = node.argumentExpression;
    if (phaseBodyArguments.contains(name) && expression is FunctionExpression) {
      bodies.add(expression.body);
      return;
    }
    super.visitNamedArgument(node);
  }
}

/// Collects the non-deterministic tokens one phase body reads.
final class PhaseClockFinder extends RecursiveAstVisitor<void> {
  final List<IdentityDeterminismFinding> tokens =
      <IdentityDeterminismFinding>[];

  void collect(AstNode node) => node.visitChildren(this);

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final name = node.methodName.name;
    // A bare `Random()` / `Uuid()` is parsed as a callee-named invocation, not
    // an instance creation: only the resolver knows it constructs.
    if (target == null &&
        IdentityDeterminismRules.bannedGeneratorTypes.contains(name)) {
      tokens.add(IdentityDeterminismFinding('$name()', node.offset));
      return;
    }
    if (target is SimpleIdentifier) {
      if (target.name == 'DateTime' &&
          IdentityDeterminismRules.bannedDateTimeStatics.contains(name)) {
        tokens.add(IdentityDeterminismFinding('DateTime.$name()', node.offset));
        return;
      }
      // A prefixed generator (`math.Random()`, `uuid.Uuid()`) carries the
      // constructor in the method name; the target is only the import prefix.
      if (IdentityDeterminismRules.bannedGeneratorTypes.contains(target.name) ||
          IdentityDeterminismRules.bannedGeneratorTypes.contains(name)) {
        tokens.add(
          IdentityDeterminismFinding('${target.name}.$name()', node.offset),
        );
        return;
      }
    }

    // An import-prefixed type: `core.DateTime.now()` — the target is the
    // prefixed type and the method name is the static.
    if (target is PrefixedIdentifier) {
      final type = target.identifier.name;
      if (IdentityDeterminismRules.bannedGeneratorTypes.contains(type) ||
          (type == 'DateTime' &&
              IdentityDeterminismRules.bannedDateTimeStatics.contains(name))) {
        tokens.add(
          IdentityDeterminismFinding(
            '${target.prefix.name}.$type.$name()',
            node.offset,
          ),
        );
        return;
      }
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final rawType = node.constructorName.type
        .toSource()
        .split('<')
        .first
        .trim();
    // The analyzer folds a named constructor into the type source, so
    // `new DateTime.now()` has type "DateTime.now" and no constructor name.
    final segments = rawType.split('.');
    final simpleTypeName = segments.last;
    if (IdentityDeterminismRules.bannedGeneratorTypes.contains(
      simpleTypeName,
    )) {
      tokens.add(IdentityDeterminismFinding('$rawType()', node.offset));
    } else if (segments.length > 1 &&
        segments[segments.length - 2] == 'DateTime' &&
        IdentityDeterminismRules.bannedDateTimeStatics.contains(
          simpleTypeName,
        )) {
      tokens.add(
        IdentityDeterminismFinding('DateTime.$simpleTypeName()', node.offset),
      );
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final prefix = node.prefix.name;
    final member = node.identifier.name;
    if (prefix == 'DateTime' &&
        IdentityDeterminismRules.bannedDateTimeStatics.contains(member)) {
      tokens.add(IdentityDeterminismFinding('DateTime.$member', node.offset));
    }
  }
}
