/// The AST finders behind `zfa proof check --app`'s hygiene rules.
///
/// `AppHygieneAuditor` owns the rules and their reporting; these visitors do
/// the mechanical collection each rule reads: the `CancelToken` references
/// (`ZFA017`), the phase-body closures of a durable task, and the wall-clock /
/// random tokens a phase body reads (`ZFA018`).
library;

import 'package:analyzer/dart/ast/ast.dart';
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
    super.visitMethodInvocation(node);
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
