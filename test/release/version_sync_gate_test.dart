import 'dart:io';

import 'package:test/test.dart';

/// Gate for `scripts/check_three_layer_version_sync.sh` (ZCG-016, #91).
///
/// The version-sync script asserts that the three Layer packages that ship on
/// the `8.0.0-dev.N` line stay in parity, that `zuraffa_core` (which is
/// `publish_to: none`) is parity-checked but never a publish step, and that a
/// `publish_to: none` package can never appear in the publish chain.
///
/// The script is exercised against a throwaway fixture tree (`--root`) so the
/// test is hermetic: it never clones the real sibling repos and never depends
/// on their checked-out state. The fixture mirrors the real layout — the codegen
/// checkout at `<root>/codegen` with the sibling monorepo at `<root>/zuraffa`,
/// i.e. one level above the codegen root.
void main() {
  late Directory root;
  late File script;

  /// The codegen package root inside the fixture tree; the sibling `zuraffa/`
  /// monorepo sits one level up at `<root>/zuraffa`.
  late String codegenRoot;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg016_root');
    codegenRoot = '${root.path}/codegen';
    script = File(
      '${Directory.current.path}/scripts/check_three_layer_version_sync.sh',
    );
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes `<dir>/pubspec.yaml` with the given name/version/publish_to.
  void writePkg(String dir, String name, String version, {String? publishTo}) {
    final pubspec =
        'name: $name\n'
        'version: $version\n'
        '${publishTo == null ? '' : 'publish_to: $publishTo\n'}';
    File('${root.path}/$dir/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync(pubspec);
  }

  /// A fixture tree whose three Layer packages all sit on [version]: the codegen
  /// package at `<root>/codegen` and the sibling `zuraffa/` monorepo at
  /// `<root>/zuraffa`.
  void seedParityTree(String version) {
    writePkg(
      'codegen',
      'zuraffa_codegen',
      version,
      publishTo: 'https://pub.dev',
    );
    writePkg(
      'zuraffa/zuraffa_core',
      'zuraffa_core',
      version,
      publishTo: 'none',
    );
    writePkg('zuraffa', 'zuraffa', version, publishTo: 'https://pub.dev');
  }

  ProcessResult runScript(List<String> args) => Process.runSync('bash', [
    script.path,
    ...args,
  ], workingDirectory: root.path);

  test('green: matching expected version exits 0', () {
    seedParityTree('8.0.0-dev.1');
    final r = runScript(['8.0.0-dev.1', '--root', codegenRoot]);
    expect(r.exitCode, 0, reason: 'stdout:\n${r.stdout}\nstderr:\n${r.stderr}');
  });

  test('red: a deliberately wrong version exits non-zero and names every '
      'mismatching package', () {
    seedParityTree('8.0.0-dev.1');
    final r = runScript(['8.0.0-dev.0', '--root', codegenRoot]);
    expect(r.exitCode, isNot(0));
    final out = '${r.stdout}\n${r.stderr}';
    for (final pkg in ['zuraffa_codegen', 'zuraffa_core', 'zuraffa']) {
      expect(
        out,
        contains(pkg),
        reason: 'mismatch report must name $pkg:\n$out',
      );
    }
    // It must surface both the expected and the found version.
    expect(out, contains('8.0.0-dev.0'));
    expect(out, contains('8.0.0-dev.1'));
  });

  test('publish chain excludes publish_to:none packages', () {
    seedParityTree('8.0.0-dev.1');
    final r = runScript(['8.0.0-dev.1', '--root', codegenRoot]);
    expect(r.exitCode, 0, reason: 'stderr:\n${r.stderr}');
    final out = '${r.stdout}';
    // The publish chain lists only registry packages; zuraffa_core (none) is
    // parity-checked but must not be printed as a publish step.
    final publishLines = out
        .split('\n')
        .where((l) => l.toLowerCase().contains('publish'))
        .join('\n');
    expect(
      publishLines,
      isNot(contains('zuraffa_core')),
      reason: 'publish chain must not list zuraffa_core:\n$out',
    );
  });

  test('fails loudly if a publish_to:none package is in the publish chain', () {
    // A broken fixture: zuraffa_core keeps `publish_to: none`, but the caller
    // names it in --publish-chain — the script must reject any none package
    // that leaks into the chain.
    writePkg(
      'codegen',
      'zuraffa_codegen',
      '8.0.0-dev.1',
      publishTo: 'https://pub.dev',
    );
    writePkg(
      'zuraffa/zuraffa_core',
      'zuraffa_core',
      '8.0.0-dev.1',
      publishTo: 'none',
    );
    writePkg('zuraffa', 'zuraffa', '8.0.0-dev.1', publishTo: 'https://pub.dev');
    // Ask the script to treat zuraffa_core as a publish step explicitly.
    final r = runScript([
      '8.0.0-dev.1',
      '--root',
      codegenRoot,
      '--publish-chain',
      'zuraffa_core,zuraffa_codegen,zuraffa',
    ]);
    expect(
      r.exitCode,
      isNot(0),
      reason:
          'a none package in the publish chain must fail:\n'
          '${r.stdout}\n${r.stderr}',
    );
    final out = '${r.stdout}\n${r.stderr}';
    expect(
      out.toLowerCase(),
      contains('publish_to'),
      reason: 'the failure must name the publish_to cause:\n$out',
    );
    expect(out, contains('zuraffa_core'));
  });

  test('missing expected-version argument is a usage error', () {
    seedParityTree('8.0.0-dev.1');
    final r = runScript(['--root', codegenRoot]);
    expect(r.exitCode, isNot(0));
    expect('${r.stdout}\n${r.stderr}'.toLowerCase(), contains('usage'));
  });

  test(
    'default --root resolves to the checkout and finds the sibling monorepo',
    () {
      // No --root: the script must derive the codegen root from its own location
      // (scripts/..) and the sibling monorepo one level above that. Copy the
      // script into a fixture checkout so the default resolves inside the
      // hermetic tree rather than the real checkout.
      seedParityTree('8.0.0-dev.1');
      final copied =
          File('$codegenRoot/scripts/check_three_layer_version_sync.sh')
            ..createSync(recursive: true)
            ..writeAsStringSync(script.readAsStringSync());
      final r = Process.runSync('bash', [
        copied.path,
        '8.0.0-dev.1',
      ], workingDirectory: root.path);
      expect(
        r.exitCode,
        0,
        reason:
            'no --root must default to the checkout and find the sibling:\n'
            '${r.stdout}\n${r.stderr}',
      );
    },
  );
}
