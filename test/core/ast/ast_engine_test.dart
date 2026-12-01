import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/ast_helper.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/ast/node_finder.dart';
import 'package:zuraffa_codegen/src/core/ast/ast_modifier.dart';
import 'package:zuraffa_codegen/src/core/ast/append_executor.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/method_append_strategy.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/export_append_strategy.dart';

void main() {
  const source = '''
library demo;

import 'dart:async';
import 'package:meta/meta.dart';

part 'demo.g.dart';

/// A user.
class User {
  final String name;

  User(this.name);

  String greet() => 'hi \$name';
}

class Admin extends User {
  Admin(super.name);
}
''';

  group('FileParser', () {
    test('parses a string into a compilation unit without throwing', () {
      final unit = FileParser.parseString(source);
      expect(unit.declarations, isNotEmpty);
    });

    test('AstHelper.sourceOf recovers exact source text by offsets', () {
      final unit = FileParser.parseString(source);
      final cls = NodeFinder.findClass(unit, 'User');
      expect(cls, isNotNull);
      final text = AstHelper.sourceOf(cls!, source);
      expect(text, contains('class User'));
      expect(text, contains('String greet()'));
    });
  });

  group('NodeFinder', () {
    test('finds a class by name', () {
      final unit = FileParser.parseString(source);
      expect(
        NodeFinder.findClass(unit, 'User')?.namePart.typeName.lexeme,
        'User',
      );
      expect(NodeFinder.findClass(unit, 'Missing'), isNull);
    });

    test('finds a method on a class', () {
      final unit = FileParser.parseString(source);
      final user = NodeFinder.findClass(unit, 'User')!;
      expect(NodeFinder.findMethod(user, 'greet'), isNotNull);
      expect(NodeFinder.findMethod(user, 'nope'), isNull);
    });

    test('detects an existing import and export', () {
      final unit = FileParser.parseString(source);
      expect(NodeFinder.hasImport(unit, 'package:meta/meta.dart'), isTrue);
      expect(NodeFinder.hasImport(unit, 'package:other/other.dart'), isFalse);
      expect(NodeFinder.hasExport(unit, 'demo.g.dart'), isFalse);
    });
  });

  group('AstModifier — non-destructive insertion', () {
    test(
      'adds an import after the last existing import, preserving the rest',
      () {
        final out = AstModifier.addImport(
          source,
          "import 'package:extra/extra.dart';",
        );
        expect(out, contains("import 'package:extra/extra.dart';"));
        // original content preserved verbatim
        expect(out, contains("import 'dart:async';"));
        expect(out, contains('class User'));
        expect(out, contains('String greet()'));
        // inserted in the directive region, before the first declaration
        final importIdx = out.indexOf("import 'package:extra/extra.dart';");
        final classIdx = out.indexOf('class User');
        expect(importIdx, lessThan(classIdx));
      },
    );

    test('adds an export directive idempotently', () {
      final once = AstModifier.addExport(source, "export 'demo.g.dart';");
      final twice = AstModifier.addExport(once, "export 'demo.g.dart';");
      expect(once, equals(twice));
      expect(
        "export 'demo.g.dart';".allMatches(once).length,
        1,
        reason: 'the export directive appears exactly once',
      );
    });

    test(
      'adds a method into a class body without dropping existing members',
      () {
        final out = AstModifier.addMethod(source, 'User', 'int age() => 1;');
        expect(out, contains('int age()'));
        expect(out, contains('String greet()'), reason: 'existing method kept');
        expect(out, contains('User(this.name);'), reason: 'constructor kept');
      },
    );

    test('adding an import twice is idempotent', () {
      final once = AstModifier.addImport(
        source,
        "import 'package:extra/extra.dart';",
      );
      final twice = AstModifier.addImport(
        once,
        "import 'package:extra/extra.dart';",
      );
      expect(once, equals(twice));
    });

    test('addImport lands before a part directive, not after it', () {
      final out = AstModifier.addImport(
        source,
        "import 'package:extra/extra.dart';",
      );
      final importIdx = out.indexOf("import 'package:extra/extra.dart';");
      final partIdx = out.indexOf("part 'demo.g.dart';");
      expect(importIdx, greaterThanOrEqualTo(0));
      expect(
        importIdx,
        lessThan(partIdx),
        reason: 'import must precede the part directive',
      );
      // The spliced result still parses without directive-order errors.
      final unit = FileParser.parseString(out);
      expect(unit.directives, isNotEmpty);
    });

    test('addImport is not glued onto the previous token', () {
      final out = AstModifier.addImport(
        source,
        "import 'package:extra/extra.dart';",
      );
      // The new import sits on its own line, not `…meta.dart';import …`.
      expect(out, isNot(contains("';import 'package:extra/extra.dart'")));
    });

    test('addImport lands below a leading license header', () {
      const headered = '// Copyright 2026\n/// Docs.\nclass A {}\n';
      final out = AstModifier.addImport(headered, "import 'dart:math';");
      final copyrightIdx = out.indexOf('// Copyright 2026');
      final importIdx = out.indexOf("import 'dart:math';");
      expect(copyrightIdx, greaterThanOrEqualTo(0));
      expect(
        importIdx,
        greaterThan(copyrightIdx),
        reason: 'the import must not displace the license header',
      );
    });

    test('addMethod is idempotent for a named constructor', () {
      final once = AstModifier.addMethod(source, 'User', 'User.named();');
      final twice = AstModifier.addMethod(once, 'User', 'User.named();');
      expect(
        once,
        equals(twice),
        reason: 'appending the same constructor twice changes nothing',
      );
      expect('User.named();'.allMatches(once).length, 1);
    });

    test('addMethod preserves a multi-line raw string body', () {
      const withRaw = '''
class Repo {
  String get sql => r\'\'\'
select
  id
from t\'\'\';
}
''';
      final out = AstModifier.addMethod(withRaw, 'Repo', 'int count() => 1;');
      expect(out, contains('int count()'));
      // The raw string's internal column alignment is untouched.
      expect(out, contains('select\n  id\nfrom t'));
    });
  });

  group('AppendExecutor — idempotent AST merging', () {
    test('appends a method and an export through strategies', () {
      final executor = AppendExecutor([
        MethodAppendStrategy(
          className: 'User',
          methodName: 'age',
          methodSource: 'int age() => 1;',
        ),
        ExportAppendStrategy(uri: 'demo.g.dart'),
      ]);
      final out = executor.execute(source);
      expect(out, contains('int age()'));
      expect(out, contains("export 'demo.g.dart';"));
      expect(out, contains('String greet()'));
    });

    test('is idempotent: a second run changes nothing', () {
      final executor = AppendExecutor([
        MethodAppendStrategy(
          className: 'User',
          methodName: 'age',
          methodSource: 'int age() => 1;',
        ),
        ExportAppendStrategy(uri: 'demo.g.dart'),
      ]);
      final once = executor.execute(source);
      final twice = executor.execute(once);
      expect(twice, equals(once));
    });
  });
}
