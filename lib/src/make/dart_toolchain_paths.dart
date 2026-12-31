/// Locates the Dart toolchain roots the type resolver reads from a host.
///
/// The SDK an analyzer context needs, the pub cache and the Flutter checkout
/// are discovered the same way everywhere: an explicit value first, then the
/// running executable, then the environment. Keeping that discovery here, out
/// of the resolver, is what makes it assertable without a consumer package
/// fixture.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// The SDK, pub-cache and Flutter roots a host exposes.
final class DartToolchainPaths {
  /// Creates a locator reading [environment], the process environment by
  /// default, and [executable], the running executable by default.
  ///
  /// [executable] exists so a test can drive the discovery the way a compiled
  /// binary does — a process whose running executable is not named `dart` and
  /// which resolves its SDK through `PATH`. The default leaves production
  /// resolution untouched.
  DartToolchainPaths({Map<String, String>? environment, String? executable})
    : _environment = environment ?? Platform.environment,
      _executable = executable ?? Platform.resolvedExecutable;

  final Map<String, String> _environment;
  final String _executable;

  /// The pub cache root pub itself would use, or `null` when no home
  /// directory is known.
  String? get pubCacheRoot {
    final configured = _environment['PUB_CACHE'];
    if (configured != null && configured.isNotEmpty) {
      return p.normalize(p.absolute(configured));
    }
    final home = _environment['HOME'] ?? _environment['USERPROFILE'];
    if (home == null || home.isEmpty) return null;
    return p.normalize(
      Platform.isWindows
          ? p.join(home, 'AppData', 'Local', 'Pub', 'Cache')
          : p.join(home, '.pub-cache'),
    );
  }

  /// The Flutter checkout root, when this host has one: `FLUTTER_ROOT`, else
  /// the checkout [sdkPath] is installed in (`<flutter>/bin/cache/dart-sdk`).
  String? flutterRoot(String? sdkPath) {
    final configured = _environment['FLUTTER_ROOT'];
    if (configured != null && configured.isNotEmpty) {
      return p.normalize(p.absolute(configured));
    }
    if (sdkPath == null) return null;
    final candidate = p.normalize(p.join(sdkPath, '..', '..', '..'));
    return File(p.join(candidate, 'packages', 'flutter', 'pubspec.yaml'))
            .existsSync()
        ? candidate
        : null;
  }

  /// The Dart SDK root the analyzer reads, or `null` to let it decide.
  ///
  /// [explicit] is the resolver's own `sdkPath` option: when it is set it is
  /// the answer, and the rest of the discovery never runs.
  String? resolveSdkPath(String? explicit) {
    if (explicit != null && explicit.isNotEmpty) {
      return p.normalize(p.absolute(explicit));
    }
    final executable = resolvedIfExists(_executable);
    if (executable != null &&
        p.basenameWithoutExtension(executable) == 'dart') {
      final candidate = p.dirname(p.dirname(executable));
      if (isDartSdk(candidate)) return candidate;
    }
    final flutterRoot = _environment['FLUTTER_ROOT'];
    if (flutterRoot != null && flutterRoot.isNotEmpty) {
      final candidate = p.join(flutterRoot, 'bin', 'cache', 'dart-sdk');
      if (isDartSdk(candidate)) return candidate;
    }
    final pathVariable = _environment['PATH'] ?? '';
    for (final dir in pathVariable.split(Platform.isWindows ? ';' : ':')) {
      if (dir.isEmpty) continue;
      final dart =
          resolvedIfExists(
            p.join(dir, Platform.isWindows ? 'dart.exe' : 'dart'),
          ) ??
          (Platform.isWindows
              ? resolvedIfExists(p.join(dir, 'dart.bat'))
              : null);
      if (dart == null) continue;
      final candidate = p.dirname(p.dirname(dart));
      if (isDartSdk(candidate)) return candidate;
      // `<flutter>/bin/dart` (or `dart.bat`) is a shell wrapper, not an SDK
      // root: the SDK it launches lives one level down.
      final bundled = p.join(candidate, 'bin', 'cache', 'dart-sdk');
      if (isDartSdk(bundled)) return bundled;
    }
    return null;
  }

  /// [path] with its symbolic links resolved, or `null` when it is missing.
  static String? resolvedIfExists(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      return file.resolveSymbolicLinksSync();
    } on FileSystemException {
      return path;
    }
  }

  /// Whether [path] is a Dart SDK root.
  static bool isDartSdk(String path) =>
      File(p.join(path, 'lib', 'libraries.json')).existsSync() ||
      File(p.join(path, 'lib', '_internal', 'allowed_experiments.json'))
          .existsSync();
}
