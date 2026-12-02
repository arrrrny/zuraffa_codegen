import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/layer3_manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Compiles-clean gate for the `package:zuraffa` Layer 3 emitter
/// (AGENTS.md rule 4 / arrrrny/zuraffa_codegen#99).
///
/// The emitter test asserts substrings and YAML keys — syntax and data, never
/// semantics. This gate writes the emitter's real output into a temp package,
/// resolves the emitted dependency set (`zuraffa_core` plus the runtime-only
/// adapters) from the shared pub cache via `path:` overrides, and runs the real
/// analyzer over it, so an emitted `unused_field` / `unused_import` (the `_ctx`
/// warning #99 reported), a type error, or an emitted pubspec that does not
/// resolve fails the suite instead of shipping into a consumer's
/// `build_to: source` tree.
void main() {
  test('the emitted zuraffa package analyzes clean', () async {
    final coreRoot = _zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa_core dependency',
      );
      return;
    }

    final manifest = Layer3ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();

    final temp = await Directory.systemTemp.createTemp('zcg_zuraffa_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${temp.path}/${op.path}');
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }

    // Resolve the EMITTED pubspec (not a minimal hand-written one): the emitted
    // dependency set is the #99 subject, so the gate must prove it resolves. The
    // hosted constraints stay as emitted; `path:` overrides point each resolved
    // package at the shared pub cache so `dart pub get` is offline and
    // deterministic. A runtime dep the cache cannot supply leaves the gate
    // skipped (resolved packages are a precondition, not the behavior under
    // test — the YAML/substring tests pin the dep set itself).
    final overrides = <String, Directory>{
      'zuraffa_core': coreRoot,
    };
    for (final name in manifest.runtimeDependencies.keys) {
      final root = _hostedPackageRoot(name);
      if (root == null) {
        markTestSkipped(
          '$name package root not resolvable from the pub cache — '
          'the compiles-clean gate needs the emitted runtime deps resolved',
        );
        return;
      }
      overrides[name] = root;
    }
    final emitted = File('${temp.path}/pubspec.yaml').readAsStringSync();
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      '$emitted'
      'dependency_overrides:\n'
      '${overrides.entries.map((e) => '  ${e.key}:\n'
          '    path: ${e.value.path}\n').join()}',
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = await Process.run(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = await Process.run(Platform.resolvedExecutable, [
      'analyze',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not analyze clean:\n${analyze.stdout}',
    );
  });
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _zuraffaCorePackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      var path = uri;
      if (path.startsWith('file://')) path = path.substring('file://'.length);
      final dir = Directory(path);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}

/// Resolves a hosted package's root from the shared pub cache
/// (`$PUB_CACHE`, else `~/.pub-cache`), or `null` when it cannot be found.
///
/// Only the highest versioned directory of `hosted/pub.dev/<name>-<version>` is
/// considered — `path:` overrides do not constrain the version, so the highest
/// cached one is what `dart pub get` resolves against.
Directory? _hostedPackageRoot(String name) {
  final cache = Platform.environment['PUB_CACHE'] ?? _defaultPubCache;
  if (cache == null) return null;
  final hosted = Directory(p.join(cache, 'hosted', 'pub.dev'));
  if (!hosted.existsSync()) return null;
  Directory? best;
  var bestVersion = <int>[];
  for (final entry in hosted.listSync()) {
    if (entry is! Directory) continue;
    final base = p.basename(entry.path);
    if (!base.startsWith('$name-')) continue;
    final version = _parseVersion(base.substring(name.length + 1));
    if (version == null) continue;
    if (_compareVersion(version, bestVersion) > 0) {
      bestVersion = version;
      best = entry;
    }
  }
  return best;
}

/// The default pub cache location when `$PUB_CACHE` is unset.
String? get _defaultPubCache {
  final home = Platform.environment['HOME'];
  return home == null ? null : p.join(home, '.pub-cache');
}

/// Parses a dotted numeric version (e.g. `8.3.0`) into its integer parts, or
/// `null` when a part is not numeric (a prerelease suffix disqualifies it).
List<int>? _parseVersion(String text) {
  final parts = text.split('.');
  if (parts.isEmpty) return null;
  final out = <int>[];
  for (final part in parts) {
    final value = int.tryParse(part);
    if (value == null) return null;
    out.add(value);
  }
  return out;
}

/// Compares two version part lists lexicographically, shorter-is-smaller on a
/// tie (e.g. `8.3` < `8.3.0`).
int _compareVersion(List<int> a, List<int> b) {
  final len = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    if (a[i] != b[i]) return a[i] - b[i];
  }
  return a.length - b.length;
}
