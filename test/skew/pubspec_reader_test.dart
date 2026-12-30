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
    File('${dir.path}/pubspec.yaml').writeAsStringSync('name: p\nversion: [1, 2\n');

    expect(
      () => ZfaPubspec.load(dir.path),
      throwsA(
        isA<ZfaMisuseError>().having(
          (e) => e.fixHint,
          'fixHint',
          isNotEmpty,
        ),
      ),
    );
  });
}
