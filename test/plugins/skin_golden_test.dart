import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/plugins/skin/skin_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the skin plugin (issue #2099).
///
/// The skin plugin scans a pubspec asset tree and emits the typed asset
/// constants through its real `scan` + `emitAppAssets` path. Two cases: a
/// full tree with images, icons and fonts (happy) and a tree with only an
/// image (edge — the reduced asset set).
const _fullPubspec = '''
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

const _imageOnlyPubspec = '''
name: sample_app
flutter:
  assets:
    - assets/images/logo.png
''';

InMemoryFileSystem _tree(String pubspec) => InMemoryFileSystem()
  ..seed('pubspec.yaml', pubspec)
  ..seed('assets/images/logo.png', 'png')
  ..seed('assets/icons/arrow_left.svg', 'svg')
  ..seed('assets/fonts/Inter-Regular.ttf', 'ttf');

void main() {
  test('happy path — a full asset tree emits the typed constants', () async {
    final spec = await SkinPlugin().scan(_tree(_fullPubspec));
    recordGolden(
      plugin: 'skin',
      caseName: 'happy',
      outputs: [EmittedOutput.single(SkinPlugin().emitAppAssets(spec))],
    );
  });

  test('edge — an image-only tree emits the reduced constants', () async {
    final spec = await SkinPlugin().scan(_tree(_imageOnlyPubspec));
    recordGolden(
      plugin: 'skin',
      caseName: 'edge',
      outputs: [EmittedOutput.single(SkinPlugin().emitAppAssets(spec))],
    );
  });
}
