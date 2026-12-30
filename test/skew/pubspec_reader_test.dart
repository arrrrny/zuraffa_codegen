import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/skew/pubspec_reader.dart';

/// `ZfaPubspec` — the clean-room `pubspec.yaml` reader the skew contract
/// depends on (issue #157).
///
/// `ZfaPubspec` reads a package's `version` through `loadYaml` +
/// `Version.parse` — never a line scan. These tests pin the version forms the
/// old `split('\n')` scanner got wrong: quoted, trailing comment, CRLF,
/// space-before-colon, and a nested `version:` that must not shadow the
/// top-level one.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_pubspec_reader_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a pubspec at a fresh package dir with the exact [contents] and
  /// reads its version back.
  String? readVersionFrom(String contents) {
    final dir = Directory('${root.path}/pkg')..createSync(recursive: true);
    File('${dir.path}/pubspec.yaml').writeAsStringSync(contents);
    return ZfaPubspec.load(dir.path).version?.toString();
  }

  test('reads a plain version', () {
    expect(readVersionFrom('name: p\nversion: 8.0.0-dev.7\n'), '8.0.0-dev.7');
  });

  test('reads a quoted version', () {
    expect(readVersionFrom('name: p\nversion: "8.0.0-dev.7"\n'), '8.0.0-dev.7');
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
    expect(readVersionFrom('name: p\nversion : 8.0.0-dev.7\n'), '8.0.0-dev.7');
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

  test('a missing pubspec yields a reader with a null version', () {
    expect(ZfaPubspec.load(root.path).version, isNull);
  });

  // issue #2040: a YAML syntax error must fail closed with ZfaMisuseError
  // (carrying a fix hint), never a raw YamlException.
  test('a malformed pubspec throws ZfaMisuseError with a fix hint', () {
    final dir = Directory('${root.path}/pkg')..createSync(recursive: true);
    File('${dir.path}/pubspec.yaml')
        .writeAsStringSync('name: p\nversion: [1, 2\n');

    expect(
      () => ZfaPubspec.load(dir.path),
      throwsA(
        isA<ZfaMisuseError>().having((e) => e.fixHint, 'fixHint', isNotEmpty),
      ),
    );
  });

  // issue #2040: a multi-line CRLF pubspec keeps single line breaks. The
  // multiline plain scalar for `resolution` is the observable — a doubled
  // line ending after the first would leave a blank line inside it (a
  // different folded value or a parse error), while the fix keeps it folded
  // on single newlines. `version`/`surface_floor` are single tokens.
  test('a multi-line CRLF pubspec keeps single line breaks and parses surface_floor', () {
    final dir = Directory('${root.path}/pkg')..createSync(recursive: true);
    File('${dir.path}/pubspec.yaml').writeAsStringSync(
      'name: p\r\n'
      'resolution: work\r\n'
      '  space\r\n'
      'version: 8.0.0-dev.7\r\n'
      'surface_floor: 3.2.0\r\n',
    );

    final pubspec = ZfaPubspec.load(dir.path);

    expect(pubspec.version?.toString(), '8.0.0-dev.7');
    expect(pubspec.resolution, 'work space');
    expect(pubspec.surfaceFloor?.toString(), '3.2.0');
  });

  test('resolution and surfaceFloor are null when the keys are absent', () {
    final dir = Directory('${root.path}/pkg')..createSync(recursive: true);
    File('${dir.path}/pubspec.yaml')
        .writeAsStringSync('name: p\nversion: 8.0.0-dev.7\n');

    final pubspec = ZfaPubspec.load(dir.path);

    expect(pubspec.resolution, isNull);
    expect(pubspec.surfaceFloor, isNull);
    expect(pubspec.version?.toString(), '8.0.0-dev.7');
  });

  // PR #2238 review (📐): `version` is null for a non-semantic version,
  // matching the field doc and the guarded `surface_floor` beside it — a
  // malformed version must not throw a raw FormatException through load.
  test('a non-semantic version yields null, not a throw', () {
    expect(readVersionFrom('name: p\nversion: not-a-version\n'), isNull);
  });
}
