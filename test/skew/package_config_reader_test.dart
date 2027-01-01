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

  // issue #2040: a pub workspace member has no local package_config.json; its
  // entries live at the workspace root. The reader must walk up to it.
  test(
    'a workspace member resolves packages from the ancestor workspace root',
    () {
      final ws = Directory('${root.path}/ws')..createSync(recursive: true);
      File('${ws.path}/pubspec.yaml').writeAsStringSync(
        'name: ws\nworkspace:\n  - members/a\n  - members/b\n',
      );
      for (final m in ['a', 'b']) {
        final member = Directory('${ws.path}/members/$m')
          ..createSync(recursive: true);
        File('${member.path}/pubspec.yaml')
            .writeAsStringSync('name: $m\nresolution: workspace\n');
      }
      Directory('${ws.path}/.dart_tool').createSync(recursive: true);
      File('${ws.path}/.dart_tool/package_config.json').writeAsStringSync(
        jsonEncode({
          'configVersion': 2,
          'packages': [
            {
              'name': 'a',
              'rootUri': 'file://${ws.path}/members/a',
              'packageUri': 'lib/',
            },
            {
              'name': 'b',
              'rootUri': 'file://${ws.path}/members/b',
              'packageUri': 'lib/',
            },
            {
              'name': 'zorphy',
              'rootUri': 'file://${ws.path}/zorphy',
              'packageUri': 'lib/',
            },
          ],
        }),
      );
      // The member deliberately has NO local .dart_tool/package_config.json.

      final config = ZfaPackageConfig.load('${ws.path}/members/a');

      expect(config.rootOf('a'), '${ws.path}/members/a');
      expect(config.rootOf('b'), '${ws.path}/members/b');
      expect(config.rootOf('zorphy'), '${ws.path}/zorphy');
    },
  );

  test('a relative percent-encoded rootUri decodes', () {
    final spaceDir = Directory('${root.path}/my pkg')
      ..createSync(recursive: true);
    writeConfig([
      {'name': 'c', 'rootUri': '../my%20pkg', 'packageUri': 'lib/'},
    ]);

    final config = ZfaPackageConfig.load(root.path);

    expect(config.rootOf('c'), spaceDir.path);
  });

  test(
    'a corrupt package_config.json throws ZfaMisuseError, not FormatException',
    () {
      final dir = Directory('${root.path}/.dart_tool')
        ..createSync(recursive: true);
      File('${dir.path}/package_config.json').writeAsStringSync('{ not json');

      expect(
        () => ZfaPackageConfig.load(root.path),
        throwsA(isA<ZfaMisuseError>()),
      );
    },
  );

  test('an entry with an empty rootUri fails closed with ZfaMisuseError', () {
    writeConfig([
      {'name': 'e', 'rootUri': '', 'packageUri': 'lib/'},
    ]);

    expect(
      () => ZfaPackageConfig.load(root.path),
      throwsA(isA<ZfaMisuseError>()),
    );
  });

  // PR #2238 review (🔒): a malformed percent-escape in a relative rootUri
  // must fail closed with ZfaMisuseError, not leak the raw ArgumentError that
  // Uri.decodeComponent throws (fix: guarded decode).
  test('a malformed percent-escape in a relative rootUri fails closed with ZfaMisuseError', () {
    writeConfig([
      {'name': 'm', 'rootUri': '../a%zzb', 'packageUri': 'lib/'},
    ]);

    expect(
      () => ZfaPackageConfig.load(root.path),
      throwsA(isA<ZfaMisuseError>()),
    );
  });

  // PR #2238 review (🔒): the same exposure on the file:// branch (:213) —
  // decode after the scheme is guarded too.
  test('a malformed percent-escape in a file:// rootUri fails closed with ZfaMisuseError', () {
    writeConfig([
      {'name': 'm', 'rootUri': 'file://../a%zzb', 'packageUri': 'lib/'},
    ]);

    expect(
      () => ZfaPackageConfig.load(root.path),
      throwsA(isA<ZfaMisuseError>()),
    );
  });
}
