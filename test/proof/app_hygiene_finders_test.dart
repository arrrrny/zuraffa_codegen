// zci-manifest-check: ignore-file — proof-auditor test — names the banned symbols it asserts are detected
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/app_hygiene_finders.dart';

/// The AST finders behind the app-hygiene proof (`ZFA017` / `ZFA018`): each
/// visitor collects exactly what its rule reports, so the tests assert the
/// collected set directly instead of re-deriving it through the auditor.
void main() {
  CompilationUnit unitOf(String source) =>
      parseString(content: source, throwIfDiagnostics: false).unit;

  group('CancelTokenFinder', () {
    test('collects a type annotation and a bare constructor call', () {
      const source = '''
class A {
  CancelToken token;
  void f() { token = CancelToken(); }
}
''';
      final finder = CancelTokenFinder()..collect(unitOf(source));
      expect(finder.offsets, hasLength(2));
      expect(
        source.substring(finder.offsets[0], finder.offsets[0] + 11),
        'CancelToken',
      );
      expect(
        source.substring(finder.offsets[1], finder.offsets[1] + 11),
        'CancelToken',
      );
    });

    test('ignores an unrelated member named CancelToken on a target', () {
      final finder = CancelTokenFinder()
        ..collect(unitOf('void f(t) { t.CancelToken(); }'));
      expect(finder.offsets, isEmpty);
    });
  });

  group('PhaseBodyFinder', () {
    test('collects only the phase-body closures', () {
      final bodies = PhaseBodyFinder()
        ..collect(
          unitOf('''
class T {
  void f() {
    ZfaTask(
      execute: () { a(); },
      compensate: () async { b(); },
      compensatePending: () { c(); },
      other: () { d(); },
    );
  }
}
''').declarations.whereType<ClassDeclaration>().single,
        );
      expect(bodies.bodies, hasLength(3));
    });

    test('names exactly the durable phase-body arguments', () {
      expect(phaseBodyArguments, <String>{
        'execute',
        'compensate',
        'compensatePending',
      });
    });
  });

  group('PhaseClockFinder', () {
    List<String> tokensOf(String source) {
      final finder = PhaseClockFinder()..collect(unitOf(source));
      return [for (final finding in finder.tokens) finding.token];
    }

    test('collects bare and prefixed generators and clock reads', () {
      expect(
        tokensOf('''
void f() {
  DateTime.now();
  Random();
  math.Random();
  Uuid();
  uuid.Uuid();
  DateTime.timestamp();
}
'''),
        [
          'DateTime.now()',
          'Random()',
          'math.Random()',
          'Uuid()',
          'uuid.Uuid()',
          'DateTime.timestamp()',
        ],
      );
    });

    test('collects a DateTime tear-off but not a benign static', () {
      expect(tokensOf('void f() { DateTime.now; DateTime.parse("x"); }'), [
        'DateTime.now',
      ]);
    });
  });
}
