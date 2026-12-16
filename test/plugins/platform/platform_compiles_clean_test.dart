import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';

/// Compiles-clean gate for the platform emitter (AGENTS.md rule 15 / #589,
/// extended to the Flutter stub in #769).
///
/// The per-plugin suite asserts substrings and golden bytes — what the emitter
/// *says*, never that a consumer can resolve it. This gate writes the emitted
/// `<Pkg>Platform` / `<Pkg>Port` interfaces into a real package and runs
/// `dart analyze --fatal-infos` over it; the `MethodChannel<Pkg>Platform` stub
/// (which imports `package:flutter/services.dart`) is analyzed in a Flutter
/// workspace when this host has the SDK.
void main() {
  Future<List<FileOperation>> plan() async {
    final generation = GenerationContext.create(
      fileSystem: InMemoryFileSystem(),
    );
    return (await PlatformPlugin(platform: const PlatformSpec(name: 'Share'))
            .plan(generation))
        .operations;
  }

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

    final interfaces = (await plan()).first;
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

  test('the MethodChannel stub emits compilable Flutter Dart', () async {
    final flutterRoot = _flutterRoot();
    if (flutterRoot == null) {
      markTestSkipped(
        'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) — '
        'the MethodChannel stub names package:flutter/services.dart',
      );
      return;
    }
    final temp = Directory.systemTemp.createTempSync(
      'zcg_platform_flutter_compiles_',
    );
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final app = Directory('${temp.path}/app')..createSync();
    final lib = Directory('${app.path}/lib')..createSync(recursive: true);
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_platform_flutter_compiles\n'
      'environment:\n'
      '  sdk: ^3.14.0\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n',
    );

    final operations = await plan();
    for (final operation in operations) {
      File('${lib.path}/${operation.path.split('/').last}')
          .writeAsStringSync(operation.content!);
    }

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'the emitted Flutter stub does not compile:\n${analyze.stdout}',
    );
  });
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
    final root = Directory(flutter.resolveSymbolicLinksSync()).parent.parent;
    if (File('${root.path}/packages/flutter/pubspec.yaml').existsSync()) {
      return root;
    }
  }
  return null;
}
