import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/ast_modifier.dart';

void main() {
  group('AstModifier.addImport', () {
    test('inserts after the last import', () {
      const source = "import 'dart:async';\n\nclass A {}\n";
      final out = AstModifier.addImport(source, "import 'package:x/x.dart';");
      expect(
        out,
        startsWith("import 'dart:async';\nimport 'package:x/x.dart';\n"),
      );
      expect(out, endsWith('class A {}\n'));
    });

    test('is idempotent for an already imported URI', () {
      const source = "import 'package:x/x.dart';\n";
      expect(
        AstModifier.addImport(source, "import 'package:x/x.dart';"),
        source,
      );
    });

    test('lands after the library directive when there are no imports', () {
      const source = 'library demo;\n\nclass A {}\n';
      final out = AstModifier.addImport(source, "import 'dart:async';");
      expect(out, startsWith('library demo;\n'));
      expect(out, contains("import 'dart:async';"));
    });

    test('lands below a leading license comment block', () {
      const source =
          '// Copyright 2026.\n// All rights reserved.\n\nclass A {}\n';
      final out = AstModifier.addImport(source, "import 'dart:async';");
      expect(out, startsWith('// Copyright 2026.\n// All rights reserved.\n'));
      expect(out.indexOf("import 'dart:async';"), greaterThan(0));
      expect(out.indexOf('class A'), greaterThan(out.indexOf('import')));
    });

    test('anchors at the top when there is no header or directive', () {
      const source = 'class A {}\n';
      final out = AstModifier.addImport(source, "import 'dart:async';");
      expect(out, contains("import 'dart:async';\nclass A {}\n"));
      expect(
        out.indexOf("import 'dart:async';"),
        lessThan(out.indexOf('class A')),
      );
    });
  });

  group('AstModifier.addExport', () {
    test('inserts after the last export', () {
      const source = "export 'a.dart';\nexport 'b.dart';\n";
      final out = AstModifier.addExport(source, "export 'c.dart';");
      expect(
        out,
        startsWith("export 'a.dart';\nexport 'b.dart';\nexport 'c.dart';\n"),
      );
    });

    test('anchors after imports when no export exists', () {
      const source = "import 'dart:async';\n\nclass A {}\n";
      final out = AstModifier.addExport(source, "export 'demo.g.dart';");
      expect(out, startsWith("import 'dart:async';\nexport 'demo.g.dart';\n"));
      expect(out, endsWith('class A {}\n'));
    });

    test('is idempotent for an already exported URI', () {
      const source = "export 'demo.g.dart';\n";
      expect(AstModifier.addExport(source, "export 'demo.g.dart';"), source);
    });
  });

  group('AstModifier.addMethod', () {
    const source = '''
class User {
  final String name;

  User(this.name);
}
''';

    test('splices the member before the closing brace, keeping the rest', () {
      final out = AstModifier.addMethod(source, 'User', 'int age() => 1;');
      expect(out, contains('int age() => 1;'));
      expect(out, contains('User(this.name);'));
      expect(out.trimRight().endsWith('}'), isTrue);
      expect(out.indexOf('int age()'), lessThan(out.lastIndexOf('}')));
    });

    test('is idempotent by method name', () {
      final once = AstModifier.addMethod(source, 'User', 'int age() => 1;');
      final twice = AstModifier.addMethod(once, 'User', 'int age() => 2;');
      expect(twice, once);
    });

    test('treats a named constructor as its own identity', () {
      final out = AstModifier.addMethod(
        source,
        'User',
        'User.named(String name) : this.name = name;',
      );
      expect(out, contains('User.named'));
      final again = AstModifier.addMethod(
        out,
        'User',
        'User.named(String other) : this.name = other;',
      );
      expect(again, out);
    });

    test('indents the new member like the existing ones', () {
      const twoSpace = 'class A {\n  void a() {}\n}\n';
      final out = AstModifier.addMethod(twoSpace, 'A', 'void b() {}');
      expect(out, contains('\n  void b() {}'));
    });

    test('returns the source unchanged for a missing class', () {
      expect(AstModifier.addMethod(source, 'Missing', 'void x() {}'), source);
    });
  });
}
