import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/mandate/codegen_mandate_policy.dart';

/// The exemption zuraffa_codegen#627 asks for: a codegen-mandated delivery
/// (every delivered line emitted by `zuraffa_codegen`) exempts its test
/// files, so the portable E2E/audit suites no emitter can state are not a
/// mandate failure.
void main() {
  const policy = CodegenMandatePolicy();

  group('test files are exempt from the codegen mandate', () {
    test('a test/ subtree is exempt wherever it sits in the delivery', () {
      for (final path in <String>[
        'test/e2e/browser_core_e2e_test.dart',
        'greenfield/test/e2e/browser_core_e2e_test.dart',
        'greenfield/test/audit/zero_fallback_timers_audit_test.dart',
        'packages/core/test/domain/entity_test.dart',
        // A fixture under test/ is evidence too, not shipped code.
        'test/fixtures/entity.json',
      ]) {
        expect(
          policy.exemptionFor(path),
          CodegenMandateExemption.testFile,
          reason: path,
        );
        expect(policy.isCovered(path), isFalse, reason: path);
      }
    });

    test('integration_test/ is the same evidence', () {
      for (final path in <String>[
        'integration_test/app_test.dart',
        'greenfield/integration_test/app_flow.dart',
      ]) {
        expect(
          policy.exemptionFor(path),
          CodegenMandateExemption.testFile,
          reason: path,
        );
      }
    });

    test('a *_test.dart basename is exempt outside a test directory', () {
      for (final path in <String>[
        'lib/src/foo_test.dart',
        'tool/probe_test.dart',
        'foo_test.dart',
      ]) {
        expect(
          policy.exemptionFor(path),
          CodegenMandateExemption.testFile,
          reason: path,
        );
      }
    });

    test('path spellings normalize before matching', () {
      for (final path in <String>[
        './test/e2e/browser_core_e2e_test.dart',
        'test/e2e/',
        // A trailing separator on a file is the same file: the basename, not
        // the empty segment after it, is what the policy judges.
        'foo_test.dart/',
        '/Users/agent/repo/test/e2e/browser_core_e2e_test.dart',
        // Windows separators: a test fixture with a non-test basename, so the
        // directory segment is the only thing that can exempt it.
        r'greenfield\test\fixtures\data.json',
      ]) {
        expect(
          policy.exemptionFor(path),
          CodegenMandateExemption.testFile,
          reason: path,
        );
      }
    });
  });

  group('.. segments resolve before matching', () {
    test('test/../lib/src/prod.dart is not exempt (the traversal bypass)', () {
      expect(policy.exemptionFor('test/../lib/src/prod.dart'), isNull);
      expect(policy.isCovered('test/../lib/src/prod.dart'), isTrue);
    });

    test('integration_test\\..\\lib\\src\\prod.dart is not exempt', () {
      expect(
        policy.exemptionFor(r'integration_test\..\lib\src\prod.dart'),
        isNull,
      );
    });

    test('test\\..\\lib\\src\\prod.dart (Windows separator) is not exempt', () {
      expect(policy.exemptionFor(r'test\..\lib\src\prod.dart'), isNull);
    });

    test('a legitimate test/ subtree stays exempt after resolution', () {
      expect(
        policy.exemptionFor('packages/app/test/foo.dart'),
        CodegenMandateExemption.testFile,
      );
    });

    test('a legitimate *_test.dart basename stays exempt after resolution', () {
      expect(
        policy.exemptionFor('lib/src/foo_test.dart'),
        CodegenMandateExemption.testFile,
      );
    });
  });

  group('shipped code stays covered', () {
    test('lib, bin, tool, docs and example sources are covered', () {
      for (final path in <String>[
        'lib/src/plugins/entity/entity_plugin.dart',
        'bin/zfa.dart',
        'tool/mutation_gate.dart',
        'doc/codegen-mandate.md',
        'example/bin/zuraffa_codegen_example.dart',
        'pubspec.yaml',
      ]) {
        expect(policy.exemptionFor(path), isNull, reason: path);
        expect(policy.isCovered(path), isTrue, reason: path);
      }
    });

    test('a segment is matched whole, never as a prefix', () {
      for (final path in <String>[
        'contest/entry.dart',
        'latest/data.dart',
        'testament/notes.dart',
        'lib/src/testing/fake.dart',
      ]) {
        expect(policy.exemptionFor(path), isNull, reason: path);
      }
    });

    test('a file merely NAMED test is not a test directory', () {
      for (final path in <String>[
        'test',
        'integration_test',
        'fixtures/test',
      ]) {
        expect(policy.exemptionFor(path), isNull, reason: path);
      }
    });

    test('an empty or root-only path is covered', () {
      for (final path in <String>['', '/', '.', './']) {
        expect(policy.exemptionFor(path), isNull, reason: '"$path"');
      }
    });
  });

  group('the exemption carries its reason', () {
    test('testFile names itself and justifies the exemption', () {
      expect(CodegenMandateExemption.testFile.name, 'testFile');
      expect(CodegenMandateExemption.testFile.reason, isNotEmpty);
      expect(
        CodegenMandateExemption.testFile.reason,
        'test files are evidence, not shipped runtime surface',
      );
    });
  });

  group('doc/codegen-mandate.md documents the policy', () {
    late String doc;
    setUp(() {
      doc = File('doc/codegen-mandate.md').readAsStringSync();
    });

    test('it states the exemption and names the policy API', () {
      expect(doc, contains('CodegenMandatePolicy'));
      expect(doc, contains('CodegenMandateExemption'));
      expect(doc.toLowerCase(), contains('exempt'));
    });

    test('every exemption value is documented', () {
      for (final value in CodegenMandateExemption.values) {
        expect(doc, contains(value.name), reason: value.name);
      }
    });
  });
}
