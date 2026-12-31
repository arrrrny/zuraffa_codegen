import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/plugins/skin/pubspec_asset_scanner.dart';

/// `PubspecAssetScanner` — the pubspec -> [SkinSpec] asset scanner (ZCG-010 /
/// issue #69).
///
/// The contract under test:
///
///  * the `flutter: assets:` entries are read in declaration order and become
///    one typed constant each, with the constant name derived from the path;
///  * a declared DIRECTORY entry expands into one constant per file under it,
///    sorted, so the emitted constant set is deterministic;
///  * the `flutter: fonts:` families are read with their font files, so a font
///    declared against an absent file is a scannable missing asset too;
///  * a pubspec with no `flutter:` section is an empty skin, and a missing
///    pubspec is a [SkinScanException] rather than a silent empty surface.
const _pubspec = '''
name: sample_app
description: a fixture app
flutter:
  uses-material-design: true
  assets:
    - assets/images/logo.png
    - assets/icons/
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Bold.ttf
''';

void main() {
  group('PubspecAssetScanner — assets', () {
    test('reads declared asset entries in pubspec order', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', _pubspec)
        ..seed('assets/images/logo.png', 'png')
        ..seed('assets/icons/arrow_left.svg', 'svg');

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.assets.map((asset) => asset.path), [
        'assets/images/logo.png',
        'assets/icons/arrow_left.svg',
      ]);
      expect(spec.assets.map((asset) => asset.name), [
        'imagesLogo',
        'iconsArrowLeft',
      ]);
    });

    test('a directory entry expands to one sorted constant per file', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - assets/icons/\n',
        )
        // Seeded out of order on purpose: the scan sorts the expansion.
        ..seed('assets/icons/star.svg', 'svg')
        ..seed('assets/icons/arrow_left.svg', 'svg')
        ..seed('assets/icons/arrow_right.svg', 'svg');

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.assets.map((asset) => asset.path), [
        'assets/icons/arrow_left.svg',
        'assets/icons/arrow_right.svg',
        'assets/icons/star.svg',
      ]);
      expect(spec.declared.single.path, 'assets/icons');
      expect(spec.declared.single.isDirectory, isTrue);
    });

    test(
      'expands a declared directory recursively on a real filesystem',
      () async {
        final temp = Directory.systemTemp.createTempSync('zcg_skin_scan_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });
        final root = p.join(temp.path, 'assets', 'icons');
        Directory(p.join(root, 'nested')).createSync(recursive: true);
        File(p.join(root, 'star.svg')).writeAsStringSync('svg');
        File(p.join(root, 'nested', 'chevron.svg')).writeAsStringSync('svg');
        File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
          'name: sample_app\n'
          'flutter:\n'
          '  assets:\n'
          '    - assets/icons/\n',
        );
        final fileSystem = DefaultFileSystem(root: temp.path);

        final spec = await const PubspecAssetScanner().scan(fileSystem);

        // The nested file proves the listing is recursive; the relative paths
        // prove no absolute claim-stamp path leaked into the constants.
        expect(spec.assets.map((asset) => asset.path), [
          'assets/icons/nested/chevron.svg',
          'assets/icons/star.svg',
        ]);
      },
    );

    test(
      'reroots a directory expansion when an ancestor path contains the '
      'directory name (issue #2208: my_assets_app/assets/logo.png)',
      () async {
        final temp = Directory.systemTemp.createTempSync('zcg_my_assets_app_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });
        Directory(p.join(temp.path, 'assets')).createSync(recursive: true);
        File(p.join(temp.path, 'assets', 'logo.png')).writeAsStringSync('png');
        File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
          'name: sample_app\n'
          'flutter:\n'
          '  assets:\n'
          '    - assets/\n',
        );
        final fileSystem = DefaultFileSystem(root: temp.path);

        final spec = await const PubspecAssetScanner().scan(fileSystem);

        // The declared directory is `assets`, but the absolute listing contains
        // the substring "assets" inside the ancestor "my_assets_app" before the
        // real directory. The tail must be computed against the resolved
        // directory, not the first substring occurrence, or the emitted path is
        // corrupted to something like assets/_app.../assets/logo.png.
        expect(spec.assets.map((asset) => asset.path), ['assets/logo.png']);
      },
    );

    test('a map-shaped asset entry contributes its path', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - path: assets/images/logo.png\n'
              '    - assets/images/icon.png\n',
        )
        ..seed('assets/images/logo.png', 'png')
        ..seed('assets/images/icon.png', 'png');

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.assets.map((asset) => asset.path), [
        'assets/images/logo.png',
        'assets/images/icon.png',
      ]);
    });

    test(
      'two paths that derive the same name get distinct constants',
      () async {
        final fileSystem = InMemoryFileSystem()
          ..seed(
            'pubspec.yaml',
            'name: sample_app\n'
                'flutter:\n'
                '  assets:\n'
                '    - assets/logo.png\n'
                '    - assets/logo.jpg\n',
          )
          ..seed('assets/logo.png', 'png')
          ..seed('assets/logo.jpg', 'jpg');

        final spec = await const PubspecAssetScanner().scan(fileSystem);

        expect(spec.assets.map((asset) => asset.name), ['logo', 'logo2']);
        expect(spec.assets.map((asset) => asset.path), [
          'assets/logo.png',
          'assets/logo.jpg',
        ]);
      },
    );
  });

  group('PubspecAssetScanner — path normalization', () {
    test('a ./-prefixed and a backslash entry both normalize', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - ./assets/images/logo.png\n'
              '    - assets\\icons\\arrow.svg\n',
        );

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      // The emitted constants are what a widget passes to `Image.asset`: a
      // `*` in place of `/` is a key the bundle does not contain, and a `./`
      // left in place is a path no asset manifest declares.
      expect(spec.assets.map((asset) => asset.path), [
        'assets/images/logo.png',
        'assets/icons/arrow.svg',
      ]);
      expect(spec.assets.map((asset) => asset.name), [
        'imagesLogo',
        'iconsArrow',
      ]);
    });

    test('a directory entry whose listing comes back with backslashes', () async {
      final fileSystem = _BackslashListingFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - assets/icons/\n',
        )
        ..seed('assets/icons/arrow.svg', 'svg');

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      // A Windows listing hands back `assets\\icons\\arrow.svg`; re-rooting it
      // under the declared directory must still produce one forward-slash path.
      expect(spec.assets.map((asset) => asset.path), [
        'assets/icons/arrow.svg',
      ]);
    });

    test('a font family that is not a string is skipped, not fatal', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  fonts:\n'
              '    - family: 42\n'
              '      fonts:\n'
              '        - asset: assets/fonts/Bogus.ttf\n'
              '    - family: Inter\n'
              '      fonts:\n'
              '        - asset: assets/fonts/Inter-Regular.ttf\n',
        );

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      // A malformed family is skipped; calling `.trim()` on it would throw and
      // take the whole scan (including the valid family) with it.
      expect(spec.fonts.map((font) => font.family), ['Inter']);
    });
  });

  group('PubspecAssetScanner — fonts', () {
    test('reads a font family with its declared font files', () async {
      final fileSystem = InMemoryFileSystem()..seed('pubspec.yaml', _pubspec);

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.fonts, hasLength(1));
      expect(spec.fonts.single.family, 'Inter');
      expect(spec.fonts.single.name, 'interFontFamily');
      expect(spec.fonts.single.assets, [
        'assets/fonts/Inter-Regular.ttf',
        'assets/fonts/Inter-Bold.ttf',
      ]);
    });

    test('a repeated font family deduplicates its constant name', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  fonts:\n'
              '    - family: Inter\n'
              '      fonts:\n'
              '        - asset: assets/fonts/Inter-Regular.ttf\n'
              '    - family: Inter\n'
              '      fonts:\n'
              '        - asset: assets/fonts/Inter-Bold.ttf\n',
        );

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.fonts.map((font) => font.name), [
        'interFontFamily',
        'interFontFamily2',
      ]);
    });

    test('font files are declared assets, so verify can catch a gap', () async {
      final fileSystem = InMemoryFileSystem()..seed('pubspec.yaml', _pubspec);

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(
        spec.declared.map((entry) => entry.path),
        containsAll([
          'assets/fonts/Inter-Regular.ttf',
          'assets/fonts/Inter-Bold.ttf',
        ]),
      );
      // Font files are not asset constants: the family constant names them.
      expect(
        spec.assets.map((asset) => asset.path),
        isNot(contains('assets/fonts/Inter-Regular.ttf')),
      );
      // A font file is a FILE declaration, so verify checks it as one file
      // rather than as an expandable directory.
      final fontFiles = spec.declared.where(
        (entry) => entry.path.startsWith('assets/fonts/'),
      );
      expect(fontFiles, hasLength(2));
      expect(fontFiles.every((entry) => entry.isDirectory), isFalse);
    });
  });

  group('SkinScanException', () {
    test('reports the file and the fix hint', () async {
      Object? thrown;
      try {
        await const PubspecAssetScanner().scan(InMemoryFileSystem());
      } on Object catch (error) {
        thrown = error;
      }

      expect(thrown, isA<SkinScanException>());
      final rendered = thrown.toString();
      expect(rendered, contains('SkinScanException:'));
      expect(rendered, contains('pubspec.yaml'));
      expect(rendered, contains('--> fix:'));
    });

    test('renders without a fix hint when none is given', () {
      expect(SkinScanException('boom').toString(), 'SkinScanException: boom');
    });
  });

  group('PubspecAssetScanner — edge cases', () {
    test('a pubspec with no flutter section is an empty skin', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: sample_app\n');

      final spec = await const PubspecAssetScanner().scan(fileSystem);

      expect(spec.assets, isEmpty);
      expect(spec.fonts, isEmpty);
      expect(spec.declared, isEmpty);
    });

    test('an absent pubspec is a SkinScanException', () async {
      final fileSystem = InMemoryFileSystem();

      await expectLater(
        const PubspecAssetScanner().scan(fileSystem),
        throwsA(isA<SkinScanException>()),
      );
    });

    test('an unparsable pubspec is a SkinScanException', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: [unclosed\n');

      await expectLater(
        const PubspecAssetScanner().scan(fileSystem),
        throwsA(isA<SkinScanException>()),
      );
    });

    test('is deterministic — same tree, same spec', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', _pubspec)
        ..seed('assets/icons/star.svg', 'svg')
        ..seed('assets/icons/arrow_left.svg', 'svg');

      final first = await const PubspecAssetScanner().scan(fileSystem);
      final second = await const PubspecAssetScanner().scan(fileSystem);

      expect(
        first.assets.map((asset) => '${asset.name}=${asset.path}'),
        second.assets.map((asset) => '${asset.name}=${asset.path}'),
      );
    });
  });
}

/// A file system whose listing comes back the way a Windows listing does.
final class _BackslashListingFileSystem extends InMemoryFileSystem {
  @override
  Future<List<String>> list(String path, {bool recursive = false}) async =>
      (await super.list(
        path,
        recursive: recursive,
      )).map((String file) => file.replaceAll('/', r'\')).toList();
}
