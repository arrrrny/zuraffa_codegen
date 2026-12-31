import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/ci/ci_scaffold.dart';
import 'package:zuraffa_codegen/src/cli/scaffold.dart';
import 'package:zuraffa_codegen/src/version.dart'
    show
        layerLine,
        packageZuraffaCoreConstraint,
        packageZorphyAnnotationConstraint;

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
    test(
      'a pure-Dart app writes a lib entrypoint and the full project set',
      () {
        final files = scaffoldFiles('demo_app');
        final paths = files.map((f) => f.path).toList();

        expect(paths, contains('pubspec.yaml'));
        expect(paths, contains('analysis_options.yaml'));
        expect(paths, contains('build.yaml'));
        expect(paths, contains('chain.yaml'));
        expect(paths, contains('.gitignore'));
        expect(paths, contains('README.md'));
        expect(paths, contains('lib/main.dart'));
        expect(paths, contains('lib/app.dart'));
        expect(paths, contains('test/seed_test.dart'));
        expect(paths, isNot(contains('test/proof_harness_test.dart')));

        final pubspec = files.firstWhere((f) => f.path == 'pubspec.yaml');
        expect(pubspec.content, contains('name: demo_app'));
        expect(pubspec.content, contains('zuraffa:'));
        expect(pubspec.content, contains('zuraffa_core:'));
        expect(pubspec.content, contains('zorphy:'));
        expect(pubspec.content, contains('build_runner:'));
        expect(pubspec.content, isNot(contains('sdk: flutter')));
        expect(pubspec.content, isNot(contains('get_it')));

        final app = files.firstWhere((f) => f.path == 'lib/app.dart');
        expect(app.content, contains('ZuraffaBootstrap.run('));
        expect(app.content, contains('ZfaContainer'));
        expect(app.content, isNot(contains('get_it')));
        expect(app.content, isNot(contains('GetIt')));

        final build = files.firstWhere((f) => f.path == 'build.yaml');
        expect(build.content, contains('zorphy:zorphy'));

        final chain = files.firstWhere((f) => f.path == 'chain.yaml');
        expect(chain.content, contains('entity:$seedEntity'));
        expect(chain.content, contains('repository:$seedEntity'));

        final readme = files.firstWhere((f) => f.path == 'README.md');
        expect(readme.content, contains('zfa make --all --from chain.yaml'));
      },
    );

    test('a Flutter app writes the flutter SDK and a widget test', () {
      final files = scaffoldFiles('demo_app', withFlutter: true);
      final paths = files.map((f) => f.path).toList();

      expect(paths, contains('lib/main.dart'));
      expect(paths, contains('lib/app.dart'));
      expect(paths, contains('test/widget_test.dart'));

      final pubspec = files.firstWhere((f) => f.path == 'pubspec.yaml');
      expect(pubspec.content, contains('sdk: flutter'));
      expect(pubspec.content, contains('zuraffa_flutter:'));
      // The emitted widget test imports `package:flutter_test`, so the scaffold
      // must declare it or the first `zfa verify` of a fresh app cannot run.
      expect(pubspec.content, contains('flutter_test:\n    sdk: flutter'));
      expect(pubspec.content, isNot(contains('get_it')));

      final main = files.firstWhere((f) => f.path == 'lib/main.dart');
      expect(main.content, contains('DemoAppApp'));
      expect(main.content, contains('runApp'));
      expect(main.content, contains("import 'app.dart';"));

      // The Flutter composition root is the runner, not a bare MaterialApp:
      // the runner owns the bootstrap lifecycle and scopes the container.
      final app = files.firstWhere((f) => f.path == 'lib/app.dart');
      expect(app.content, contains('ZuraffaAppRunner('));
      expect(app.content, contains('ZuraffaBootstrap.run('));
      expect(
        app.content,
        contains('package:zuraffa_flutter/zuraffa_flutter.dart'),
      );

      final widgetTest = files.firstWhere(
        (f) => f.path == 'test/widget_test.dart',
      );
      expect(widgetTest.content, contains('testWidgets'));
      expect(
        widgetTest.content,
        contains("import 'package:demo_app/app.dart';"),
      );
      expect(widgetTest.content, contains('pumpAndSettle'));
    });

    test('the pubspec keeps zorphy out of the runtime dependencies', () {
      final pubspec = scaffoldFiles('demo_app')
          .firstWhere((file) => file.path == 'pubspec.yaml')
          .content;
      final doc = loadYaml(pubspec) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;
      final devDependencies = doc['dev_dependencies'] as YamlMap;

      expect(
        dependencies.containsKey('zorphy'),
        isFalse,
        reason:
            'zorphy is the dev-time builder; an app that ships it pulls the '
            'compiler graph into its runtime dependencies (issue #733)',
      );
      expect(
        dependencies['zorphy_annotation'],
        packageZorphyAnnotationConstraint,
      );
      expect(devDependencies['zorphy'], scaffoldZorphyConstraint);
    });

    test('the scaffolded pubspec pins zuraffa_core to the kernel floor', () {
      for (final withFlutter in [false, true]) {
        final pubspec = scaffoldFiles(
          'demo_app',
          withFlutter: withFlutter,
        ).firstWhere((file) => file.path == 'pubspec.yaml').content;
        final dependencies =
            (loadYaml(pubspec) as YamlMap)['dependencies'] as YamlMap;

        expect(
          dependencies['zuraffa_core'],
          packageZuraffaCoreConstraint,
          reason:
              'the scaffolded zuraffa_core floor is the '
              'pubspec-mirrored kernel floor (issue #2216)',
        );
        // Negative control: the facade line is untouched by the core-floor pin.
        expect(dependencies['zuraffa'], '^$layerLine');
      }
    });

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

  group('Day-1 CI wiring (issue #760)', () {
    test('a pure-Dart scaffold writes the zci caller set', () {
      final byPath = {
        for (final file in scaffoldFiles('demo_app')) file.path: file.content,
      };

      for (final path in [
        '.github/workflows/ci.yml',
        '.github/workflows/mutation.yml',
        'scripts/local_ci.sh',
        'scripts/install_hooks.sh',
        'hooks/pre_commit.sh',
        'hooks/pre_push.sh',
      ]) {
        expect(byPath, contains(path), reason: path);
      }

      final ci = byPath['.github/workflows/ci.yml']!;
      expect(
        ci,
        contains('arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml@'),
      );
      expect(ci, contains('manifest-profile: ecosystem-dart'));
      expect(ci, contains('permissions:'));
      expect(ci, isNot(contains('@master')));

      final flutterCi = scaffoldFiles(
        'demo_app',
        withFlutter: true,
      ).firstWhere((file) => file.path == '.github/workflows/ci.yml').content;
      expect(
        flutterCi,
        contains('arrrrny/zuraffa_ci/.github/workflows/reusable-flutter.yml@'),
      );
      expect(flutterCi, contains('manifest-profile: ecosystem-flutter'));

      final mutation = byPath['.github/workflows/mutation.yml']!;
      expect(
        mutation,
        contains(
          'arrrrny/zuraffa_mutation_gate/.github/workflows/'
          'reusable-mutation.yml@',
        ),
      );
      expect(mutation, contains('mode: diff'));
      expect(mutation, contains('auto-scope: true'));
      expect(mutation, contains('auto-workspace: true'));

      final hook = byPath['hooks/pre_commit.sh']!;
      expect(hook, contains('manifest-check --profile ecosystem-dart'));
    });

    test('the pubspec declares the CI and mutation packages', () {
      final pubspec = scaffoldFiles('demo_app')
          .firstWhere((file) => file.path == 'pubspec.yaml')
          .content;
      final doc = loadYaml(pubspec) as YamlMap;
      final devDependencies = doc['dev_dependencies'] as YamlMap;

      expect(devDependencies['zuraffa_ci'], zuraffaCiConstraint);
      expect(
        devDependencies['zuraffa_mutation_gate'],
        zuraffaMutationGateConstraint,
      );
      expect(devDependencies['zuraffa_mutation_test'], mutationTestConstraint);
      expect(devDependencies, isNot(contains('mutation_test')));
    });
  });
}
