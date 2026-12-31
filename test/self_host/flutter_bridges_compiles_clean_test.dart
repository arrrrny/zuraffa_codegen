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
      '  zorphy_annotation: ^3.11.6\n'
      '  zuraffa:\n'
      '    path: ../zuraffa\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  # Issue 2079: the facade keeps flutter_test as a dev dependency for '
      'its own bridge suites; the E2E drivers live in the dev-only '
      'zuraffa_flutter_testing companion, not in the facade runtime.\n'
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  # Issue #1940: the emitted bridge suites import the current Material\n'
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
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  vm_service: ^15.4.0\n'
      'dev_dependencies:\n'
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
      '  flutter_test:\n'
      '    sdk: flutter\n'
      '  vm_service: ^15.4.0\n'
      'dev_dependencies:\n'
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
