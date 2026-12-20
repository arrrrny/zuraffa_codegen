import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the `package:zuraffa` Layer 3 emitter
/// (AGENTS.md rule 4 / arrrrny/zuraffa_codegen#99).
///
/// The emitter test asserts substrings and YAML keys — syntax and data, never
/// semantics. This gate writes the emitter's real output into a temp package,
/// resolves the emitted dependency set (`zuraffa_core` plus the runtime-only
/// adapters the manifest's capabilities select), runs the real analyzer over
/// it, and runs the package's own `dart test`, so an emitted `unused_field` /
/// `unused_import` (the `_ctx` warning #99 reported), a type error, an emitted
/// pubspec that does not resolve, or a smoke probe with a wrong expected value
/// fails the suite instead of shipping into a consumer's
/// `build_to: source` tree.
///
/// It runs for the full capability set **and** for a narrowed one: the smoke
/// test and the pubspec are capability-aware now, and a facade emitted from a
/// one-capability manifest must still compile and pass its own tests.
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
  // Each test runs a nested toolchain: `pub get`, the analyzer and the emitted
  // package's own test suite. That is ~17s on an idle host and well over the
  // 30s default under a loaded full-suite run, where it was observed timing
  // out. The budget is declared here; no assertion is relaxed.
  const toolchainTimeout = Timeout(Duration(minutes: 5));

  group('the emitted zuraffa package analyzes clean', () {
    test('for the full capability set', () async {
      final coreRoot = _zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved zuraffa_core '
          'dependency',
        );
        return;
      }
      final manifest = ManifestReader(
        coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
      ).read();
      await _expectAnalyzesClean(manifest, coreRoot);
    }, timeout: toolchainTimeout);

    test('for a narrowed capability set', () async {
      final coreRoot = _zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved zuraffa_core '
          'dependency',
        );
        return;
      }
      final full = ManifestReader(
        coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
      ).read();
      // The hand-built shape any caller can produce: the same kernel pins,
      // one declared capability. Before the capability axis reached the smoke
      // test and the pubspec, this emitted a facade whose own `dart test` did
      // not compile.
      final narrowed = Manifest(
        coreVersion: full.coreVersion,
        publicSurface: full.publicSurface,
        capabilities: const [CapabilityDescriptor(name: 'session')],
        bridges: const [],
        runtimeDependencies: full.runtimeDependencies,
        zorphyAnnotationConstraint: full.zorphyAnnotationConstraint,
      );
      await _expectAnalyzesClean(narrowed, coreRoot);
    }, timeout: toolchainTimeout);

    test('for a persistence selection without sqlite', () async {
      final coreRoot = _zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved zuraffa_core '
          'dependency',
        );
        return;
      }
      final manifest = ManifestReader(
        coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
      ).read();
      // The externalized-sqlite shape (arrrrny/zuraffa_storage#8): no sqlite
      // store adapter, no SqliteDurableStorage, no sqlite3 dependency, and a
      // bootstrap whose Sqlite arm refuses instead of naming a missing class.
      await _expectAnalyzesClean(
        manifest,
        coreRoot,
        persistenceMechanisms: const <PersistenceMechanism>[
          PersistenceMechanism.inMemory,
          PersistenceMechanism.fileWal,
        ],
      );
    }, timeout: toolchainTimeout);
  });
}

/// The analyzer settings the emitted facade must stay clean under
/// (arrrrny/zuraffa_codegen#1225): the strict language modes plus the two
/// lints that caught raw `ZorphyEntityBase` bounds and discarded futures.
const String _strictAnalysisOptions = '''
analyzer:
  language:
    strict-inference: true
    strict-raw-types: true
linter:
  rules:
    - close_sinks
    - discarded_futures
''';

/// Emits [manifest] into a temp package, resolves it, then asserts the real
/// analyzer reports it clean and the package passes its own `dart test`.
Future<void> _expectAnalyzesClean(
  Manifest manifest,
  Directory coreRoot, {
  List<PersistenceMechanism> persistenceMechanisms =
      PersistenceMechanism.values,
}) async {
  final temp = await Directory.systemTemp.createTemp('zcg_zuraffa_compiles_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  for (final op in ZuraffaPackageEmitter().emit(
    manifest,
    persistenceMechanisms: persistenceMechanisms,
  )) {
    final file = File('${temp.path}/${op.path}');
    await file.parent.create(recursive: true);
    await file.writeAsString(op.content!);
  }
  _overrideCore(temp, coreRoot);
  File('${temp.path}/analysis_options.yaml')
      .writeAsStringSync(_strictAnalysisOptions);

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
    '--fatal-infos',
  ], workingDirectory: temp.path);
  expect(
    analyze.exitCode,
    0,
    reason: 'emitted output does not analyze clean:\n${analyze.stdout}',
  );

  final test = await Process.run(Platform.resolvedExecutable, [
    'test',
  ], workingDirectory: temp.path);
  expect(
    test.exitCode,
    0,
    reason:
        'the emitted package fails its own tests:\n'
        '${test.stdout}\n${test.stderr}',
  );
}

/// Appends a `dependency_overrides` block resolving `zuraffa_core` to
/// [coreRoot] and `zorphy_annotation` to the annotation this checkout locks.
///
/// Pinning only the kernel is not enough: the emitted pubspec leaves the
/// annotation as a caret, so a newer annotation resolves against a kernel
/// generated for the older one and the kernel's own generated parts stop
/// compiling — an opaque failure inside `zuraffa_core`, not a defect in the
/// emitted package this gate is measuring.
void _overrideCore(Directory temp, Directory coreRoot) {
  final annotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (annotationRoot == null) {
    fail(
      'zorphy_annotation not resolvable from package_config.json — the gate '
      'must compile the kernel against the annotation this checkout locks, '
      'not against whatever the cache happens to hold',
    );
  }
  final pubspec = File('${temp.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  zorphy_annotation:\n'
    '    path: ${annotationRoot.path}\n',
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
