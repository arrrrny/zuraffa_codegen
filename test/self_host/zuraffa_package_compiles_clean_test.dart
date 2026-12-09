import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Compiles-clean gate for the `package:zuraffa` Layer 3 emitter
/// (AGENTS.md rule 4 / arrrrny/zuraffa_codegen#99).
///
/// The emitter test asserts substrings and YAML keys — syntax and data, never
/// semantics. This gate writes the emitter's real output into a temp package,
/// resolves the emitted dependency set (`zuraffa_core` plus the runtime-only
/// adapters), and runs the real analyzer over it, so an emitted
/// `unused_field` / `unused_import` (the `_ctx` warning #99 reported), a type
/// error, or an emitted pubspec that does not resolve fails the suite instead
/// of shipping into a consumer's `build_to: source` tree.
///
/// The full-capability manifest alone was not enough: it hid two defects a
/// narrowed manifest exposes (`arrrrny/zuraffa_codegen#243`) — a
/// `test/smoke_test.dart` naming a provider the facade does not export, and a
/// pubspec declaring `crypto` / `uuid` that nothing imports. The narrowed run
/// below is the gate that catches them, because `dart analyze` compiles the
/// emitted package's own tests too.
///
/// `zuraffa_core` is resolved to the copy this generator itself resolved — the
/// kernel the manifest was read from — through a `dependency_overrides` entry
/// written into the temp package. Every other dependency resolves from pub.dev
/// exactly as a consumer receives it. The override is what keeps the gate
/// honest across the release boundary: the facade consumes
/// `package:zuraffa_core/durable.dart`, and until the core line carrying that
/// barrel is published, hosted resolution would measure the emitted code
/// against an older kernel that cannot compile it, whatever the pin says.
void main() {
  test('the emitted zuraffa package analyzes clean', () async {
    final resolved = _resolvedCore();
    if (resolved == null) return;
    await _analyzeEmitted(resolved.manifest, resolved.coreRoot);
  });

  test('the emitted zuraffa package for a narrowed manifest analyzes '
      'clean', () async {
    final resolved = _resolvedCore();
    if (resolved == null) return;
    final full = resolved.manifest;
    // The one capability a manifest can narrow to that imports no runtime
    // package: `session` emits two providers of its own and nothing from
    // pub.dev beyond `zuraffa_core`.
    final narrowed = Manifest(
      coreVersion: full.coreVersion,
      publicSurface: full.publicSurface,
      capabilities: const [CapabilityDescriptor(name: 'session')],
      bridges: full.bridges,
      runtimeDependencies: full.runtimeDependencies,
      zorphyAnnotationConstraint: full.zorphyAnnotationConstraint,
    );
    await _analyzeEmitted(narrowed, resolved.coreRoot);
  });
}

/// Emits [manifest] into a temp package, resolves it and runs `dart analyze`
/// over it, asserting both steps succeed.
Future<void> _analyzeEmitted(Manifest manifest, Directory coreRoot) async {
  final temp = await Directory.systemTemp.createTemp('zcg_zuraffa_compiles_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  for (final op in ZuraffaPackageEmitter().emit(manifest)) {
    final file = File('${temp.path}/${op.path}');
    await file.parent.create(recursive: true);
    await file.writeAsString(op.content!);
  }
  _overrideCore(temp, coreRoot);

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
}

/// Reads the manifest from the resolved `zuraffa_core`, or reports the gate as
/// skipped and returns `null` when that package cannot be located.
({Manifest manifest, Directory coreRoot})? _resolvedCore() {
  final coreRoot = _zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json — '
      'the compiles-clean gate needs the resolved zuraffa_core dependency',
    );
    return null;
  }
  final manifest = ManifestReader(
    coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
  ).read();
  return (manifest: manifest, coreRoot: coreRoot);
}

/// Appends a `dependency_overrides` block resolving `zuraffa_core` to
/// [coreRoot] in the temp package's emitted pubspec.
void _overrideCore(Directory temp, Directory coreRoot) {
  final pubspec = File('${temp.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n',
  );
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
