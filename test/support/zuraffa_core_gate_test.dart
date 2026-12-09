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

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_core_gate_'),
  );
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
          {
            'name': 'zuraffa_core',
            'rootUri': rootUri,
            'packageUri': 'lib/',
          },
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
}
