import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/ast_modifier.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';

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

    test('an unnamed constructor is idempotent on itself', () {
      const ctorSource = 'class Foo {\n  Foo();\n}\n';
      expect(AstModifier.addMethod(ctorSource, 'Foo', 'Foo();'), ctorSource);
      expect(AstModifier.addMethod(ctorSource, 'Foo', 'Foo() {}'), ctorSource);
      expect(AstModifier.addMethod(ctorSource, 'Foo', 'Foo();'), ctorSource);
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

  group('AstModifier.addMethod on an empty class body', () {
    test('converts `class Foo;` into a block body before splicing', () {
      const source = 'class Foo;\n';
      final out = AstModifier.addMethod(source, 'Foo', 'void m() {}');
      expect(out, 'class Foo {\n  void m() {}\n}\n');
    });

    test('is idempotent after the body is converted', () {
      const source = 'class Foo;\n';
      final once = AstModifier.addMethod(source, 'Foo', 'void m() {}');
      expect(AstModifier.addMethod(once, 'Foo', 'void m() {}'), once);
    });

    test('does not double the space before a shorthand body', () {
      const source = 'class Foo ;\n';
      final out = AstModifier.addMethod(source, 'Foo', 'void m() {}');
      expect(out, 'class Foo {\n  void m() {}\n}\n');
    });
  });

  group('AstModifier.addMethod member identity', () {
    test('a getter and a setter of the same name are distinct', () {
      const source = 'class A {\n  int get value => 1;\n}\n';
      final out = AstModifier.addMethod(source, 'A', 'set value(int v) {}');
      expect(out, contains('set value(int v) {}'));
    });

    test('re-adding the setter is idempotent', () {
      const source = 'class A {\n  int get value => 1;\n}\n';
      final once = AstModifier.addMethod(source, 'A', 'set value(int v) {}');
      expect(AstModifier.addMethod(once, 'A', 'set value(int other) {}'), once);
    });

    test('a getter is idempotent against itself', () {
      const source = 'class A {\n  int get value => 1;\n}\n';
      expect(AstModifier.addMethod(source, 'A', 'int get value => 2;'), source);
    });

    test('an operator and a method are distinct identities', () {
      const source = 'class A {\n  int operator +(int other) => 0;\n}\n';
      final out = AstModifier.addMethod(
        source,
        'A',
        'int plus(int other) => 0;',
      );
      expect(out, contains('int plus(int other) => 0;'));
      expect(
        AstModifier.addMethod(out, 'A', 'int operator +(int o) => 1;'),
        out,
      );
    });

    test('a method and a getter of the same name are distinct', () {
      const source = 'class A {\n  int x() => 1;\n}\n';
      final out = AstModifier.addMethod(source, 'A', 'int get x => 1;');
      expect(out, contains('int get x => 1;'));
    });

    test('recognizes every variable of a multi-variable field', () {
      const source = 'class A {\n  int a, b;\n}\n';
      expect(AstModifier.addMethod(source, 'A', 'int a;'), source);
      expect(AstModifier.addMethod(source, 'A', 'int b;'), source);
      expect(AstModifier.addMethod(source, 'A', 'int c;'), contains('int c;'));
    });
  });

  group('AstModifier directive spacing', () {
    test('addImport does not lead with a newline on an empty file', () {
      expect(
        AstModifier.addImport('', "import 'dart:async';"),
        "import 'dart:async';\n",
      );
    });

    test('addExport does not lead with a newline on an empty file', () {
      expect(
        AstModifier.addExport('', "export 'a.dart';"),
        "export 'a.dart';\n",
      );
    });

    test('addImport keeps one blank line after a header', () {
      const source = '// Copyright 2026.\n\nclass A {}\n';
      final out = AstModifier.addImport(source, "import 'dart:async';");
      expect(out, startsWith('// Copyright 2026.\n\nimport'));
      expect(out, isNot(contains('\n\n\n')));
    });

    test('addImport lands after a trailing comment with no final newline', () {
      const source = '// only a comment';
      final out = AstModifier.addImport(source, "import 'dart:async';");
      expect(out, startsWith('// only a comment\nimport \'dart:async\';\n'));
      expect(out, isNot(contains('\nimport \'dart:async\';\n// only')));
    });

    test('addImport does not double the break between adjacent imports', () {
      const source = "import 'a.dart';\nimport 'b.dart';\n";
      expect(
        AstModifier.addImport(source, "import 'c.dart';"),
        "import 'a.dart';\nimport 'b.dart';\nimport 'c.dart';\n",
      );
    });

    test('addExport does not double the break between adjacent exports', () {
      const source = "export 'a.dart';\nexport 'b.dart';\n";
      expect(
        AstModifier.addExport(source, "export 'c.dart';"),
        "export 'a.dart';\nexport 'b.dart';\nexport 'c.dart';\n",
      );
    });

    test('addImport keeps CRLF line endings intact', () {
      const source = "import 'a.dart';\r\n";
      expect(
        AstModifier.addImport(source, "import 'b.dart';"),
        "import 'a.dart';\r\nimport 'b.dart';\r\n",
      );
    });

    test('addExport keeps CRLF line endings intact', () {
      const source = "export 'a.dart';\r\n";
      expect(
        AstModifier.addExport(source, "export 'b.dart';"),
        "export 'a.dart';\r\nexport 'b.dart';\r\n",
      );
    });
  });

  group('AstModifier.parseStrict and multi-line members', () {
    test('addMethod refuses syntactically invalid source via parseStrict', () {
      expect(
        () => AstModifier.addMethod('class A { void ( ', 'A', 'int x() {}'),
        throwsA(isA<FileParserException>()),
      );
    });

    test(
      'addMethod refuses syntactically invalid methodSource via parseStrict',
      () {
        expect(
          () => AstModifier.addMethod('class A {}', 'A', 'void ( ) {}'),
          throwsA(isA<FileParserException>()),
        );
      },
    );

    test('indents every non-empty line of a multi-line member, blank lines stay blank', () {
      const source = 'class A {\n  void a() {}\n}\n';
      final out = AstModifier.addMethod(
        source,
        'A',
        'int value() {\n\nreturn 1;\n}',
      );
      expect(out, contains('  int value() {\n\n  return 1;\n  }'));
    });
  });
}
