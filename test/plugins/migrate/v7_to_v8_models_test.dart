import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/v7_to_v8_models.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// The value types the v7 -> v8 codemod reports with.
void main() {
  group('V7ToV8Edit', () {
    test('end is the exclusive offset', () {
      const edit = V7ToV8Edit(
        offset: 10,
        length: 4,
        replacement: 'v8',
        line: 2,
        reason: 'renamed',
      );
      expect(edit.end, 14);
    });
  });

  group('V7ToV8Diagnostic', () {
    const diagnostic = V7ToV8Diagnostic(
      rule: BoundaryRule.noHivePersistence,
      line: 3,
      column: 7,
      message: 'HiveCePersistenceDescriptor remains',
    );

    test('carries the rule wire code', () {
      expect(diagnostic.code, 'ZFA013');
    });

    test('reportLine ends with the rule fix hint', () {
      expect(
        diagnostic.reportLine,
        startsWith('ZFA013 3:7: HiveCePersistenceDescriptor remains'),
      );
      expect(diagnostic.reportLine, contains('--> fix: '));
      expect(
        diagnostic.reportLine,
        contains(BoundaryRule.noHivePersistence.fixHint),
      );
    });
  });

  group('V7ToV8FileResult', () {
    test('changed compares output with input', () {
      const unchanged = V7ToV8FileResult(
        path: 'lib/a.dart',
        input: 'void main() {}',
        output: 'void main() {}',
        edits: [],
        diagnostics: [],
      );
      expect(unchanged.changed, isFalse);

      final changed = V7ToV8FileResult(
        path: 'lib/a.dart',
        input: 'void main() {}',
        output: 'void main() { }',
        edits: const [
          V7ToV8Edit(
            offset: 11,
            length: 0,
            replacement: ' ',
            line: 1,
            reason: 'spaced',
          ),
        ],
        diagnostics: const [],
      );
      expect(changed.changed, isTrue);
    });

    test('reportLines lists edits then diagnostics', () {
      const result = V7ToV8FileResult(
        path: 'lib/a.dart',
        input: 'in',
        output: 'out',
        edits: [
          V7ToV8Edit(
            offset: 0,
            length: 2,
            replacement: 'out',
            line: 1,
            reason: 'renamed',
          ),
        ],
        diagnostics: [
          V7ToV8Diagnostic(
            rule: BoundaryRule.noHivePersistence,
            line: 2,
            column: 1,
            message: 'Hive remains',
          ),
        ],
      );
      expect(result.reportLines, hasLength(2));
      expect(result.reportLines.first, 'rewrite lib/a.dart:1: renamed');
      expect(
        result.reportLines.last,
        contains('ZFA013 lib/a.dart:2:1: Hive remains'),
      );
    });
  });
}
