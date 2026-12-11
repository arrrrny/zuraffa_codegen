import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/ast/node_finder.dart';

void main() {
  const source = '''
import 'dart:async';
import 'package:meta/meta.dart';

export 'demo.g.dart';

class User {
  final String name;
  int age = 0;

  User(this.name);

  String greet() => 'hi \$name';
}

class Admin {}
''';

  group('NodeFinder.findClass', () {
    test('finds a top-level class by name', () {
      final unit = FileParser.parseString(source);
      expect(
        NodeFinder.findClass(unit, 'User')?.namePart.typeName.lexeme,
        'User',
      );
    });

    test('returns null for a missing class', () {
      final unit = FileParser.parseString(source);
      expect(NodeFinder.findClass(unit, 'Missing'), isNull);
    });
  });

  group('NodeFinder.findMethod', () {
    test('finds a method declared on the class', () {
      final unit = FileParser.parseString(source);
      final user = NodeFinder.findClass(unit, 'User')!;
      expect(NodeFinder.findMethod(user, 'greet')?.name.lexeme, 'greet');
    });

    test('returns null for a missing method', () {
      final unit = FileParser.parseString(source);
      final user = NodeFinder.findClass(unit, 'User')!;
      expect(NodeFinder.findMethod(user, 'nope'), isNull);
    });
  });

  group('NodeFinder.findField', () {
    test('finds the field declaration holding a named variable', () {
      final unit = FileParser.parseString(source);
      final user = NodeFinder.findClass(unit, 'User')!;
      expect(NodeFinder.findField(user, 'age'), isNotNull);
      expect(NodeFinder.findField(user, 'name'), isNotNull);
    });

    test('returns null for a missing field', () {
      final unit = FileParser.parseString(source);
      final user = NodeFinder.findClass(unit, 'User')!;
      expect(NodeFinder.findField(user, 'missing'), isNull);
    });
  });

  group('NodeFinder.hasImport / hasExport', () {
    test('detects existing directives by URI', () {
      final unit = FileParser.parseString(source);
      expect(NodeFinder.hasImport(unit, 'dart:async'), isTrue);
      expect(NodeFinder.hasImport(unit, 'package:meta/meta.dart'), isTrue);
      expect(NodeFinder.hasExport(unit, 'demo.g.dart'), isTrue);
    });

    test('does not confuse an import with an export', () {
      final unit = FileParser.parseString(source);
      expect(NodeFinder.hasImport(unit, 'demo.g.dart'), isFalse);
      expect(NodeFinder.hasExport(unit, 'dart:async'), isFalse);
    });

    test('reports absent URIs as absent', () {
      final unit = FileParser.parseString(source);
      expect(NodeFinder.hasImport(unit, 'package:other/other.dart'), isFalse);
      expect(NodeFinder.hasExport(unit, 'package:other/other.dart'), isFalse);
    });
  });
}
