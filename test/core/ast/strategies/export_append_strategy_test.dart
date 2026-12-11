import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/export_append_strategy.dart';

void main() {
  group('ExportAppendStrategy', () {
    test('appends the barrel export', () {
      const strategy = ExportAppendStrategy(uri: 'demo.g.dart');
      final out = strategy.apply("export 'a.dart';\n");
      expect(out, contains("export 'demo.g.dart';"));
      expect(
        out.indexOf("export 'demo.g.dart';"),
        greaterThan(out.indexOf("export 'a.dart';")),
      );
    });

    test('is idempotent: a second apply changes nothing', () {
      const strategy = ExportAppendStrategy(uri: 'demo.g.dart');
      final once = strategy.apply('library demo;\n');
      expect(strategy.apply(once), once);
    });

    test('keeps existing directives and code untouched', () {
      const strategy = ExportAppendStrategy(uri: 'demo.g.dart');
      const source = "import 'dart:async';\n\nclass A {}\n";
      final out = strategy.apply(source);
      expect(out, contains("import 'dart:async';"));
      expect(out, contains('class A {}'));
      expect(
        out.indexOf("export 'demo.g.dart';"),
        greaterThan(out.indexOf("import 'dart:async';")),
      );
    });
  });
}
