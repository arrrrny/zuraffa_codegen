/// Pairs with `lib/src/proof/proof_chain_visitors.dart`.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_visitors.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

List<ProofDiagnostic> audit(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  final diagnostics = <ProofDiagnostic>[];
  unit.accept(
    DurableIdentityAstVisitor(
      filePath: 'probe.dart',
      lineInfo: LineInfo.fromContent(source),
      diagnostics: diagnostics,
    ),
  );
  return diagnostics;
}

void main() {
  group('DurableIdentityAstVisitor', () {
    test('flags a ZfaTask without extractIdentity', () {
      final diagnostics = audit('''
void f() {
  const ZfaTask(name: 'x');
}
''');
      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, 'ZFA009');
      expect(
        diagnostics.single.message,
        contains('missing required `extractIdentity`'),
      );
      expect(diagnostics.single.fixHint, startsWith('--> fix:'));
    });

    test('flags a bare (non-const) ZfaTask call too', () {
      final diagnostics = audit('''
void f() {
  ZfaTask(name: 'x');
}
''');
      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, 'ZFA009');
    });

    test('flags an empty identity map', () {
      final diagnostics = audit('''
void f() {
  const ZfaTask(name: 'x', extractIdentity: (input) => {});
}
''');
      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.message, contains('returns an empty map'));
    });

    test('flags a non-deterministic identity', () {
      final diagnostics = audit('''
void f() {
  final t = ZfaTask(
    name: 'x',
    extractIdentity: (input) => {'id': DateTime.now().toString()},
  );
}
''');
      expect(diagnostics, hasLength(1));
      expect(
        diagnostics.single.message,
        contains('non-deterministic construct'),
      );
      expect(diagnostics.single.message, contains('DateTime.now'));
    });

    test('flags a static identity that never reads its input', () {
      final diagnostics = audit('''
void f() {
  final t = ZfaTask(
    name: 'x',
    extractIdentity: (input) => {'id': 'static'},
  );
}
''');
      expect(diagnostics, hasLength(1));
      expect(
        diagnostics.single.message,
        contains('does not reference its input parameter'),
      );
    });

    test('accepts a deterministic identity derived from input', () {
      final diagnostics = audit('''
void f() {
  final t = ZfaTask(
    name: 'x',
    extractIdentity: (input) => {'id': input.id},
  );
}
''');
      expect(diagnostics, isEmpty);
    });
  });

  group('ExtractIdentityBodyInspector', () {
    test('records the closure parameters and an empty-map return', () {
      final unit = parseString(
        content: 'void f() { final x = (value) => {}; }',
        throwIfDiagnostics: false,
      ).unit;
      final inspector = ExtractIdentityBodyInspector();
      unit.accept(inspector);
      expect(inspector.parameterNames, {'value'});
      expect(inspector.returnsEmptyMap, isTrue);
      expect(inspector.referencesAnyParameter, isFalse);
    });

    test('sees a parameter read on the left of a property access', () {
      final unit = parseString(
        content: 'void f() { final x = (input) { return input.id; }; }',
        throwIfDiagnostics: false,
      ).unit;
      final inspector = ExtractIdentityBodyInspector();
      unit.accept(inspector);
      expect(inspector.referencesAnyParameter, isTrue);
      expect(inspector.returnsEmptyMap, isFalse);
    });
  });
}
