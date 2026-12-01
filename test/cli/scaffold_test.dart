import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/scaffold.dart';

/// Unit tests for the greenfield scaffold templates (issue #62).
///
/// [scaffoldFiles] is a pure function of its inputs: same inputs produce
/// byte-identical output (AGENTS.md rule 3). These tests pin the file layout,
/// the pure-Dart vs Flutter split and the package-name validation; the
/// end-to-end compiles-clean gate lives in `scaffold_verify_test.dart`.
void main() {
  group('isValidAppName', () {
    test('accepts a lowercase name with digits and underscores', () {
      expect(isValidAppName('demo_app'), isTrue);
      expect(isValidAppName('app2'), isTrue);
      expect(isValidAppName('_private'), isTrue);
    });

    test('rejects empty, uppercase, leading-digit and spaced names', () {
      expect(isValidAppName(''), isFalse);
      expect(isValidAppName('Demo'), isFalse);
      expect(isValidAppName('2app'), isFalse);
      expect(isValidAppName('my app'), isFalse);
      expect(isValidAppName('my-app'), isFalse);
    });

    test('rejects Dart reserved words', () {
      expect(isValidAppName('class'), isFalse);
      expect(isValidAppName('import'), isFalse);
      expect(isValidAppName('final'), isFalse);
    });
  });

  group('scaffoldFiles', () {
    test('a pure-Dart app writes a bin entrypoint and no Flutter widget', () {
      final files = scaffoldFiles('demo_app');
      final paths = files.map((f) => f.path).toList();

      expect(paths, contains('pubspec.yaml'));
      expect(paths, contains('analysis_options.yaml'));
      expect(paths, contains('.gitignore'));
      expect(paths, contains('bin/main.dart'));
      expect(paths, contains('test/proof_harness_test.dart'));
      expect(paths, isNot(contains('lib/main.dart')));

      final pubspec = files.firstWhere((f) => f.path == 'pubspec.yaml');
      expect(pubspec.content, contains('name: demo_app'));
      expect(pubspec.content, isNot(contains('sdk: flutter')));
    });

    test(
      'a Flutter app writes a lib widget entrypoint and the flutter SDK',
      () {
        final files = scaffoldFiles('demo_app', withFlutter: true);
        final paths = files.map((f) => f.path).toList();

        expect(paths, contains('lib/main.dart'));
        expect(paths, isNot(contains('bin/main.dart')));

        final pubspec = files.firstWhere((f) => f.path == 'pubspec.yaml');
        expect(pubspec.content, contains('sdk: flutter'));

        final main = files.firstWhere((f) => f.path == 'lib/main.dart');
        expect(main.content, contains('DemoAppApp'));
        expect(main.content, contains('runApp'));
      },
    );

    test('every file carries non-empty content', () {
      for (final file in scaffoldFiles('demo_app')) {
        expect(file.content, isNotEmpty, reason: '${file.path} is empty');
      }
    });

    test('output is deterministic — same inputs give byte-identical files', () {
      final first = scaffoldFiles('demo_app', withFlutter: true);
      final second = scaffoldFiles('demo_app', withFlutter: true);

      expect(first.length, second.length);
      for (var i = 0; i < first.length; i++) {
        expect(first[i].path, second[i].path);
        expect(first[i].content, second[i].content);
      }
    });
  });
}
