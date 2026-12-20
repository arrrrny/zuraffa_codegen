import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';

void main() {
  group('FileParser.parseString', () {
    test('turns source text into a typed compilation unit', () {
      final unit = FileParser.parseString('class User {}');
      expect(unit, isA<CompilationUnit>());
      expect(unit.declarations.single, isA<ClassDeclaration>());
    });

    test('keeps offsets lossless so exact slices can be recovered', () {
      const source = "import 'dart:async';\n\nclass User {}\n";
      final unit = FileParser.parseString(source);
      final cls = unit.declarations.whereType<ClassDeclaration>().single;
      expect(source.substring(cls.offset, cls.end), 'class User {}');
    });

    test('parses the latest language features', () {
      // A null-aware element (`?value`) is a recent language feature; a parser
      // stuck on an older feature set yields an error node instead.
      final unit = FileParser.parseString('''
List<int> build(List<int>? values) => [1, ?values];
''');
      final fn = unit.declarations.whereType<FunctionDeclaration>().single;
      final list = fn.functionExpression.body as ExpressionFunctionBody;
      final literal = list.expression as ListLiteral;
      expect(literal.elements.last, isA<NullAwareElement>());
    });

    test('does not throw on syntactically invalid input', () {
      // throwIfDiagnostics: false keeps the partial unit available to callers.
      final unit = FileParser.parseString('class { broken');
      expect(unit, isA<CompilationUnit>());
    });
  });

  group('FileParser.parseStrict', () {
    test('returns the unit for valid source', () {
      final unit = FileParser.parseStrict('class User {}');
      expect(unit.declarations.single, isA<ClassDeclaration>());
    });

    test('throws instead of returning a recovery AST', () {
      expect(
        () => FileParser.parseStrict('class { broken'),
        throwsA(isA<FileParserException>()),
      );
    });

    test('the exception carries the parser diagnostics', () {
      try {
        FileParser.parseStrict('class { broken');
        fail('expected a FileParserException');
      } on FileParserException catch (error) {
        expect(error.errors, isNotEmpty);
        expect(error.message, contains('syntax error'));
      }
    });
  });
}
