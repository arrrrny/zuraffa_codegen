import 'package:dart_style/dart_style.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';

void main() {
  group('emittedSdkConstraint', () {
    test('tracks the formatter language version', () {
      expect(emittedSdkConstraint, '^${DartFormatter.latestLanguageVersion}');
    });

    test('is a caret lower bound', () {
      expect(emittedSdkConstraint, startsWith('^'));
    });
  });

  group('DartFormatterSeam', () {
    test('formats valid Dart', () {
      const formatter = DartFormatterSeam();
      expect(
        formatter.formatDart('void  main(){print(1);}'),
        'void main() {\n  print(1);\n}\n',
      );
    });

    test('leaves already-formatted source untouched', () {
      const formatter = DartFormatterSeam();
      const source = 'void main() {\n  print(1);\n}\n';
      expect(formatter.formatDart(source), source);
    });

    test('throws on unparsable source', () {
      const formatter = DartFormatterSeam();
      expect(
        () => formatter.formatDart('class ??? {', path: 'bad.dart'),
        throwsA(anything),
      );
    });

    test('accepts a path for diagnostics', () {
      const formatter = DartFormatterSeam();
      expect(
        () => formatter.formatDart('class ??? {', path: 'bad.dart'),
        throwsA(anything),
      );
    });
  });
}
