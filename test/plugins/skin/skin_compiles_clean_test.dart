import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/skin/skin_plugin.dart';

/// Compiles-clean gate for the skin (asset) emitter (AGENTS.md rule 4).
///
/// The per-plugin suite asserts substrings, the pinned bytes and
/// `parseString(...).errors.isEmpty` — syntax, never semantics — so an emitted
/// `AppAssets` carrying a duplicate member or a value that is not a constant
/// would still pass green. This gate writes the emitted `app_assets.dart` into
/// a real package and runs `dart analyze` over it.
///
/// `AppAssets` is pure Dart (String constants, no imports), so the fixture
/// package needs no dependency at all: it resolves with an SDK constraint only.
void main() {
  test('AppAssets emits compilable Dart', () async {
    await _emitsCompilableDart(
      pubspec: _pubspec,
      files: const {
        'assets/images/logo.png': 'png',
        'assets/icons/arrow_left.svg': 'svg',
        'assets/fonts/Inter-Regular.ttf': 'ttf',
      },
    );
  });

  test('AppAssets compiles under a duplicate font family', () async {
    // Two `flutter: fonts:` entries may legally share a `family:`; the font
    // constant names must deduplicate so the emitted class has no
    // `duplicate_definition` member (review finding on #81).
    await _emitsCompilableDart(
      pubspec: _collisionPubspec,
      files: const {
        'assets/fonts/Inter-Regular.ttf': 'ttf',
        'assets/fonts/Inter-Bold.ttf': 'ttf',
      },
    );
  });

  test('AppAssets compiles under a duplicate asset constant name', () async {
    // `assets/icons/arrow_left.svg` and `assets/icons/arrow-left.svg` both
    // derive `iconsArrowLeft`; the asset constant names must deduplicate so
    // the emitted class still compiles (review finding on #81).
    await _emitsCompilableDart(
      pubspec: _assetCollisionPubspec,
      files: const {
        'assets/icons/arrow_left.svg': 'svg',
        'assets/icons/arrow-left.svg': 'svg',
      },
    );
  });
}

/// Writes the `AppAssets` emitted for [pubspec] over [files] into a throwaway
/// package and asserts `dart analyze` is clean.
Future<void> _emitsCompilableDart({
  required String pubspec,
  required Map<String, String> files,
}) async {
  final temp = Directory.systemTemp.createTempSync('zcg_skin_compiles_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  final fileSystem = InMemoryFileSystem()..seed('pubspec.yaml', pubspec);
  for (final entry in files.entries) {
    fileSystem.seed(entry.key, entry.value);
  }
  final plan = await SkinPlugin().plan(
    GenerationContext.create(fileSystem: fileSystem),
  );
  final content = plan.operations.single.content!;

  final lib = Directory(p.join(temp.path, 'lib'))..createSync(recursive: true);
  File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
    'name: zcg_skin_compiles\n'
    'environment:\n'
    '  sdk: $emittedSdkConstraint\n',
  );
  File(p.join(lib.path, 'app_assets.dart')).writeAsStringSync(content);

  final pubCache = Platform.environment['PUB_CACHE'];
  final get = Process.runSync(
    Platform.resolvedExecutable,
    ['pub', 'get'],
    workingDirectory: temp.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

  final analyze = Process.runSync(Platform.resolvedExecutable, [
    'analyze',
  ], workingDirectory: temp.path);
  expect(
    analyze.exitCode,
    0,
    reason: 'emitted output does not compile:\n${analyze.stdout}',
  );
}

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

const _collisionPubspec = '''
name: sample_app
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Bold.ttf
''';

const _assetCollisionPubspec = '''
name: sample_app
flutter:
  assets:
    - assets/icons/arrow_left.svg
    - assets/icons/arrow-left.svg
''';
