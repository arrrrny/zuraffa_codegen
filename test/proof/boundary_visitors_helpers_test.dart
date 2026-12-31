import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for `boundary_visitors_helpers.dart` (AGENTS.md rule 11): the
/// `_FromWireVisitor` / `_WireCodecVisitor` AST visitors — and the
/// `_isPersistenceDescriptorTarget` / `_isImplName` / `_typeString` /
/// `_isResultType` helpers — moved here from
/// `boundary_visitors.dart` by the #2558 module-size decomposition. Exercised
/// through the public `BoundaryHygieneAuditor.auditSource`, pinning the ZFA004
/// collection of wire uses that the split added: bare tear-offs (a
/// `PrefixedIdentifier`, not an invocation) and `new X.fromWire` named-constructor
/// constructions (an `InstanceCreationExpression`, not an invocation) — issue
/// #2085.
void main() {
  group('ZFA004 wire-use collection (split visitors)', () {
    test('a bare fromWire tear-off is reported as ZFA004', () {
      final violations = BoundaryHygieneAuditor().auditSource(
        source: '''
class Order {
  factory Order.fromWire(Map<String, Object?> json) => Order();
  factory Order.fromTrusted(Map<String, Object?> json) => Order();
}

/// Bare tear-off, not an invocation — the #2085 PrefixedIdentifier case.
final Order Function(Map<String, Object?>) decode = Order.fromWire;
''',
        filePath: 'lib/src/domain/orders/order.dart',
      );

      expect(
        violations.where((v) => v.code == 'ZFA004'),
        isNotEmpty,
        reason:
            'a bare Order.fromWire tear-off must be collected by the '
            'split _FromWireVisitor/_WireCodecVisitor',
      );
    });

    test('new Order.fromWire named construction is reported as ZFA004', () {
      final violations = BoundaryHygieneAuditor().auditSource(
        source: '''
class Order {
  factory Order.fromWire(Map<String, Object?> json) => Order();
}

/// Named-constructor construction — the #2085 InstanceCreationExpression case.
final Order decoded = new Order.fromWire(<String, Object?>{'id': '1'});
''',
        filePath: 'lib/src/domain/orders/order.dart',
      );

      expect(
        violations.where((v) => v.code == 'ZFA004'),
        isNotEmpty,
        reason:
            'a new Order.fromWire construction must be collected by the '
            'split _FromWireVisitor/_WireCodecVisitor',
      );
    });

    test('a plain fromWire invocation is still reported as ZFA004', () {
      final violations = BoundaryHygieneAuditor().auditSource(
        source: '''
class Order {
  factory Order.fromWire(Map<String, Object?> json) => Order();
}

final Order decoded = Order.fromWire(<String, Object?>{'id': '1'});
''',
        filePath: 'lib/src/domain/orders/order.dart',
      );

      expect(violations.where((v) => v.code == 'ZFA004'), hasLength(1));
    });
  });
}
