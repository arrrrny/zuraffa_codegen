import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/skew/package_config_reader.dart';

/// `ZfaPackageConfig` — the clean-room `package_config.json` reader the skew
/// contract depends on (issue #157).
///
/// `ZfaPackageConfig` reads `<root>/.dart_tool/package_config.json`
/// (`configVersion: 2`, dart-lang/tools `package_config`) and resolves each
/// `packages[].rootUri` against the config file's own URI. These tests pin the
/// URI forms and the fail-closed behaviour.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_package_config_reader_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a `package_config.json` with [entries] under [root] and returns
  /// the config file.
  File writeConfig(List<Map<String, Object?>> entries, {int version = 2}) {
    final dir = Directory('${root.path}/.dart_tool')
      ..createSync(recursive: true);
    final file = File('${dir.path}/package_config.json');
    file.writeAsStringSync(
      jsonEncode({'configVersion': version, 'packages': entries}),
    );
    return file;
  }

  test('resolves an absolute file:// rootUri', () {
    final pkgDir = Directory('${root.path}/abs')..createSync(recursive: true);
    writeConfig([
      {'name': 'a', 'rootUri': 'file://${pkgDir.path}', 'packageUri': 'lib/'},
    ]);

    final config = ZfaPackageConfig.load(root.path);

    expect(config.rootOf('a'), pkgDir.path);
  });

  test('resolves a ../ relative rootUri against the config file URI', () {
    // config lives at <root>/.dart_tool/package_config.json; ../rel points
    // at <root>/rel.
    final relDir = Directory('${root.path}/rel')..createSync(recursive: true);
    writeConfig([
      {'name': 'b', 'rootUri': '../rel', 'packageUri': 'lib/'},
    ]);

    final config = ZfaPackageConfig.load(root.path);

    expect(config.rootOf('b'), relDir.path);
  });

  test('resolves a percent-encoded (%20) path', () {
    final spaceDir = Directory('${root.path}/with space')
      ..createSync(recursive: true);
    writeConfig([
      {
        'name': 'c',
        'rootUri': 'file://${Uri.encodeComponent(spaceDir.path)}',
        'packageUri': 'lib/',
      },
    ]);

    final config = ZfaPackageConfig.load(root.path);

    expect(config.rootOf('c'), spaceDir.path);
  });

  test('preserves file order in the resolved map', () {
    final first = Directory('${root.path}/first')..createSync(recursive: true);
    final second = Directory('${root.path}/second')
      ..createSync(recursive: true);
    writeConfig([
      {
        'name': 'first',
        'rootUri': 'file://${first.path}',
        'packageUri': 'lib/',
      },
      {
        'name': 'second',
        'rootUri': 'file://${second.path}',
        'packageUri': 'lib/',
      },
    ]);

    final config = ZfaPackageConfig.load(root.path);

    expect(config.packages.map((e) => e.name), ['first', 'second']);
  });

  test('a configVersion 3 config fails closed with a fix hint', () {
    writeConfig(const [], version: 3);

    expect(
      () => ZfaPackageConfig.load(root.path),
      throwsA(
        isA<ZfaMisuseError>().having(
          (e) => e.fixHint,
          'fixHint',
          contains('configVersion'),
        ),
      ),
    );
  });

  test('a missing package_config.json yields an empty reader', () {
    final config = ZfaPackageConfig.load(root.path);

    expect(config.packages, isEmpty);
    expect(config.rootOf('missing'), isNull);
  });
}
