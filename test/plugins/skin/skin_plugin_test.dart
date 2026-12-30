import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/skin/skin_plugin.dart';

/// `SkinPlugin` — the design-system asset emitter (ZCG-010 / issue #69).
///
/// The contract under test:
///
///  * the plugin scans `pubspec.yaml` and emits `abstract final class AppAssets`
///    of `static const String` constants — one per declared asset (a directory
///    declaration expands to one per file) plus one per font family;
///  * the emitted bytes are a pure function of the scanned spec, so the golden
///    fixture pins them;
///  * `verify` FAILS when a declared asset or font file is missing from the
///    tree, naming every gap instead of the first;
///  * emission is 100% `package:code_builder` (AGENTS.md rule 2).
const _pubspec = '''
name: sample_app
flutter:
  assets:
    - assets/images/logo.png
    - assets/icons/
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
''';

/// The bytes `_pubspec` must emit. Pinned so a change to the emitted shape is
/// a deliberate, reviewed edit rather than an accident.
const _expectedAppAssets = '''
/// Typed asset constants scanned from pubspec.yaml — generated, do not edit.
abstract final class AppAssets {
  static const String imagesLogo = 'assets/images/logo.png';

  static const String iconsArrowLeft = 'assets/icons/arrow_left.svg';

  static const String interFontFamily = 'Inter';
}
''';

InMemoryFileSystem _tree({String pubspec = _pubspec}) => InMemoryFileSystem()
  ..seed('pubspec.yaml', pubspec)
  ..seed('assets/images/logo.png', 'png')
  ..seed('assets/icons/arrow_left.svg', 'svg')
  ..seed('assets/fonts/Inter-Regular.ttf', 'ttf');

void main() {
  group('SkinPlugin — descriptor', () {
    test('provides the assets capability and depends on nothing', () {
      final plugin = SkinPlugin();

      expect(plugin.id, 'skin');
      expect(plugin.name, isNotEmpty);
      expect(plugin.provides, contains(Capability.assets));
      expect(plugin.dependsOn, isEmpty);
    });
  });

  group('SkinPlugin — AppAssets', () {
    test('emits abstract final class AppAssets of typed constants', () async {
      final spec = await SkinPlugin().scan(_tree());

      final source = SkinPlugin().emitAppAssets(spec);

      expect(source, contains('abstract final class AppAssets'));
      expect(
        source,
        contains("static const String imagesLogo = 'assets/images/logo.png';"),
      );
      expect(
        source,
        contains(
          "static const String iconsArrowLeft = 'assets/icons/arrow_left.svg';",
        ),
      );
      expect(
        source,
        contains("static const String interFontFamily = 'Inter';"),
      );
    });

    test('is deterministic — same tree, same bytes', () async {
      final first = await SkinPlugin().plan(
        GenerationContext.create(fileSystem: _tree()),
      );
      final second = await SkinPlugin().plan(
        GenerationContext.create(fileSystem: _tree()),
      );

      expect(first.operations.single.content, second.operations.single.content);
    });

    test('pins the emitted bytes for a scanned tree', () async {
      final spec = await SkinPlugin().scan(_tree());

      expect(SkinPlugin().emitAppAssets(spec), _expectedAppAssets);
    });

    test('matches the checked-in golden fixture', () async {
      final fixtureDir = Directory('test/fixtures/skin');
      final fixturePubspec = File(p.join(fixtureDir.path, 'pubspec.yaml'))
          .readAsStringSync();
      final golden = File(p.join(fixtureDir.path, 'app_assets.golden.dart'))
          .readAsStringSync();
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', fixturePubspec);
      for (final asset in _fixtureFiles) {
        fileSystem.seed(asset, 'fixture');
      }

      final source = SkinPlugin().emitAppAssets(
        await SkinPlugin().scan(fileSystem),
      );

      expect(source, golden);
    });

    test('parses as a valid Dart compilation unit', () async {
      final spec = await SkinPlugin().scan(_tree());

      expect(
        parseString(content: SkinPlugin().emitAppAssets(spec)).errors,
        isEmpty,
      );
    });

    test('an empty pubspec still emits a valid empty AppAssets', () async {
      final spec = await SkinPlugin().scan(
        InMemoryFileSystem()..seed('pubspec.yaml', 'name: sample_app\n'),
      );

      final source = SkinPlugin().emitAppAssets(spec);

      expect(source, contains('abstract final class AppAssets'));
      expect(parseString(content: source).errors, isEmpty);
    });
  });

  group('SkinPlugin — plan', () {
    test('plans lib/src/skin/app_assets.dart', () async {
      final plan = await SkinPlugin().plan(
        GenerationContext.create(fileSystem: _tree()),
      );

      expect(plan.operations.map((operation) => operation.path), [
        'lib/src/skin/app_assets.dart',
      ]);
      expect(plan.operations.single.content, _expectedAppAssets);
      expect(plan.operations.single.content!.contains('StringBuffer'), isFalse);
    });
  });

  group('SkinPlugin — verify', () {
    test('passes when every declared asset and font file exists', () async {
      final result = await SkinPlugin().verify(
        GenerationContext.create(fileSystem: _tree()),
      );

      expect(result.isValid, isTrue);
      expect(result.reasons, isEmpty);
    });

    test('fails when a declared asset is missing', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', _pubspec)
        ..seed('assets/icons/arrow_left.svg', 'svg')
        ..seed('assets/fonts/Inter-Regular.ttf', 'ttf');

      final result = await SkinPlugin().verify(
        GenerationContext.create(fileSystem: fileSystem),
      );

      expect(result.isValid, isFalse);
      expect(result.reasons, hasLength(1));
      expect(result.reasons.single, contains('assets/images/logo.png'));
    });

    test('fails naming every missing asset, not just the first', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - assets/images/logo.png\n'
              '    - assets/icons/star.svg\n'
              '    - assets/data/seed.json\n'
              '  fonts:\n'
              '    - family: Inter\n'
              '      fonts:\n'
              '        - asset: assets/fonts/Inter-Regular.ttf\n'
              '        - asset: assets/fonts/Inter-Bold.ttf\n',
        )
        ..seed('assets/images/logo.png', 'png')
        ..seed('assets/fonts/Inter-Regular.ttf', 'ttf');

      final result = await SkinPlugin().verify(
        GenerationContext.create(fileSystem: fileSystem),
      );

      expect(result.isValid, isFalse);
      expect(result.reasons, hasLength(3));
      expect(
        result.reasons.join('\n'),
        allOf(
          contains('assets/icons/star.svg'),
          contains('assets/data/seed.json'),
          contains('assets/fonts/Inter-Bold.ttf'),
        ),
      );
    });

    test('fails when a declared asset DIRECTORY is empty', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - assets/icons/\n',
        );

      final result = await SkinPlugin().verify(
        GenerationContext.create(fileSystem: fileSystem),
      );

      expect(result.isValid, isFalse);
      expect(result.reasons.single, contains('assets/icons'));
    });

    test(
      'passes when a declared asset DIRECTORY holds a nested file',
      () async {
        final fileSystem = InMemoryFileSystem()
          ..seed(
            'pubspec.yaml',
            'name: sample_app\n'
                'flutter:\n'
                '  assets:\n'
                '    - assets/icons/\n',
          )
          ..seed('assets/icons/nested/deep.svg', 'svg');

        final result = await SkinPlugin().verify(
          GenerationContext.create(fileSystem: fileSystem),
        );

        expect(result.isValid, isTrue);
        expect(result.reasons, isEmpty);
      },
    );

    test('fails closed when there is no pubspec to scan', () async {
      final result = await SkinPlugin().verify(
        GenerationContext.create(fileSystem: InMemoryFileSystem()),
      );

      expect(result.isValid, isFalse);
      expect(result.reasons.single, contains('pubspec.yaml'));
    });

    test('escapes a dollar sign in an asset path (issue #2149)', () async {
      // literalString(raw: false) left `$` unescaped in the emitted asset
      // path, so an asset carrying it interpolated in the generated constant.
      // (Real pubspecs don't put `$` in asset paths; this pins the escaping
      // the shared helper now guarantees for any dynamic path.)
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: sample_app\n'
              'flutter:\n'
              '  assets:\n'
              '    - assets/im'
              r'$ag.png'
              '\n',
        )
        ..seed(
          'assets/im'
              r'$ag.png',
          'png',
        );
      final source = SkinPlugin().emitAppAssets(
        await SkinPlugin().scan(fileSystem),
      );
      expect(source, contains(r"'assets/im\$ag.png'"));
    });
  });
}

/// The asset files the golden fixture declares, so the in-memory tree matches
/// the checked-in pubspec.
const _fixtureFiles = [
  'assets/images/logo.png',
  'assets/icons/arrow_left.svg',
  'assets/icons/star.svg',
  'assets/data/seed.json',
  'assets/fonts/Inter-Regular.ttf',
  'assets/fonts/OpenSans-Regular.ttf',
];
