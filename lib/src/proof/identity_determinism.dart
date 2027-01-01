/// The single ZFA009 non-determinism detector shared by every path that
/// validates `ZfaTask.extractIdentity`: the boundary auditor (`zfa proof
/// check`), the proof-chain source seam, and the usecase emitter's `validate`
/// (`zfa_generate_usecase`).
///
/// One rule, one table (AGENTS.md BEHAVIOR-CONTRACT MATRIX): a durable task
/// identity must derive solely from canonical input fields, so the same
/// `extractIdentity` body has to get the same verdict no matter which surface
/// examines it. Before this module the three paths carried independent copies
/// that drifted — the emitter accepted an identity the auditor rejected. They
/// now all delegate here, so the rule cannot diverge per path.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// One non-deterministic token found in an `extractIdentity` body.
///
/// [token] is the rendered offence (e.g. `Uuid`, `Object.hash`,
/// `context.traceId`); [offset] is its byte offset in the scanned source, so a
/// caller with a [LineInfo] can attribute a precise line and column.
class IdentityDeterminismFinding {
  /// Creates a finding of [token] at [offset].
  const IdentityDeterminismFinding(this.token, this.offset);

  /// The rendered non-deterministic token.
  final String token;

  /// The byte offset of the offending node in the scanned source.
  final int offset;

  @override
  String toString() => '$token@$offset';
}

/// Scans one `extractIdentity` body for non-deterministic constructs.
///
/// [node] is the body to scan (an [ExpressionFunctionBody], a [BlockFunctionBody]
/// or the `extractIdentity` argument expression); its children are visited.
/// [intentParamNames] are the closure's parameter names — a property access
/// rooted on one of them (`input.deadline`, `input.traceId`) is canonical
/// domain input and passes; the same member on a runtime-context receiver
/// (`context.deadline`, `ctx.traceId`, `this.context.spanId`) is ephemeral and
/// is reported.
///
/// Reporting returns early at the root of a chain (`context.clock` inside
/// `context.clock.nowMillis`, `Uuid` inside `Uuid().v4()`) so one expression
/// yields one finding, never a stack of noise.
List<IdentityDeterminismFinding> scanIdentityDeterminism(
  AstNode node, {
  Set<String> intentParamNames = const <String>{},
}) {
  final scanner = _IdentityDeterminismScanner(
    intentParamNames: intentParamNames,
  );
  node.visitChildren(scanner);
  return List<IdentityDeterminismFinding>.unmodifiable(scanner.findings);
}

/// The canonical banned sets, exposed so a matrix test can pin every path to
/// the same rule without re-deriving it.
abstract final class IdentityDeterminismRules {
  /// Runtime-context receivers whose ephemeral members are non-deterministic.
  static const Set<String> contextReceiverNames = <String>{
    'context',
    '_context',
    'ctx',
  };

  /// The ephemeral members that make a context receiver non-deterministic.
  static const Set<String> ephemeralContextMembers = <String>{
    'traceId',
    'spanId',
    'deadline',
    'clock',
    'cancellation',
    'budget',
  };

  /// `DateTime` statics that read the wall clock.
  static const Set<String> bannedDateTimeStatics = <String>{'now', 'timestamp'};

  /// Random / identity generators.
  static const Set<String> bannedGeneratorTypes = <String>{
    'Uuid',
    'Ulid',
    'Random',
    'Stopwatch',
  };

  /// `Object` statics that read a process-seeded hash.
  static const Set<String> bannedObjectStatics = <String>{
    'hash',
    'hashAll',
    'hashAllUnordered',
  };
}

final class _IdentityDeterminismScanner extends RecursiveAstVisitor<void> {
  _IdentityDeterminismScanner({required this.intentParamNames});

  final Set<String> intentParamNames;
  final List<IdentityDeterminismFinding> findings =
      <IdentityDeterminismFinding>[];

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final prefix = node.prefix.name;
    final member = node.identifier.name;

    if (_isEphemeralContextAccess(receiverName: prefix, memberName: member)) {
      _report(node, '$prefix.$member');
      return;
    }

    if (prefix == 'DateTime' &&
        IdentityDeterminismRules.bannedDateTimeStatics.contains(member)) {
      _report(node, 'DateTime.$member');
      return;
    }

    if (prefix == 'Object' &&
        IdentityDeterminismRules.bannedObjectStatics.contains(member)) {
      _report(node, 'Object.$member');
      return;
    }

    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    final member = node.propertyName.name;

    if (target is SimpleIdentifier &&
        _isEphemeralContextAccess(
          receiverName: target.name,
          memberName: member,
        )) {
      _report(node, '${target.name}.$member');
      return;
    }

    if (target is PropertyAccess &&
        target.target is ThisExpression &&
        _isEphemeralContextAccess(
          receiverName: target.propertyName.name,
          memberName: member,
        )) {
      _report(node, 'this.${target.propertyName.name}.$member');
      return;
    }

    super.visitPropertyAccess(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final name = node.methodName.name;

    // Unresolved constructor call: Uuid(), Random(), Stopwatch()
    if (target == null &&
        IdentityDeterminismRules.bannedGeneratorTypes.contains(name)) {
      _report(node, name);
      super.visitMethodInvocation(node);
      return;
    }

    // Static / named constructor call: DateTime.now(), Random.secure()
    if (target is SimpleIdentifier) {
      if (target.name == 'DateTime' &&
          IdentityDeterminismRules.bannedDateTimeStatics.contains(name)) {
        _report(node, 'DateTime.$name');
        super.visitMethodInvocation(node);
        return;
      }
      if (target.name == 'Object' &&
          IdentityDeterminismRules.bannedObjectStatics.contains(name)) {
        _report(node, 'Object.$name');
        super.visitMethodInvocation(node);
        return;
      }
      if (IdentityDeterminismRules.bannedGeneratorTypes.contains(target.name)) {
        _report(node, target.name);
        super.visitMethodInvocation(node);
        return;
      }
      // Import-prefixed construction: `math.Random()` — the target is the
      // import prefix and the constructor is the method name.
      if (IdentityDeterminismRules.bannedGeneratorTypes.contains(name)) {
        _report(node, '${target.name}.$name');
        super.visitMethodInvocation(node);
        return;
      }
    }

    // Import-prefixed type: `core.DateTime.now()` — the target is the
    // prefixed type and the method name is the static.
    if (target is PrefixedIdentifier) {
      final type = target.identifier.name;
      if (IdentityDeterminismRules.bannedGeneratorTypes.contains(type)) {
        _report(node, '${target.prefix.name}.$type.$name');
        super.visitMethodInvocation(node);
        return;
      }
      if (type == 'DateTime' &&
          IdentityDeterminismRules.bannedDateTimeStatics.contains(name)) {
        _report(node, '${target.prefix.name}.$type.$name');
        super.visitMethodInvocation(node);
        return;
      }
      if (type == 'Object' &&
          IdentityDeterminismRules.bannedObjectStatics.contains(name)) {
        _report(node, '${target.prefix.name}.$type.$name');
        super.visitMethodInvocation(node);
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
      _report(node, rawType);
    } else if (segments.length > 1 &&
        segments[segments.length - 2] == 'DateTime' &&
        IdentityDeterminismRules.bannedDateTimeStatics.contains(
          simpleTypeName,
        )) {
      _report(node, 'DateTime.$simpleTypeName');
    }
    super.visitInstanceCreationExpression(node);
  }

  bool _isEphemeralContextAccess({
    required String receiverName,
    required String memberName,
  }) {
    if (intentParamNames.contains(receiverName)) {
      return false;
    }
    return IdentityDeterminismRules.contextReceiverNames.contains(
          receiverName,
        ) &&
        IdentityDeterminismRules.ephemeralContextMembers.contains(memberName);
  }

  void _report(AstNode node, String token) {
    findings.add(IdentityDeterminismFinding(token, node.offset));
  }
}
