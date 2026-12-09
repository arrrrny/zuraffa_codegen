import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// The Layer 3 dependency + non-empty gate (issue #128).
///
/// The `zfa self-host emit` façade was a re-export shim: nine empty
/// `Zfa*Adapter {}` classes and a pubspec that declared `crypto`, `get_it`,
/// `hive_ce`, `sqlite3`, `uuid` while no emitted file imported any of them.
/// These two tests pin the falsifiable contract from the issue:
///
/// - **every** dependency declared in the emitted `pubspec.yaml` is imported
///   (`package:<dep>/…`) by at least one emitted Dart file;
/// - **no** emitted Dart file is an empty class (`class X {}`).
///
/// Both are pure functions of the emitter output, so they are byte-deterministic
/// and need no toolchain.
void main() {
  const fullManifest = Manifest(
    coreVersion: '8.0.0-dev.5',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [
      CapabilityDescriptor(name: 'clock'),
      CapabilityDescriptor(name: 'crypto_hash'),
      CapabilityDescriptor(name: 'i18n'),
      CapabilityDescriptor(name: 'random_id'),
      CapabilityDescriptor(name: 'session'),
    ],
    bridges: [],
  );

  /// Manifests spanning the capability axis: the full set, each external
  /// adapter's own capability alone, and none. A narrowed manifest used to keep
  /// declaring `crypto` / `uuid` although no emitted file imported them
  /// (arrrrny/zuraffa_codegen#243), and this gate emitted only the full set, so
  /// it stayed green.
  const manifests = <String, Manifest>{
    'full': fullManifest,
    'clock-only': Manifest(
      coreVersion: '8.0.0-dev.5',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: [CapabilityDescriptor(name: 'clock')],
      bridges: [],
    ),
    'crypto-hash-only': Manifest(
      coreVersion: '8.0.0-dev.5',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: [CapabilityDescriptor(name: 'crypto_hash')],
      bridges: [],
    ),
    'random-id-only': Manifest(
      coreVersion: '8.0.0-dev.5',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: [CapabilityDescriptor(name: 'random_id')],
      bridges: [],
    ),
    'session-only': Manifest(
      coreVersion: '8.0.0-dev.5',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: [CapabilityDescriptor(name: 'session')],
      bridges: [],
    ),
    'no capabilities': Manifest(
      coreVersion: '8.0.0-dev.5',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: [],
      bridges: [],
    ),
  };

  Map<String, String> emitMap(Manifest manifest) => {
    for (final op in ZuraffaPackageEmitter().emit(manifest))
      op.path: op.content!,
  };

  test('every pubspec dependency is imported by an emitted Dart file', () {
    for (final entry in manifests.entries) {
      final files = emitMap(entry.value);
      final pubspec = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final deps = (pubspec['dependencies'] as YamlMap).keys
          .cast<String>()
          .toList();
      final dartSources = files.entries
          .where((e) => e.key.endsWith('.dart'))
          .map((e) => e.value)
          .join('\n');

      expect(
        deps,
        isNotEmpty,
        reason: 'the facade must declare dependencies (${entry.key})',
      );
      for (final dep in deps) {
        expect(
          dartSources.contains('package:$dep/'),
          isTrue,
          reason:
              'dependency "$dep" is declared in pubspec.yaml but no emitted '
              'file imports package:$dep/ on the ${entry.key} manifest — the '
              'dependency gate (#128) fails',
        );
      }
    }

    // The other direction on the narrowest manifests: an adapter is declared
    // only when its own capability is.
    for (final name in ['session-only', 'no capabilities']) {
      final pubspec =
          loadYaml(emitMap(manifests[name]!)['pubspec.yaml']!) as YamlMap;
      final deps = (pubspec['dependencies'] as YamlMap).keys;
      expect(deps, isNot(contains('crypto')), reason: name);
      expect(deps, isNot(contains('uuid')), reason: name);
    }
  });

  test('no emitted Dart file is an empty class', () {
    final files = emitMap(fullManifest);
    // Assumption: this regex is a heuristic for the stubbed-adapter shape
    // `class X {}` the façade shipped before #128. It also matches a legitimate
    // empty-bodied `class Foo extends Bar {}`, which the current emitter never
    // produces — fine for today's output; revisit if a real empty subclass is
    // ever emitted.
    final emptyClass = RegExp(r'class\s+\w+[^{}]*\{\s*\}');
    files.forEach((path, content) {
      if (!path.endsWith('.dart')) return;
      expect(
        emptyClass.hasMatch(content),
        isFalse,
        reason: '$path contains an empty class body — a stubbed adapter (#128)',
      );
    });
  });
}
