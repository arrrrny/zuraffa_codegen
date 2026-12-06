import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/skew/package_config_reader.dart';
import 'package:zuraffa_codegen/src/skew/pubspec_reader.dart';

/// `ZfaPackageConfig` and `ZfaPubspec` — the clean-room readers the skew
/// contract depends on (issue #157).
///
/// `ZfaPackageConfig` reads `<root>/.dart_tool/package_config.json`
/// (`configVersion: 2`, dart-lang/tools `package_config`) and resolves each
/// `packages[].rootUri` against the config file's own URI. `ZfaPubspec` reads
/// a package's `version` through `loadYaml` + `Version.parse` — never a line
/// scan. These tests pin the URI forms and the version forms the old readers
/// got wrong.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_reader_test_');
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

  group('ZfaPackageConfig', () {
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
      final first = Directory('${root.path}/first')
        ..createSync(recursive: true);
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
  });

  group('ZfaPubspec', () {
    /// Writes a pubspec at [dir] with the exact [contents] and reads it back.
    String? readVersionFrom(String contents) {
      final dir = Directory('${root.path}/pkg')..createSync(recursive: true);
      File('${dir.path}/pubspec.yaml').writeAsStringSync(contents);
      return ZfaPubspec.load(dir.path).version?.toString();
    }

    test('reads a plain version', () {
      expect(readVersionFrom('name: p\nversion: 8.0.0-dev.7\n'), '8.0.0-dev.7');
    });

    test('reads a quoted version', () {
      expect(
        readVersionFrom('name: p\nversion: "8.0.0-dev.7"\n'),
        '8.0.0-dev.7',
      );
    });

    test('reads a version with a trailing comment', () {
      expect(
        readVersionFrom('name: p\nversion: 8.0.0-dev.7 # a comment\n'),
        '8.0.0-dev.7',
      );
    });

    test('reads a version from a CRLF pubspec', () {
      expect(
        readVersionFrom('name: p\r\nversion: 8.0.0-dev.7\r\n'),
        '8.0.0-dev.7',
      );
    });

    test('reads a space-before-colon version', () {
      expect(
        readVersionFrom('name: p\nversion : 8.0.0-dev.7\n'),
        '8.0.0-dev.7',
      );
    });

    test('a nested version key does not shadow the top-level one', () {
      // A nested `version:` (e.g. a dependency override) appears before the
      // top-level one; the reader must return the top-level 8.0.0-dev.7.
      const pubspec = '''
name: p
dependency_overrides:
  some_dep:
    version: 1.2.3
version: 8.0.0-dev.7
''';
      expect(readVersionFrom(pubspec), '8.0.0-dev.7');
    });

    test('a pubspec with no version yields null', () {
      expect(readVersionFrom('name: p\n'), isNull);
    });
  });
}
