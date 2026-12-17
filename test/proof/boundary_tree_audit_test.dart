import 'dart:io';

import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for the tree-scoped audit helpers (AGENTS.md rule 11): the
/// durable-task rules and the tree-context detectors.
void main() {
  List<BoundaryViolation> audit(
    String source, {
    String filePath = 'lib/src/app/checkout.dart',
    bool selfHost = false,
  }) => BoundaryHygieneAuditor().auditSource(
    source: source,
    filePath: filePath,
    selfHost: selfHost,
  );

  Iterable<String> codes(String source, {bool selfHost = false}) =>
      audit(source, selfHost: selfHost).map((violation) => violation.code);

  /// A `ZfaDurableUseCase` subclass whose `buildTask` passes [identityBody] as
  /// the `extractIdentity` map.
  String durable(String identityBody) =>
      'class CheckoutOrderUseCase extends ZfaDurableUseCase {\n'
      '  Object buildTask(CheckoutOrder input) {\n'
      '    return makeTask(\n'
      '      extractIdentity: (input) => <String, Object?>$identityBody,\n'
      '    );\n'
      '  }\n'
      '}\n';

  test('ZFA009 flags a wall-clock read in extractIdentity', () {
    expect(codes(durable("{'at': DateTime.now()}")), contains('ZFA009'));
  });

  test('ZFA009 accepts deterministic intent fields', () {
    expect(codes(durable("{'id': input.orderId}")), isNot(contains('ZFA009')));
  });

  test('ZFA004 flags hand-written wire plumbing in buildTask', () {
    expect(
      codes(durable('CheckoutOrder.fromWire(input.toWire())')),
      contains('ZFA004'),
    );
  });

  test('a self-host tree exempts the additive hygiene rules', () async {
    final root = Directory.systemTemp.createTempSync('zfa_self_');
    addTearDown(() => root.deleteSync(recursive: true));
    File('${root.path}/pubspec.yaml')
        .writeAsStringSync('name: zuraffa_codegen\n');
    File('${root.path}/lib/src/a.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('dynamic value;\n');

    final diagnostics = await BoundaryHygieneAuditor(root: root.path)
        .auditDirectory(root);
    expect(diagnostics.map((d) => d.code), isNot(contains('ZFA011')));
  });

  test('a foreign tree does not exempt them', () async {
    final root = Directory.systemTemp.createTempSync('zfa_foreign_');
    addTearDown(() => root.deleteSync(recursive: true));
    File('${root.path}/pubspec.yaml').writeAsStringSync('name: shopper\n');
    File('${root.path}/lib/src/a.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('dynamic value;\n');

    final diagnostics = await BoundaryHygieneAuditor(root: root.path)
        .auditDirectory(root);
    expect(diagnostics.map((d) => d.code), contains('ZFA011'));
  });
}
