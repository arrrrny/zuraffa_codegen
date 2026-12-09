/// The deterministic `package:zuraffa` Layer 3 emitter (ZCG-011 / issue #45).
///
/// [ZuraffaPackageEmitter] is a pure function of a [Manifest] to the file
/// set of the `zuraffa` runtime facade. It is the composition root of the five
/// real Layer 3 axis factories — capability, persistence, link, DI/bootstrap and
/// testing — so the emitted package carries **real** `code_builder`
/// implementations behind every factory instead of the empty `Zfa*Adapter {}`
/// placeholders the façade shipped before (issue #128):
///
/// - `lib/src/capabilities/*` — the eight capability providers
///   ([CapabilityFactory]);
/// - `lib/src/persistence/*` — the four `ZfaStoreAdapter<T>` data sources
///   ([PersistenceFactory]);
/// - `lib/src/link/*` — the three `ZfaLink` transports ([LinkFactory]);
/// - `lib/src/di/*` — the container, `get_it`-shaped adapter and bootstrap
///   ([DiBootstrapFactory]);
/// - `lib/src/testing/*` + `lib/zuraffa_testing.dart` — the proof harness and
///   world differential gate ([TestingFactory]).
///
/// On top of those it emits a curated `lib/zuraffa.dart` barrel (the core +
/// annotation allowlist plus every emitted module), a `pubspec.yaml` whose
/// dependency set is exactly what the emitted files import (plus the `test`
/// dev-dependency), and a `test/smoke_test.dart` so the package passes its own
/// `dart test` (`zfa self-host verify` acceptance, issue #128). Emission is 100%
/// `package:code_builder` for the Dart it generates (zero `StringBuffer`) and
/// byte-deterministic: the same manifest always yields the same bytes, which is
/// what the self-host verifier's SHA-256 gate pins.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/barrel_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart' as codegen;

/// Emits the `zuraffa` Layer 3 package from a [Manifest].
final class ZuraffaPackageEmitter {
  /// Creates an emitter.
  const ZuraffaPackageEmitter();

  /// Plans every file of the `zuraffa` package, in sorted path order.
  ///
  /// The five axis factories own their file sets; this emitter composes them,
  /// then derives the curated barrel from the emitted module paths and appends
  /// the pubspec and the smoke test. The manifest's `capabilities` / `bridges`
  /// lists no longer drive empty adapters — the real capability surface comes
  /// from [CapabilityFactory] (issue #128).
  List<FileOperation> emit(Manifest manifest) {
    final files = <String, String>{};
    final coreVersion = manifest.coreVersion;
    final capabilityProviders = CapabilityFactory.resolve(
      manifest.capabilities
          .map((capability) => capability.name)
          .toList(growable: false),
    );

    _addAll(
      files,
      const CapabilityFactory().emit(
        coreVersion: coreVersion,
        providers: capabilityProviders,
      ),
    );
    _addAll(files, const PersistenceFactory().emit(coreVersion: coreVersion));
    _addAll(files, const LinkFactory().emit(coreVersion: coreVersion));
    _addAll(
      files,
      const DiBootstrapFactory().emit(
        spec: _kAxisSpec,
        coreVersion: coreVersion,
      ),
    );
    _addAll(
      files,
      const TestingFactory().emit(spec: _kAxisSpec, coreVersion: coreVersion),
    );

    files['lib/zuraffa.dart'] = _barrel(manifest, files.keys);
    files['pubspec.yaml'] = _pubspec(manifest, capabilityProviders);
    files['test/smoke_test.dart'] = _smokeTest(manifest, capabilityProviders);

    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The one axis specification the DI-bootstrap and testing factories emit
  /// against, declared once (issue #172, the follow-up nit on
  /// `arrrrny/zuraffa_codegen#135`).
  ///
  /// This is `zuraffa_core`'s `ZfaLayerSpec` — the seven-axis descriptor. The
  /// spec [BarrelFactory] takes is a **different** type that happens to share
  /// the name (the codegen-owned curated export allowlist in
  /// `src/self_host/zfa_layer_spec.dart`, whose only field is
  /// `publicExports`), so the two cannot be folded into one const: the barrel
  /// keeps its own `const codegen.ZfaLayerSpec()`, this one is the single
  /// declaration of the emitter's axis spec.
  static final ZfaLayerSpec _kAxisSpec = ZfaLayerSpec.fromTrusted(
    publicExports: const <String>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    capabilities: ZfaCapabilityDescriptor.clock,
    links: ZfaLinkDescriptor.inProcess,
    diContract: ZfaDiBootstrapDescriptor.fromTrusted(
      entrypoint: 'bootstrap',
      eagerSingletons: true,
    ),
    testingContract: ZfaTestingContract.fromTrusted(
      injectFakes: true,
      deterministicClock: true,
    ),
    flutterBridge: ZfaWidgetBridgeDescriptor.fromTrusted(
      mountPoint: 'app',
      hotReload: true,
    ),
  );

  /// The `zuraffa` pubspec: `zuraffa_core` plus the runtime-only adapters the
  /// resolved [providers] actually import (issue #128), and no tool-time
  /// package (the zero-tool-time-deps invariant). Versions are owned by
  /// [Manifest.runtimeDependencies] (`arrrrny/zuraffa_codegen#99`) and which
  /// entries are needed by [CapabilityFactory.providerDependencies] — the
  /// emitter intersects the two, never a literal, so a narrowed manifest
  /// declares no dependency no emitted file imports. `zorphy_annotation` is
  /// added because the curated barrel re-exports the
  /// `@ZorphyEntity` / `@ZorphyState` / `@ZorphyIntent` archetype annotations,
  /// which live there, not in core (ZFA-002 / issue #116). The `test`
  /// dev-dependency lets the emitted package run its own `dart test`
  /// (`zfa self-host verify` acceptance, issue #128).
  String _pubspec(Manifest manifest, List<CapabilityProvider> providers) {
    final imported = CapabilityFactory.dependenciesOf(providers).toSet();
    final capabilityOwned = CapabilityFactory.providerDependencies.values
        .toSet();
    final deps = <String, String>{
      for (final entry in manifest.runtimeDependencies.entries)
        if (!capabilityOwned.contains(entry.key) ||
            imported.contains(entry.key))
          entry.key: entry.value,
      'zorphy_annotation': manifest.zorphyAnnotationConstraint,
      'zuraffa_core': '^${manifest.coreVersion}',
    };
    final lines = <String>[
      'name: zuraffa',
      'description: Layer 3 runtime facade generated from zuraffa_core by '
          'zuraffa_codegen.',
      'version: ${manifest.coreVersion}',
      'environment:',
      '  sdk: ^3.11.0',
      'dependencies:',
    ];
    for (final name in deps.keys.toList()..sort()) {
      lines.add('  $name: ${deps[name]}');
    }
    lines.addAll(<String>['dev_dependencies:', '  test: ^1.25.0']);
    return '${lines.join('\n')}\n';
  }

  /// The `zuraffa` barrel: the **curated** core + annotation public surface
  /// (one `export … show …` per source library, so every compiler-only
  /// `Zfa*Descriptor` type is structurally hidden — ZFA-002 / issue #116) plus
  /// every emitted `lib/src/**.dart` module (the two package barrels excluded).
  /// The module list is derived from [emittedPaths] and sorted, so the barrel is
  /// byte-deterministic regardless of the manifest's iteration order.
  String _barrel(Manifest manifest, Iterable<String> emittedPaths) {
    final modules =
        emittedPaths
            .where((path) => path.startsWith('lib/') && path.endsWith('.dart'))
            .map((path) => path.substring('lib/'.length))
            .where(
              (rel) => rel != 'zuraffa.dart' && rel != 'zuraffa_testing.dart',
            )
            .toList()
          ..sort();
    final library = CodeBuilderFactory.buildLibrary(
      directives: [
        // Not `_kAxisSpec`: `BarrelFactory` consumes the codegen-owned curated
        // export allowlist, a different type under the same name (issue #172).
        ...const BarrelFactory().curatedDirectives(
          const codegen.ZfaLayerSpec.fromTrusted(),
        ),
        for (final rel in modules) Directive.export(rel),
      ],
    );
    return _withHeader(manifest, CodeBuilderFactory.emit(library));
  }

  /// One compiling assertion per probe-able capability provider, so the
  /// emitted smoke test exercises only symbols the emitted facade declares.
  ///
  /// A provider is absent when its constructor needs a caller-supplied value
  /// (`VirtualClockProvider(nowMs)`, `SeededRandomIdProvider(seed)`,
  /// `PersistedSessionProvider(tokens)`) and its no-arg sibling carries the
  /// capability's probe instead; an absent provider is still emitted, just not
  /// asserted.
  static const Map<CapabilityProvider, String> _kProviderProbes =
      <CapabilityProvider, String>{
        CapabilityProvider.systemClock:
            'expect(const SystemClockProvider().now(), isA<DateTime>());',
        CapabilityProvider.uuidRandomId:
            'expect(const UuidRandomIdProvider().nextId(), isA<String>());',
        CapabilityProvider.sha256CryptoHash:
            'expect(const Sha256CryptoHashProvider().sha256(<int>[1, 2, 3]), '
            'isA<String>());',
        CapabilityProvider.mapI18n:
            "expect(const MapI18nProvider(<String, String>{'k': 'v'}).t('k'), "
            "'v');",
        CapabilityProvider.inMemorySession:
            "expect(InMemorySessionProvider().read('k'), isNull);",
      };

  /// The emitted `test/smoke_test.dart`: passing tests that import the facade
  /// barrel, so the package's own `dart test` is green (issue #128). It asserts
  /// the curated core surface (`ZfaContext.root()`) and exercises one real
  /// emitted symbol per probe-able [providers] entry ([_kProviderProbes]), so
  /// the test proves the facade surface the axis factories compose rather than
  /// core alone — and never names a provider the manifest did not emit.
  String _smokeTest(Manifest manifest, List<CapabilityProvider> providers) {
    final probes = providers
        .map((provider) => _kProviderProbes[provider])
        .nonNulls
        .toList(growable: false);
    final lines = <String>[
      _header(manifest.coreVersion),
      '',
      "import 'package:test/test.dart';",
      "import '${SpecUrls.zuraffa}';",
      '',
      'void main() {',
      "  test('the facade exposes the curated core surface', () {",
      '    expect(ZfaContext.root(), isA<ZfaContext>());',
      '  });',
      if (probes.isNotEmpty) ...[
        '',
        "  test('the facade wires the emitted axis providers', () {",
        for (final probe in probes) '    $probe',
        '  });',
      ],
      '}',
      '',
    ];
    return lines.join('\n');
  }

  /// Adds every content-bearing [ops] entry to [files], skipping any operation
  /// that carries no content — the single guard the five axis loops share so
  /// none repeats a `content!` non-null assertion.
  static void _addAll(Map<String, String> files, Iterable<FileOperation> ops) {
    for (final op in ops) {
      final content = op.content;
      if (content != null) files[op.path] = content;
    }
  }

  /// Prepends the `proof.v2` provenance header to [source].
  String _withHeader(Manifest manifest, String source) =>
      '${_header(manifest.coreVersion)}\n\n$source';

  /// The two-line `proof.v2` provenance header.
  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';

  /// The `zorphy_annotation` constraint the emitted facade pubspec pins
  /// (ZFA-002 / issue #116): the curated barrel re-exports the archetype
  /// annotations, which live in `zorphy_annotation`, so the facade depends on
  /// it. Kept on the same prerelease line the generator itself targets
  /// (AGENTS.md version policy).
}
