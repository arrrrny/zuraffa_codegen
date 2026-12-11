import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'zuraffa_core_gate.dart';

/// `zuraffaCorePackageRoot` must resolve `rootUri` the way
/// `package_config.json` defines it: relative to the directory that holds the
/// config file (`.dart_tool/`), not the package root.
///
/// A path-dependency layout (`"../../zuraffa_core"`) is the case that exposes
/// the off-by-one: resolved from the package root it lands outside the
/// workspace and returns `null`, silently skipping the positive control of
/// every compiles-clean gate.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_core_gate_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  File writeConfig(String rootUri) {
    final packageRoot = Directory('${temp.path}/workspace')..createSync();
    final config = File('${packageRoot.path}/.dart_tool/package_config.json');
    config.parent.createSync(recursive: true);
    config.writeAsStringSync(
      jsonEncode({
        'configVersion': 2,
        'packages': [
          {'name': 'zuraffa_core', 'rootUri': rootUri, 'packageUri': 'lib/'},
        ],
      }),
    );
    return config;
  }

  test('resolves a path-dependency rootUri relative to .dart_tool', () {
    final coreRoot = Directory('${temp.path}/zuraffa_core')..createSync();
    final config = writeConfig('../../zuraffa_core');

    final resolved = zuraffaCorePackageRoot(configFile: config);

    expect(resolved, isNotNull);
    expect(p.normalize(resolved!.path), p.normalize(coreRoot.path));
  });

  test('resolves an absolute file rootUri unchanged', () {
    final coreRoot = Directory('${temp.path}/hosted/zuraffa_core')
      ..createSync(recursive: true);
    final config = writeConfig(coreRoot.uri.toString());

    final resolved = zuraffaCorePackageRoot(configFile: config);

    expect(resolved, isNotNull);
    expect(p.normalize(resolved!.path), p.normalize(coreRoot.path));
  });

  test('returns null when the resolved directory does not exist', () {
    final config = writeConfig('../../missing_zuraffa_core');

    expect(zuraffaCorePackageRoot(configFile: config), isNull);
  });

  group('overrideLayerLine', () {
    late Directory project;
    late Directory zuraffaRoot;
    late Directory zuraffaCoreRoot;

    setUp(() {
      project = Directory('${temp.path}/project')..createSync();
      zuraffaRoot = Directory('${temp.path}/zuraffa')..createSync();
      zuraffaCoreRoot = Directory('${temp.path}/zuraffa_core')..createSync();
    });

    File pubspec(String content) =>
        File('${project.path}/pubspec.yaml')..writeAsStringSync(content);

    void override() => overrideLayerLine(
      project,
      zuraffaRoot: zuraffaRoot,
      zuraffaCoreRoot: zuraffaCoreRoot,
    );

    test('appends the block when the pubspec has none', () {
      final file = pubspec('name: demo_app\n');

      override();

      final source = file.readAsStringSync();
      expect(source, contains('\ndependency_overrides:\n'));
      expect(source, contains('  zuraffa:\n    path: ${zuraffaRoot.path}\n'));
      expect(
        source,
        contains('  zuraffa_core:\n    path: ${zuraffaCoreRoot.path}\n'),
      );
    });

    test('separates the block when the pubspec has no trailing newline', () {
      final file = pubspec('name: demo_app');

      override();

      expect(
        file.readAsStringSync(),
        startsWith('name: demo_app\ndependency_overrides:\n'),
      );
    });

    test('merges into an unrelated overrides block instead of skipping', () {
      final file = pubspec(
        'name: demo_app\n'
        'dependency_overrides:\n'
        '  some_package:\n'
        '    path: /workspace/some_package\n',
      );

      override();

      final source = file.readAsStringSync();
      expect(
        source,
        contains('  some_package:\n    path: /workspace/some_package\n'),
      );
      expect(source, contains('  zuraffa:\n    path: ${zuraffaRoot.path}\n'));
      expect(
        RegExp(r'^dependency_overrides:', multiLine: true).allMatches(source),
        hasLength(1),
      );
    });

    test('is idempotent', () {
      final file = pubspec('name: demo_app\n');

      override();
      override();

      final source = file.readAsStringSync();
      expect(
        RegExp(r'^dependency_overrides:', multiLine: true).allMatches(source),
        hasLength(1),
      );
      expect(
        RegExp(r'^  zuraffa:', multiLine: true).allMatches(source),
        hasLength(1),
      );
    });
  });
}
