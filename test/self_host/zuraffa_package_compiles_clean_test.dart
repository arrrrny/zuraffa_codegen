import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/package_manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Compiles-clean gate for the `package:zuraffa` Layer 3 emitter
/// (AGENTS.md rule 4 / arrrrny/zuraffa_codegen#99).
///
/// The emitter test asserts substrings and YAML keys — syntax and data, never
/// semantics. This gate writes the emitter's real output into a temp package,
/// resolves the emitted dependency set (`zuraffa_core` plus the runtime-only
/// adapters) normally from pub.dev — no `dependency_overrides` — and runs the
/// real analyzer over it, so an emitted `unused_field` / `unused_import` (the
/// `_ctx` warning #99 reported), a type error, or an emitted pubspec that does
/// not resolve fails the suite instead of shipping into a consumer's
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

    final manifest = ZfaPackageManifestReader(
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

    // Resolve the EMITTED pubspec exactly as a consumer receives it: no
    // `dependency_overrides`, no path sources — every dependency must resolve
    // from pub.dev. The bootstrapping-era path overrides are retired.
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
