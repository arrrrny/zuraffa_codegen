import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the Layer 3 Flutter bridge emitter (AGENTS.md
/// rule 15, issue #489).
///
/// `flutter_bridges_test` asserts what the emitter *says*: substrings, and
/// `parseString(...).errors.isEmpty` — syntax, never semantics. That is exactly
/// the shape rule 15 forbids: an emitted widget can name a kernel type the
/// facade does not export and still parse. This gate writes every emitted
/// bridge into a throwaway package with a real `pubspec.yaml`, resolves the
/// real Flutter SDK and the real `zuraffa` facade, and runs `dart analyze`
/// over it.
///
/// The facade is the one THIS generator emits, not the hosted `zuraffa`: the
/// bridges name runtime types (`ZfaEffect`, `ZfaSignalLeakDetector`, the
/// `AsyncSlice` leaves) that this PR adds to the curated Layer 3 allowlist, so
/// the hosted facade predating that allowlist cannot resolve them. Emitting it
/// here measures the bridges against the facade a consumer will receive.
void main() {
  // Shared-host headroom: `pub get` + zorphy build + `dart analyze` over the
  // emitted Flutter facade took over 3 minutes unloaded, exceeded 5 and then
  // 10 minutes under `dart test -j 2` on a loaded lane host. Matches the
  // 15-minute budget `vendure_compiles_clean_test` already carries.
  const toolchainTimeout = Timeout(Duration(minutes: 15));

  test('every emitted bridge analyzes clean in a real Flutter package', () async {
    final flutterRoot = _flutterRoot();
    if (flutterRoot == null) {
      if (Platform.environment['CI'] == 'true') {
        fail(
          'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) '
          'while CI=true — the compiles-clean gate must fail closed instead of '
          'marking itself skipped, or a Flutter job would pass without ever '
          'compiling the emitted bridges (issue #2197).',
        );
      }
      markTestSkipped(
        'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) — '
        'the compiles-clean gate resolves package:flutter from the SDK',
      );
      return;
    }
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa_core dependency',
      );
      return;
    }

    final workspace = await Directory.systemTemp.createTemp(
      'zcg_flutter_bridges_',
    );
    addTearDown(() {
      if (workspace.existsSync()) workspace.deleteSync(recursive: true);
    });

    final manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();
    final facade = Directory('${workspace.path}/zuraffa')..createSync();
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${facade.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }

    // The fixture IS the emitted `zuraffa_flutter` package: the root widget
    // suites import `package:zuraffa_flutter/zuraffa_flutter.dart`, so the
    // package name and the barrel must match the real emission.
    final app = Directory('${workspace.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zuraffa_flutter\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.13.0\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n'
      '  vm_service: ^15.4.0\n'
      '  zorphy_annotation: ^3.11.6\n'
      '  zuraffa:\n'
      '    path: ../zuraffa\n'
      '  # Issue 2001: the in-process flutter_test backend lives in\n'
      '  # lib/src/testing/ and the barrel re-exports it, so the emitted lib/\n'
      '  # imports flutter_test — it is a production dependency, matching the\n'
      '  # emitted pubspec (the dev.63/65 trade-off restored).\n'
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  # Issue #1940: the emitted testing suites import the current Material\n'
      '  # API (`package:material_ui/material_ui.dart`) instead of the\n'
      '  # deprecated `package:flutter/material.dart`.\n'
      '  material_ui: ^1.14.0\n'
      '  build_runner: ^2.16.1\n'
      '  zorphy: ^3.11.6\n'
      '  flutter_lints: ^6.0.0\n'
      '  # Issue 2530: the facade deprecation barrel re-exports the dev-only\n'
      '  # zuraffa_flutter_testing companion, so the fixture dev-depends the\n'
      '  # facade on it by path (the facade dev path).\n'
      '  zuraffa_flutter_testing:\n'
      '    path: ../zuraffa_flutter_testing\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );
    // Every emitted file except the pubspec (the fixture owns that: it needs
    // the path override and the Flutter SDK dev dependency): the barrel, one
    // library per bridge under lib/src/bridges/, and the root widget suites
    // under test/bridges/. A bridge may reference a sibling
    // (ControlledWidget.dispatch defaults to CleanView.of), and that relative
    // import only resolves in the real layout.
    for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
      if (op.path == 'pubspec.yaml') continue;
      final file = File('${app.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }

    // Issue 2530: the facade deprecation barrel re-exports the dev-only
    // companion, so the fixture materializes it beside the facade (the real
    // self-host emit writes both under zuraffa_flutter/) and dev-depends the
    // facade on it by path. Its pubspec is fixture-owned (zuraffa_core path
    // override), like the standalone companion gate.
    final companion = Directory('${workspace.path}/zuraffa_flutter_testing')
      ..createSync();
    File('${companion.path}/pubspec.yaml').writeAsStringSync(
      'name: zuraffa_flutter_testing\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.13.0\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n'
      '  zorphy_annotation: ^3.11.6\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      '  vm_service: ^15.4.0\n'
      'dev_dependencies:\n'
      '  # Issue 2736: the in-process flutter_test backend is emitted under\n'
      '  # test/ (not the published lib/), so flutter_test is a DEV dependency\n'
      '  # — not production — keeping the manifest-check gate and pub publish\n'
      '  # happy.\n'
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  build_runner: ^2.16.1\n'
      '  zorphy: ^3.11.6\n'
      '  material_ui: ^1.14.0\n'
      '  flutter_lints: ^6.0.0\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );
    for (final op in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
      manifest,
    )) {
      if (op.path == 'pubspec.yaml') continue;
      final file = File('${companion.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    File('${companion.path}/analysis_options.yaml').writeAsStringSync(
      File('test/self_host/fixtures/zuraffa_flutter_analysis_options.yaml')
          .readAsStringSync(),
    );

    // The consumer's OWN lint rule set, mirrored from arrrrny/zuraffa_flutter
    // (issue #871, zuraffa_flutter#80): the fixture includes flutter_lints 6
    // with the strict modes and async/lifecycle rules the consumer requests,
    // which is what `flutter analyze --fatal-infos` grades the facade with,
    // and this package's own options never enable most of those rules.
    // Without it the gate proves the emitted tree compiles, never that it is
    // lint-clean under the rules the consumer actually runs.
    File('${app.path}/analysis_options.yaml').writeAsStringSync(
      File('test/self_host/fixtures/zuraffa_flutter_analysis_options.yaml')
          .readAsStringSync(),
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = await Process.run(
      Platform.resolvedExecutable,
      const ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
    );

    // The emitted facade references generated `*.zorphy.dart` parts; the ZORPHY
    // build produces them before analyze (review of #1999: this gate analyzed
    // the emitted package without the build, so the part was missing and
    // analyze failed with uri_does_not_exist). Mirrors the archetype
    // integration test, which builds before analyzing.
    final build = await Process.run(
      Platform.resolvedExecutable,
      const ['run', 'zorphy:zorphy_cli', 'build'],
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      build.exitCode,
      0,
      reason:
          'zorroof build failed to generate the *.zorphy.dart parts:\n'
          '${build.stdout}\n${build.stderr}',
    );

    // The companion carries the zfa_e2e_driver.zorphy.dart archetype part
    // (#1998); build it in its own package so the facade barrel (which
    // re-exports the companion) resolves against the generated part.
    final companionGet = await Process.run(
      Platform.resolvedExecutable,
      const ['pub', 'get'],
      workingDirectory: companion.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      companionGet.exitCode,
      0,
      reason: 'companion pub get failed:\n${companionGet.stdout}',
    );
    final companionBuild = await Process.run(
      Platform.resolvedExecutable,
      const ['run', 'zorphy:zorphy_cli', 'build'],
      workingDirectory: companion.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      companionBuild.exitCode,
      0,
      reason:
          'companion zorphy build failed to generate the parts:\n'
          '${companionBuild.stdout}',
    );

    // Issue 2530: drop the facade lock + package_config before the refresh so
    // the final resolution is fresh and re-includes the companion path
    // dependency (a build must not leave a stale lock/config behind that
    // would drop the companion the barrel re-exports — issue #2530).
    if (File('${app.path}/pubspec.lock').existsSync()) {
      File('${app.path}/pubspec.lock').deleteSync();
    }
    if (File('${app.path}/.dart_tool/package_config.json').existsSync()) {
      File('${app.path}/.dart_tool/package_config.json').deleteSync();
    }

    // Issue 2530: refresh the facade resolution after the companion build so
    // the package_config the analyzer reads is current and includes the
    // companion path dependency the deprecation barrel re-exports — a build
    // must not leave the facade resolving without it (issue #2530).
    final appRefresh = await Process.run(
      Platform.resolvedExecutable,
      const ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      appRefresh.exitCode,
      0,
      reason: 'facade pub get (refresh) failed:\n${appRefresh.stdout}',
    );

    final analyze = await Process.run(Platform.resolvedExecutable, const [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted bridges do not analyze clean against the real '
          'Flutter and zuraffa facade:\n${analyze.stdout}',
    );
  }, timeout: toolchainTimeout);

  test('the emitted companion package analyzes clean as a dev-only package', () async {
    final flutterRoot = _flutterRoot();
    if (flutterRoot == null) {
      markTestSkipped(
        'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) — '
        'the compiles-clean gate resolves package:flutter from the SDK',
      );
      return;
    }
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa_core dependency',
      );
      return;
    }

    final workspace = await Directory.systemTemp.createTemp('zcg_companion_');
    addTearDown(() {
      if (workspace.existsSync()) workspace.deleteSync(recursive: true);
    });

    final manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();
    // Issue 2079: the drivers live in the dev-only companion. This gate proves
    // the companion — with flutter_test/vm_service as its runtime backends —
    // compiles clean in a real Flutter package, so the facade's slim runtime
    // does not cost the drivers their build.
    final app = Directory('${workspace.path}/zuraffa_flutter_testing')
      ..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zuraffa_flutter_testing\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.13.0\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n'
      '  zorphy_annotation: ^3.11.6\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      '  vm_service: ^15.4.0\n'
      'dev_dependencies:\n'
      '  # Issue 2736: the in-process flutter_test backend is emitted under\n'
      '  # test/ (not the published lib/), so flutter_test is a DEV dependency\n'
      '  # — not production — keeping the manifest-check gate and pub publish\n'
      '  # happy.\n'
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  build_runner: ^2.16.1\n'
      '  zorphy: ^3.11.6\n'
      '  material_ui: ^1.14.0\n'
      '  flutter_lints: ^6.0.0\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );
    // Every emitted companion file except the pubspec (the fixture owns that:
    // it needs the zuraffa_core path override).
    for (final op in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
      manifest,
    )) {
      if (op.path == 'pubspec.yaml') continue;
      final file = File('${app.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    File('${app.path}/analysis_options.yaml').writeAsStringSync(
      File('test/self_host/fixtures/zuraffa_flutter_analysis_options.yaml')
          .readAsStringSync(),
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    Future<ProcessResult> runInApp(List<String> args) => Process.run(
      Platform.resolvedExecutable,
      args,
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );

    final get = await runInApp(const ['pub', 'get']);
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
    );
    // The companion carries the zfa_e2e_driver.zorphy.dart archetype part
    // (#1998); the zorphy build produces it before analyze.
    final build = await runInApp(const ['run', 'zorphy:zorphy_cli', 'build']);
    expect(
      build.exitCode,
      0,
      reason:
          'zorphy build failed to generate the companion\'s '
          '*.zorphy.dart parts:\n${build.stdout}\n${build.stderr}',
    );
    final analyze = await runInApp(const ['analyze', '--fatal-infos']);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted companion does not analyze clean as a dev-only '
          'package:\n${analyze.stdout}',
    );
  }, timeout: toolchainTimeout);

  // Issue #2197: the mutation-gate, mutation-secondary, mutation-ratchet and
  // deps-autoupdate workflows omitted subosito/flutter-action, so every run of
  // the gate above marked itself skipped on a machine with no Flutter SDK and
  // the mutation sweeps and dependency-bump PRs passed without ever compiling
  // the emitted bridges. These three tests are the failing-first pair for that
  // defect and its boundary.
  test('the four mutation/deps workflows install the pinned Flutter SDK before setup-dart', () {
    final root = _repoRoot();
    const pinned =
        'subosito/flutter-action@65e5822761c45b7f5db6a348c78e39e77e3ff2dc';
    const workflows = [
      '.github/workflows/mutation-gate.yaml',
      '.github/workflows/mutation-secondary.yaml',
      '.github/workflows/mutation-ratchet.yaml',
      '.github/workflows/deps-autoupdate.yml',
    ];
    for (final relative in workflows) {
      final text = File('${root.path}/$relative').readAsStringSync();

      // Primary fix: the SHA-pinned action is present, at the issue's Flutter
      // version, and installed BEFORE the Dart SDK so the `dart` every repo
      // command runs is the pinned one (the ci.yaml pattern).
      expect(
        text,
        contains(pinned),
        reason: '$relative lacks the pinned flutter-action',
      );
      expect(
        text,
        contains('flutter-version: "3.50.1"'),
        reason: '$relative lacks flutter-version 3.50.1',
      );
      final actionAt = text.indexOf(pinned);
      final dartAt = text.indexOf('uses: dart-lang/setup-dart@');
      expect(
        dartAt,
        greaterThan(actionAt),
        reason: '$relative installs the Flutter SDK after setup-dart',
      );

      // Negative control: the Dart SDK setup and dependency resolution are
      // intact — the fix added a step, it did not replace the Dart setup or
      // the pub get those jobs depend on.
      expect(
        text,
        contains('uses: dart-lang/setup-dart@'),
        reason: '$relative lost its Dart setup step',
      );
      expect(
        text,
        contains('dart pub get'),
        reason: '$relative lost its dependency resolution',
      );
    }
  });

  test('fails closed when CI=true and Flutter is missing', () async {
    if (Platform.environment['ZCG_INNER'] == '1') {
      markTestSkipped('child process of the fail-closed test');
      return;
    }
    // The real gate, in a child with the Flutter SDK scrubbed and CI=true: it
    // must FAIL (non-zero, naming the missing SDK) instead of skipping — a
    // skip here is exactly the silent-pass defect. Before the fix the gate
    // skipped, so this test goes red on the unfixed tree.
    final child = await Process.run(
      Platform.resolvedExecutable,
      [
        'test',
        'test/self_host/flutter_bridges_compiles_clean_test.dart',
        '--plain-name',
        'every emitted bridge analyzes clean',
      ],
      workingDirectory: _repoRoot().path,
      environment: _flutterlessEnv(ci: 'true'),
    );
    expect(
      child.exitCode,
      isNot(0),
      reason:
          'CI=true with no Flutter SDK must fail closed, not skip; '
          'stdout:\n${child.stdout}\nstderr:\n${child.stderr}',
    );
    final output = '${child.stdout}${child.stderr}';
    expect(
      output,
      contains('Flutter SDK not found'),
      reason:
          'the fail-closed reason must name the missing SDK; '
          'stdout:\n${child.stdout}\nstderr:\n${child.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('still skips (not fails) when not CI and Flutter is missing', () async {
    if (Platform.environment['ZCG_INNER'] == '1') {
      markTestSkipped('child process of the negative-control test');
      return;
    }
    // Negative control for the fail-closed change: outside CI the gate keeps
    // its unchanged behavior — a skip, not a failure — so local/offline runs
    // are not broken by the #2197 fix. Passes before and after it.
    final child = await Process.run(
      Platform.resolvedExecutable,
      [
        'test',
        'test/self_host/flutter_bridges_compiles_clean_test.dart',
        '--plain-name',
        'every emitted bridge analyzes clean',
      ],
      workingDirectory: _repoRoot().path,
      environment: _flutterlessEnv(ci: null),
    );
    expect(
      child.exitCode,
      0,
      reason:
          'outside CI a missing Flutter SDK must still skip, not fail; '
          'stdout:\n${child.stdout}\nstderr:\n${child.stderr}',
    );
    expect(
      '${child.stdout}${child.stderr}',
      contains('Flutter SDK not found'),
      reason: 'the skip reason must still name the missing SDK',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// The Flutter SDK root, from `FLUTTER_ROOT` or the `flutter` on `PATH`, or
/// `null` when this host has no Flutter SDK.
Directory? _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    final directory = Directory(fromEnv);
    if (directory.existsSync()) return directory;
  }
  for (final entry in (Platform.environment['PATH'] ?? '').split(':')) {
    if (entry.isEmpty) continue;
    final flutter = File('$entry/flutter');
    if (!flutter.existsSync()) continue;
    // `<root>/bin/flutter`, possibly reached through a symlink.
    final root = Directory(flutter.resolveSymbolicLinksSync()).parent.parent;
    if (File('${root.path}/packages/flutter/pubspec.yaml').existsSync()) {
      return root;
    }
  }
  return null;
}

/// The repository root, found by walking up from the cwd to the nearest
/// directory holding `.github/workflows` — the same resolution
/// `test/release/workflow_cron_test.dart` uses, so the contract test does not
/// depend on the cwd.
Directory _repoRoot() {
  var directory = Directory.current;
  while (!Directory('${directory.path}/.github/workflows').existsSync()) {
    if (directory.parent.path == directory.path) {
      fail('no .github/workflows above ${Directory.current.path}');
    }
    directory = directory.parent;
  }
  return directory;
}

/// A child environment with the Flutter SDK removed — `FLUTTER_ROOT` unset and
/// every `PATH` entry that carries a `flutter` executable dropped — so the
/// gate under test sees "Flutter missing". The rest of `PATH` (and the normal
/// toolchain) is kept so the child runner behaves normally; the child is
/// launched by absolute path, so it does not need the real `dart` on `PATH`
/// either. `ci` sets `CI` to the given value, or removes it when null.
/// `ZCG_INNER` marks the child so the fail-closed/negative-control tests do
/// not re-enter themselves.
Map<String, String> _flutterlessEnv({required String? ci}) {
  final env = Map<String, String>.of(Platform.environment);
  // Process.run MERGES the given environment over the parent's, so removing a
  // key does NOT remove it — the parent's value survives. Override instead:
  // an empty FLUTTER_ROOT is treated as unset by the gate (`isNotEmpty` check)
  // and an empty CI is not 'true', which is what makes the child see "Flutter
  // missing" and "not CI" respectively. The PATH scrub below overrides too.
  env['FLUTTER_ROOT'] = '';
  env['PATH'] = (Platform.environment['PATH'] ?? '')
      .split(':')
      .where((entry) => entry.isEmpty || !File('$entry/flutter').existsSync())
      .join(':');
  env['CI'] = ci ?? '';
  env['ZCG_INNER'] = '1';
  return env;
}
