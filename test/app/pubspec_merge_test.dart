import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/app/pubspec_merge.dart';

const _composed = '''
name: demo_app
description: A Zuraffa v8 application composed by `zfa app`.
publish_to: none
version: 0.1.0
environment:
  sdk: ^3.11.0
dependencies:
  zuraffa: ^8.0.0-dev.31
  zuraffa_core: ^8.0.0-dev.31
  sqlite3: ^3.0.0
  zorphy_annotation: ^3.9.1
dev_dependencies:
  zorphy: ^3.9.1
  build_runner: ^2.17.1
  lints: ^6.1.0
  test: ^1.32.0
''';

/// A composition whose entries span more than one line: an SDK dependency, a
/// path, a git block and a hosted pin.
const _composedMultiLine = '''
name: demo_app
dependencies:
  flutter:
    sdk: flutter
  local_pkg:
    path: ../local_pkg
  git_pkg:
    git:
      url: https://github.com/example/git_pkg.git
      ref: main
  hosted_pkg:
    hosted: https://pub.example
    version: ^1.2.3
dev_dependencies:
  flutter_test:
    sdk: flutter
  dev_pkg:
    path: ../dev_pkg
''';

YamlMap _doc(String text) => loadYaml(text) as YamlMap;

void main() {
  group('mergeAppPubspec', () {
    test('a Flutter pubspec keeps its SDK, plugins and widget libraries', () {
      const existing = '''
name: phorklift
environment:
  sdk: ^3.13.0
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.13.0
  zuraffa: 8.0.0-dev.31
  zorphy_annotation: ^3.6.0
  http: ^1.5.0
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  test: ^1.32.0
flutter:
  uses-material-design: true
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);
      final dependencies = doc['dependencies'] as YamlMap;

      expect(dependencies['flutter'], containsPair('sdk', 'flutter'));
      expect(dependencies['material_ui'], '^1.13.0');
      expect(dependencies['http'], '^1.5.0');
      // An existing constraint is the operator's pin: never replaced.
      expect(dependencies['zuraffa'], '8.0.0-dev.31');
      expect(dependencies['zorphy_annotation'], '^3.6.0');
      // What the composition needs and the tree lacks is added.
      expect(dependencies['sqlite3'], '^3.0.0');
      // The builder is dev-time only (issue #733): merging never adds it to
      // the runtime dependencies.
      expect(dependencies.containsKey('zorphy'), isFalse);

      final devDependencies = doc['dev_dependencies'] as YamlMap;
      expect(devDependencies['zorphy'], '^3.9.1');
      expect(devDependencies['flutter_test'], containsPair('sdk', 'flutter'));
      expect(devDependencies['build_runner'], '^2.17.1');
      expect(devDependencies['lints'], '^6.1.0');
      expect((doc['flutter'] as YamlMap)['uses-material-design'], isTrue);
      expect(doc['name'], 'demo_app');
    });

    test('an existing zorphy pin stays where the operator declared it', () {
      // A runtime `zorphy` an app already declares is the operator's pin:
      // merging adds the dev-time builder but never moves or replaces it.
      const existing = '''
name: legacy
dependencies:
  zorphy: ^3.3.3
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);

      expect((doc['dependencies'] as YamlMap)['zorphy'], '^3.3.3');
      expect((doc['dev_dependencies'] as YamlMap)['zorphy'], '^3.9.1');
    });

    test('a dependency block with nested keys is never split', () {
      const existing = '''
name: demo
dependencies:
  http:
    hosted: https://pub.example
    version: ^1.5.0
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final dependencies = _doc(merged)['dependencies'] as YamlMap;

      expect(
        dependencies['http'],
        containsPair('hosted', 'https://pub.example'),
      );
      expect(dependencies['http'], containsPair('version', '^1.5.0'));
      expect(dependencies['zuraffa'], '^8.0.0-dev.31');
    });

    test('missing sections are appended with the composed entries', () {
      final merged = mergeAppPubspec(
        existing: 'name: demo\n',
        composed: _composed,
      );
      final doc = _doc(merged);

      expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
      expect((doc['dev_dependencies'] as YamlMap)['test'], '^1.32.0');
      expect(doc['name'], 'demo_app');
    });

    test('an inline empty section is expanded to a block', () {
      const existing = 'name: demo\ndependencies: {}\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final dependencies = _doc(merged)['dependencies'] as YamlMap;

      expect(dependencies['zuraffa'], '^8.0.0-dev.31');
    });

    test('comments and unrelated top-level keys survive', () {
      const existing = '''
# the app manifest
name: demo
dependency_overrides:
  http: ^1.0.0
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);

      expect(merged, contains('# the app manifest'));
      expect(doc['dependency_overrides'], containsPair('http', '^1.0.0'));
    });

    test('merging is idempotent', () {
      final once = mergeAppPubspec(
        existing: 'name: demo\n',
        composed: _composed,
      );

      expect(mergeAppPubspec(existing: once, composed: _composed), once);
    });

    test('a blank pubspec becomes the composed one', () {
      expect(mergeAppPubspec(existing: '', composed: _composed), _composed);
    });

    test('an entry at four spaces is found and additions match its indent', () {
      const existing = '''
name: demo
dependencies:
    http: ^1.5.0
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final dependencies = _doc(merged)['dependencies'] as YamlMap;

      expect(dependencies['http'], '^1.5.0');
      expect(dependencies['zuraffa'], '^8.0.0-dev.31');
      expect(
        RegExp(r'^\s+http:', multiLine: true).allMatches(merged).length,
        1,
      );
    });

    test('a quoted entry key is recognized, not duplicated', () {
      const existing = '''
name: demo
dependencies:
  "zuraffa": 8.0.0-dev.31
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final dependencies = _doc(merged)['dependencies'] as YamlMap;

      expect(dependencies['zuraffa'], '8.0.0-dev.31');
      expect(
        RegExp(r'^\s+"?zuraffa"?:', multiLine: true).allMatches(merged).length,
        1,
      );
    });

    test('a CRLF manifest is normalized before merging', () {
      const existing = 'name: demo\r\ndependencies:\r\n  http: ^1.5.0\r\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);

      expect(doc['name'], 'demo_app');
      expect(RegExp(r'^name:', multiLine: true).allMatches(merged).length, 1);
      expect(
        RegExp(r'^dependencies:', multiLine: true).allMatches(merged).length,
        1,
      );
      expect((doc['dependencies'] as YamlMap)['http'], '^1.5.0');
    });

    test('a trailing comment on the name line survives', () {
      final merged = mergeAppPubspec(
        existing: 'name: mine # keep me\n',
        composed: _composed,
      );

      expect(merged, contains('name: demo_app # keep me'));
    });

    test('an inline flow map section is refused', () {
      expect(
        () => mergeAppPubspec(
          existing: 'name: demo\ndependencies: {http: ^1.0.0}\n',
          composed: _composed,
        ),
        throwsFormatException,
      );
    });

    for (final indent in [2, 4]) {
      test('multi-line entries merge into sections indented $indent', () {
        final pad = ' ' * indent;
        final existing =
            'name: demo\n'
            'dependencies:\n'
            '${pad}http: ^1.5.0\n'
            'dev_dependencies:\n'
            '${pad}test: ^1.32.0\n';

        final merged = mergeAppPubspec(
          existing: existing,
          composed: _composedMultiLine,
        );
        final doc = _doc(merged);
        final dependencies = doc['dependencies'] as YamlMap;
        final devDependencies = doc['dev_dependencies'] as YamlMap;

        expect(dependencies['http'], '^1.5.0');
        expect(dependencies['flutter'], containsPair('sdk', 'flutter'));
        expect(dependencies['local_pkg'], containsPair('path', '../local_pkg'));
        expect(
          (dependencies['git_pkg'] as YamlMap)['git'],
          containsPair('url', 'https://github.com/example/git_pkg.git'),
        );
        expect(
          (dependencies['git_pkg'] as YamlMap)['git'],
          containsPair('ref', 'main'),
        );
        expect(
          dependencies['hosted_pkg'],
          containsPair('hosted', 'https://pub.example'),
        );
        expect(dependencies['hosted_pkg'], containsPair('version', '^1.2.3'));

        expect(devDependencies['test'], '^1.32.0');
        expect(devDependencies['flutter_test'], containsPair('sdk', 'flutter'));
        expect(devDependencies['dev_pkg'], containsPair('path', '../dev_pkg'));
        // Every line of the entry shifts by the same delta, so the nested
        // lines stay two spaces deeper than their header.
        expect(merged, contains('${pad}flutter:\n$pad  sdk: flutter'));
        expect(
          merged,
          contains(
            '${pad}git_pkg:\n'
            '$pad  git:\n'
            '$pad    url: https://github.com/example/git_pkg.git\n'
            '$pad    ref: main',
          ),
        );
      });
    }

    test('multi-line entries fill missing sections whole', () {
      final merged = mergeAppPubspec(
        existing: 'name: demo\n',
        composed: _composedMultiLine,
      );
      final doc = _doc(merged);

      expect(
        (doc['dependencies'] as YamlMap)['flutter'],
        containsPair('sdk', 'flutter'),
      );
      expect(
        (doc['dependencies'] as YamlMap)['git_pkg'],
        containsPair('git', containsPair('ref', 'main')),
      );
      expect(
        (doc['dev_dependencies'] as YamlMap)['flutter_test'],
        containsPair('sdk', 'flutter'),
      );
      expect(
        (doc['dev_dependencies'] as YamlMap)['dev_pkg'],
        containsPair('path', '../dev_pkg'),
      );
    });

    test('an existing multi-line entry stays byte-for-byte untouched', () {
      const existing = '''
name: demo
dependencies:
  flutter:
      sdk: flutter
  http: ^1.5.0
''';

      final merged = mergeAppPubspec(
        existing: existing,
        composed: _composedMultiLine,
      );

      expect(merged, contains('  flutter:\n      sdk: flutter'));
      expect(
        RegExp(r'^\s+flutter:', multiLine: true).allMatches(merged).length,
        1,
      );
    });

    test('multi-line merging is idempotent', () {
      final once = mergeAppPubspec(
        existing: 'name: demo\n',
        composed: _composedMultiLine,
      );

      expect(
        mergeAppPubspec(existing: once, composed: _composedMultiLine),
        once,
      );
    });
  });

  group('declaredDependencies', () {
    test('reads production dependencies', () {
      expect(
        declaredDependencies('''
name: mine
dependencies:
  zuraffa_flutter: ^8.0.0-dev.51
'''),
        contains('zuraffa_flutter'),
      );
    });

    test('a dev-only entry is not a declared facade', () {
      // The Flutter facade under dev_dependencies exports nothing to the
      // generated lib/ code: selecting it there leaves every file with an
      // unresolvable import and drops the composed zuraffa line.
      expect(
        declaredDependencies('''
name: mine
dependencies:
  flutter:
    sdk: flutter
dev_dependencies:
  zuraffa_flutter: ^8.0.0-dev.51
'''),
        isNot(contains('zuraffa_flutter')),
      );
    });

    test('an unparsable document declares nothing', () {
      expect(declaredDependencies('{'), isEmpty);
    });
  });

  // #2175 — mergeAppPubspec: section-comment placement, empty/null inline
  // sections, a leading `---` document marker, and quoted/space-separated
  // top-level keys. Each test fails on the unfixed tree for its reported
  // reason and passes once the fix lands.
  group('mergeAppPubspec #2175 defects', () {
    test('an inline null section is expanded to a block', () {
      const existing = 'name: demo\ndependencies: null\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged); // must parse: no duplicate key

      expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
      expect(
        RegExp(r'^dependencies:\s*$', multiLine: true).hasMatch(merged),
        isTrue,
      );
    });

    test('an inline tilde section is expanded to a block', () {
      const existing = 'name: demo\ndependencies: ~\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);

      expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
      expect(
        RegExp(r'^dependencies:\s*$', multiLine: true).hasMatch(merged),
        isTrue,
      );
    });

    test('an inline empty section with a trailing comment is expanded', () {
      const existing = 'name: demo\ndependencies: {} # none yet\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged);

      expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
      expect(
        RegExp(r'^dependencies:\s*$', multiLine: true).hasMatch(merged),
        isTrue,
      );
    });

    test('a non-empty inline flow map is still refused', () {
      // The negative control for the inline-section fix: a real flow mapping
      // still cannot be edited into a block, so it still throws.
      expect(
        () => mergeAppPubspec(
          existing: 'name: demo\ndependencies: {http: ^1.0.0} # pinned\n',
          composed: _composed,
        ),
        throwsFormatException,
      );
    });

    test('a missing name is inserted after a leading document marker', () {
      const existing = '''
---
environment:
  sdk: ^3.0.0
dependencies:
  http: ^1.0.0
''';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);

      // The new name lands after the `---` marker, not before it.
      expect(merged, contains('---\nname: demo_app\n'));
      expect(merged, contains('  http: ^1.0.0'));
      final doc = _doc(merged);
      expect(doc['name'], 'demo_app');
      expect((doc['dependencies'] as YamlMap)['http'], '^1.0.0');
    });

    test('a top-level key with a space before its colon is recognized', () {
      const existing = 'name: demo\ndependencies :\n  http: ^1.0.0\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged); // must parse: no duplicate dependencies key

      final dependencies = doc['dependencies'] as YamlMap;
      expect(dependencies['http'], '^1.0.0');
      expect(dependencies['zuraffa'], '^8.0.0-dev.31');
    });

    test('a quoted top-level key is recognized, not duplicated', () {
      const existing = 'name: demo\n"dependencies":\n  http: ^1.0.0\n';

      final merged = mergeAppPubspec(existing: existing, composed: _composed);
      final doc = _doc(merged); // must parse: no duplicate dependencies key

      final dependencies = doc['dependencies'] as YamlMap;
      expect(dependencies['http'], '^1.0.0');
      expect(dependencies['zuraffa'], '^8.0.0-dev.31');
    });

    test(
      'a new dependencies entry lands above the dev_dependencies comment',
      () {
        const existing = '''
name: demo
dependencies:
  http: ^1.0.0
# Dev dependencies
dev_dependencies:
  test: ^1.0.0
''';

        final merged = mergeAppPubspec(existing: existing, composed: _composed);
        final doc = _doc(merged);

        expect((doc['dependencies'] as YamlMap)['http'], '^1.0.0');
        expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
        expect((doc['dev_dependencies'] as YamlMap)['test'], '^1.0.0');
        // The comment still introduces dev_dependencies, and the new production
        // dependency is not filed under it (it stays inside dependencies:).
        final comment = merged.indexOf('# Dev dependencies');
        final devHeader = merged.indexOf('dev_dependencies:');
        expect(devHeader, greaterThan(comment));
        expect(merged.indexOf('zuraffa:'), lessThan(comment));
      },
    );

    test(
      'a missing dependencies section is appended, not buried under a comment',
      () {
        const existing = '''
name: demo
# Dev dependencies
dev_dependencies:
  test: ^1.0.0
''';

        final merged = mergeAppPubspec(existing: existing, composed: _composed);
        final doc = _doc(merged);

        expect((doc['dependencies'] as YamlMap)['zuraffa'], '^8.0.0-dev.31');
        expect((doc['dev_dependencies'] as YamlMap)['test'], '^1.0.0');
        final comment = merged.indexOf('# Dev dependencies');
        expect(merged.indexOf('dev_dependencies:'), greaterThan(comment));
      },
    );
  });
}
