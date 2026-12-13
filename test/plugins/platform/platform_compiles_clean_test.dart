import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';

/// Compiles-clean gate for the platform emitter (AGENTS.md rule 15 / #589).
///
/// The per-plugin suite asserts substrings and golden bytes — what the emitter
/// *says*, never that a consumer can resolve it. This gate writes the emitted
/// `<Pkg>Platform` / `<Pkg>Port` interfaces into a real package and runs
/// `dart analyze --fatal-infos` over it.
///
/// **Scope.** Only the pure-Dart interfaces library is analyzed. The
/// `MethodChannel<Pkg>Platform` stub imports `package:flutter/services.dart`,
/// which cannot resolve in this pure-Dart package (no Flutter SDK dependency) —
/// the same exclusion the router emitter has in `compiles_clean_test.dart`. Its
/// bytes are pinned by the plugin suite's golden instead.
void main() {
  test('platform/port interfaces emit compilable Dart', () async {
    final temp = Directory.systemTemp.createTempSync('zcg_platform_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final app = Directory('${temp.path}/app')..createSync();
    final lib = Directory('${app.path}/lib')..createSync(recursive: true);
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_platform_compiles\n'
      'environment:\n'
      '  sdk: ^3.14.0\n',
    );

    final generation = GenerationContext.create(
      fileSystem: InMemoryFileSystem(),
    );
    final plan = await PlatformPlugin(
      platform: const PlatformSpec(name: 'Share'),
    ).plan(generation);
    final interfaces = plan.operations.first;
    File('${lib.path}/share_platform.dart')
        .writeAsStringSync(interfaces.content!);

    final get = Process.runSync(Platform.resolvedExecutable, [
      'pub',
      'get',
    ], workingDirectory: app.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}
