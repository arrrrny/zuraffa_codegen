import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for the AST visitors (AGENTS.md rule 11): the additive
/// hygiene rules they detect (ZFA010-ZFA014).
void main() {
  Iterable<String> codes(String source) => BoundaryHygieneAuditor()
      .auditSource(source: source, filePath: 'lib/src/app/order.dart')
      .map((violation) => violation.code);

  test('ZFA010 flags a hand-written wire codec', () {
    const source =
        'class Order {\n'
        '  Map<String, Object?> toWire() => <String, Object?>{};\n'
        '  static Order fromWire(Map<String, Object?> wire) => Order();\n'
        '}\n';
    expect(codes(source), contains('ZFA010'));
  });

  test('ZFA011 flags a dynamic annotation', () {
    expect(codes('dynamic value;\n'), contains('ZFA011'));
  });

  test('ZFA012 flags a declared toJson', () {
    const source =
        'class Order {\n'
        '  Map<String, Object?> toJson() => <String, Object?>{};\n'
        '}\n';
    expect(codes(source), contains('ZFA012'));
  });

  test('ZFA013 flags the Hive persistence descriptor', () {
    expect(
      codes('const descriptor = ZfaPersistenceDescriptor.hiveCe();\n'),
      contains('ZFA013'),
    );
  });

  test('ZFA014 flags a lint suppression', () {
    expect(
      codes('// ignore: unused_element\nclass Order {}\n'),
      contains('ZFA014'),
    );
  });

  test('builder output is exempt from ZFA011 / ZFA012 / ZFA014', () {
    const body =
        '// ignore_for_file: type=lint\n'
        'final class Order {\n'
        '  final Map<String, dynamic> payload;\n'
        '  const Order(this.payload);\n'
        '  Map<String, Object?> toJson() => payload;\n'
        '}\n';
    final handWritten = BoundaryHygieneAuditor()
        .auditSource(source: body, filePath: 'lib/src/app/order.dart')
        .map((violation) => violation.code);
    expect(handWritten, containsAll(<String>['ZFA011', 'ZFA012', 'ZFA014']));

    final generated = BoundaryHygieneAuditor()
        .auditSource(
          source: '// GENERATED CODE - DO NOT MODIFY BY HAND\n$body',
          filePath: 'lib/src/app/order.g.dart',
        )
        .map((violation) => violation.code);
    for (final code in const <String>['ZFA011', 'ZFA012', 'ZFA014']) {
      expect(generated, isNot(contains(code)), reason: code);
    }
  });

  test('a clean class raises none of them', () {
    const source =
        'class Order {\n'
        '  final String id;\n'
        '  const Order(this.id);\n'
        '}\n';
    for (final code in ['ZFA010', 'ZFA011', 'ZFA012', 'ZFA014']) {
      expect(codes(source), isNot(contains(code)), reason: code);
    }
  });
}
