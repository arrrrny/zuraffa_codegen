import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

/// `SkewContract` — the Three-Layer major/surface compatibility gate
/// (ZCG-013 / issue #47).
///
/// The contract resolves `zuraffa_core` (Layer 1) and `zuraffa` /
/// `zuraffa_flutter` (Layer 3) from a `.dart_tool/package_config.json`,
/// verifies each resolved package's major version matches the expected `8.x`
/// line, and checks each layer against its declared surface floor
/// (`coreApiFloors`). A major mismatch or a below-floor surface is a refusal
/// carrying an actionable `--> fix:` line. These tests build synthetic
/// package_config trees so the gate is exercised without the real monorepo.
void main() {
  late Directory root;

  final List<Map<String, Object?>> packages = <Map<String, Object?>>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_skew_test_');
    packages.clear();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a package at [name] with [version] and a package_config that
  /// resolves it from a `file://` root under the temp tree.
  void writePackage(String name, String version, {String? surfaceFloor}) {
    final pkgDir = Directory('${root.path}/packages/$name')
      ..createSync(recursive: true);
    File('${pkgDir.path}/pubspec.yaml').writeAsStringSync(
      'name: $name\nversion: $version\n'
      '${surfaceFloor == null ? '' : 'surface_floor: $surfaceFloor\n'}',
    );
    File('${pkgDir.path}/lib/$name.dart').parent.createSync(recursive: true);
    File('${pkgDir.path}/lib/$name.dart').writeAsStringSync('library;\n');

    packages.add({
      'name': name,
      'rootUri': 'file://${pkgDir.path}',
      'packageUri': 'lib/',
      'languageVersion': '3.11',
    });
    final config = <String, Object?>{'configVersion': 2, 'packages': packages};
    File('${root.path}/.dart_tool/package_config.json').parent
        .createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync(jsonEncode(config));
  }

  /// Writes a package at [name] with a raw [pubspecBody] (the full pubspec
  /// text), so a regression test can pin the exact legal pubspec form.
  void writePackageRaw(String name, String pubspecBody) {
    final pkgDir = Directory('${root.path}/packages/$name')
      ..createSync(recursive: true);
    File('${pkgDir.path}/pubspec.yaml').writeAsStringSync(pubspecBody);
    File('${pkgDir.path}/lib/$name.dart').parent.createSync(recursive: true);
    File('${pkgDir.path}/lib/$name.dart').writeAsStringSync('library;\n');

    packages.add({
      'name': name,
      'rootUri': 'file://${pkgDir.path}',
      'packageUri': 'lib/',
      'languageVersion': '3.11',
    });
    final config = <String, Object?>{'configVersion': 2, 'packages': packages};
    File('${root.path}/.dart_tool/package_config.json').parent
        .createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync(jsonEncode(config));
  }

  SkewResult run() => SkewContract(root: root.path).run();

  test('matching majors at or above the floor pass', () {
    writePackage('zuraffa_core', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');
    writePackage('zuraffa', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');
    writePackage('zuraffa_flutter', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');

    final result = run();

    expect(result.ok, isTrue);
    expect(result.report, contains('OK'));
  });

  test('a Layer 1 major mismatch is a refusal', () {
    writePackage('zuraffa_core', '7.2.0', surfaceFloor: '7.0.0');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isFalse);
    expect(result.report, contains('zuraffa_core'));
    expect(result.report, contains('--> fix:'));
  });

  test('a below-floor surface is a refusal', () {
    writePackage('zuraffa_core', '8.0.0-dev.1', surfaceFloor: '9.0.0');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isFalse);
    expect(result.report, contains('--> fix:'));
  });

  test('a missing required layer package is a refusal', () {
    // `zuraffa_core` (Layer 1) is required; when it is absent the contract
    // refuses and names it (the doctor maps this to the unavailable/usage exit).
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isFalse);
    expect(result.report, contains('zuraffa_core'));
    expect(result.report, contains('--> fix:'));
  });

  test('a final release clears a floor pinned to its own pre-release', () {
    // `8.0.0` sits above every `8.0.0-dev.N`, so it clears a floor of
    // `8.0.0-dev.5` instead of being falsely refused as below-floor.
    writePackage('zuraffa_core', '8.0.0', surfaceFloor: '8.0.0-dev.5');
    writePackage('zuraffa', '8.0.0', surfaceFloor: '8.0.0-dev.5');
    writePackage('zuraffa_flutter', '8.0.0', surfaceFloor: '8.0.0-dev.5');

    final result = run();

    expect(result.ok, isTrue);
    expect(result.report, contains('OK'));
  });

  test('a pre-release below its release floor is a refusal', () {
    // `8.0.0-dev.1` is below a `8.0.0` floor.
    writePackage('zuraffa_core', '8.0.0-dev.1', surfaceFloor: '8.0.0');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isFalse);
    expect(result.report, contains('--> fix:'));
  });

  test('an unresolved optional Layer 3 package is skipped, not a refusal', () {
    // `zuraffa_flutter` is an optional Layer 3 package (a test-time fixture,
    // never a `dependencies` entry). When it does not resolve the contract
    // reports it as skipped and stays OK (exit 0) — issue #129.
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('skipped'));
    expect(result.report, contains('zuraffa_flutter'));
  });

  // Regression tests for the pubspec version reader (issue #157): the old
  // line scanner returned the wrong value — or null — for each of these legal
  // pubspecs, which the skew check then reported as a spurious skew or
  // "not resolved". Each must fail before the reader port and pass after.
  test('a quoted version is read without its quotes', () {
    writePackageRaw('zuraffa_core', 'version: "8.0.0-dev.1"\n');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('OK'));
  });

  test('a nested version key before the top-level one is ignored', () {
    writePackageRaw(
      'zuraffa_core',
      'dependency_overrides:\n'
          '  some_dep:\n'
          '    version: 1.2.3\n'
          'version: 8.0.0-dev.1\n',
    );
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('OK'));
  });

  test('a trailing comment on version is ignored', () {
    writePackageRaw('zuraffa_core', 'version: 8.0.0-dev.1 # trailing\n');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('OK'));
  });

  test('a CRLF pubspec version is read', () {
    writePackageRaw(
      'zuraffa_core',
      'name: zuraffa_core\r\nversion: 8.0.0-dev.1\r\n',
    );
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('OK'));
  });

  test('a space-before-colon version is read', () {
    writePackageRaw('zuraffa_core', 'version : 8.0.0-dev.1\n');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isTrue, reason: result.report);
    expect(result.report, contains('OK'));
  });

  test('a package missing from package_config still reports not resolved', () {
    // Negative control: zuraffa_core is required and absent, so the contract
    // refuses and names it (the old scanner's "not resolved" path preserved).
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final result = run();

    expect(result.ok, isFalse);
    expect(result.report, contains('zuraffa_core'));
    expect(result.report, contains('not resolved'));
  });

  test('two runs produce a byte-identical report (determinism)', () {
    writePackage('zuraffa_core', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');
    writePackage('zuraffa', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');
    writePackage('zuraffa_flutter', '8.0.0-dev.1', surfaceFloor: '8.0.0-dev.0');

    final first = run().report;
    final second = run().report;

    expect(second, first);
  });
}
