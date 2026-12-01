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
    final temp = Directory.systemTemp.createTempSync('zcg_skin_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final fileSystem = InMemoryFileSystem()
      ..seed('pubspec.yaml', _pubspec)
      ..seed('assets/images/logo.png', 'png')
      ..seed('assets/icons/arrow_left.svg', 'svg')
      ..seed('assets/fonts/Inter-Regular.ttf', 'ttf');
    final plan = await SkinPlugin().plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final content = plan.operations.single.content!;

    final lib = Directory(p.join(temp.path, 'lib'))
      ..createSync(recursive: true);
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_skin_compiles\n'
      'environment:\n'
      '  sdk: ^3.11.0\n',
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
  });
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
