import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/ast_helper.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/ast/node_finder.dart';

void main() {
  const source = '''
/// Header.
class Alpha {
  int count = 1;

  void run() {}
}

class Beta {}
''';

  group('AstHelper.sourceOf', () {
    test('recovers the exact source slice, comments included', () {
      final unit = FileParser.parseString(source);
      final alpha = NodeFinder.findClass(unit, 'Alpha')!;
      final text = AstHelper.sourceOf(alpha, source);
      // The class node carries its doc comment, so the slice is exact.
      expect(text, startsWith('/// Header.\nclass Alpha {'));
      expect(text, endsWith('}'));
      expect(source.substring(alpha.offset, alpha.end), text);
      expect(
        text,
        isNot(contains('class Beta')),
        reason: 'the slice stops at the class end',
      );
    });

    test('returns empty for a zero-length node', () {
      final unit = FileParser.parseString('');
      expect(AstHelper.sourceOf(unit, ''), '');
    });

    test('clamps an out-of-range slice instead of throwing', () {
      final unit = FileParser.parseString(source);
      final alpha = NodeFinder.findClass(unit, 'Alpha')!;
      final short = source.substring(0, 5);
      expect(AstHelper.sourceOf(alpha, short), short);
    });
  });

  group('AstHelper.endOffset', () {
    test('is the offset just past the node', () {
      final unit = FileParser.parseString(source);
      final beta = NodeFinder.findClass(unit, 'Beta')!;
      expect(AstHelper.endOffset(beta), beta.offset + beta.length);
      expect(
        source.substring(beta.offset, AstHelper.endOffset(beta)),
        'class Beta {}',
      );
    });
  });

  group('AstHelper.classes / classNamed', () {
    test('lists top-level classes in source order', () {
      final unit = FileParser.parseString(source);
      expect(AstHelper.classes(unit).map((c) => c.namePart.typeName.lexeme), [
        'Alpha',
        'Beta',
      ]);
    });

    test('finds a class by name, or null', () {
      final unit = FileParser.parseString(source);
      expect(AstHelper.classNamed(unit, 'Beta'), isNotNull);
      expect(AstHelper.classNamed(unit, 'Missing'), isNull);
    });
  });
}
