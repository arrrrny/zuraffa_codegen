/// The deterministic `package:zuraffa` Layer 3 emitter (ZCG-011 / issue #45).
///
/// [ZuraffaPackageEmitter] is a pure function of a [Manifest] to the file
/// set of the `zuraffa` runtime facade. It is the composition root of the five
/// real Layer 3 axis factories — capability, persistence, link, DI/bootstrap and
/// testing — so the emitted package carries **real** `code_builder`
/// implementations behind every factory instead of the empty `Zfa*Adapter {}`
/// placeholders the façade shipped before (issue #128):
///
/// - `lib/src/capabilities/*` — the capability providers the manifest's
///   `capabilities` select ([CapabilityFactory]);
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
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart' as codegen;

/// Emits the `zuraffa` Layer 3 package from a [Manifest].
final class ZuraffaPackageEmitter {
  /// Creates an emitter.
  const ZuraffaPackageEmitter();

  /// Plans every file of the `zuraffa` package, in sorted path order.
  ///
  /// The five axis factories own their file sets; this emitter composes the
  /// ones [axes] selects, then derives the curated barrel from the emitted
  /// module paths, the pubspec from what those files import, and the smoke test
  /// from the providers the manifest actually emits. The capability axis is
  /// load-bearing: `manifest.capabilities` selects the provider files, and the
  /// resolved providers in turn own the smoke test's axis probes, so a narrowed
  /// manifest emits a facade that resolves and whose own `dart test` compiles
  /// (`arrrrny/zuraffa_codegen#243`). `bridges` still does not reach this
  /// package — it drives the `zuraffa_flutter` emitter.
  ///
  /// [axes] defaults to [SelfHostAxis.all], so a caller that does not state a
  /// selection gets today's whole-facade emission (issue #201).
  List<FileOperation> emit(
    Manifest manifest, {
    Set<SelfHostAxis> axes = SelfHostAxis.all,
  }) {
    final files = <String, String>{};
    final coreVersion = manifest.coreVersion;
    final emitsCapability = axes.contains(SelfHostAxis.capability);
    // Resolved once per emission, and only when the capability axis is part of
    // the selection: the emitted provider files, the smoke probes and the
    // pubspec all read this one list, so a narrowed manifest cannot disagree
    // with itself — and a selection without the axis emits no provider at all
    // (issue #201, `arrrrny/zuraffa_codegen#243`).
    final providers = emitsCapability
        ? CapabilityFactory.resolve(
            manifest.capabilities
                .map((capability) => capability.name)
                .toList(growable: false),
          )
        : const <CapabilityProvider>[];

    if (emitsCapability) {
      _addAll(
        files,
        const CapabilityFactory().emit(
          coreVersion: coreVersion,
          providers: providers,
        ),
      );
    }
    if (axes.contains(SelfHostAxis.persistence)) {
      _addAll(files, const PersistenceFactory().emit(coreVersion: coreVersion));
    }
    if (axes.contains(SelfHostAxis.link)) {
      _addAll(files, const LinkFactory().emit(coreVersion: coreVersion));
    }
    if (axes.contains(SelfHostAxis.di)) {
      _addAll(
        files,
        const DiBootstrapFactory().emit(
          spec: _kAxisSpec,
          coreVersion: coreVersion,
        ),
      );
    }
    if (axes.contains(SelfHostAxis.testing)) {
      _addAll(
        files,
        const TestingFactory().emit(spec: _kAxisSpec, coreVersion: coreVersion),
      );
    }

    files['lib/zuraffa.dart'] = _barrel(manifest, files.keys);
    files['pubspec.yaml'] = _pubspec(manifest, files.values);
    files['test/smoke_test.dart'] = _smokeTest(manifest, providers);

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

  /// The `zuraffa` pubspec: `zuraffa_core` plus the manifest's runtime-only
  /// adapters **that the emitted files actually import** (issue #128), and no
  /// tool-time package (the zero-tool-time-deps invariant). The dependency set
  /// is derived from the emitted sources, so an axis selection narrows it to the
  /// adapters its own files reference (`--axes persistence` carries no
  /// capability axis's `crypto` / `uuid`, issue #201) and a manifest without
  /// `crypto_hash` / `random_id` declares neither
  /// (`arrrrny/zuraffa_codegen#243`). Because the set narrows with the
  /// selection, the selection is the facade's **accumulated** content — a chain
  /// step states every axis that already landed plus its own, never a
  /// subtraction (the mixed-tree contract on [SelfHostAxis]).
  /// [Manifest.runtimeDependencies] stays the single owner of the Layer 3
  /// runtime boundary's *versions* (`arrrrny/zuraffa_codegen#99`), and
  /// [_runtimeConstraint] makes a missing constraint fail closed: a facade that
  /// imports `package:crypto/` without depending on `crypto` cannot resolve, so
  /// the manifest must declare it. `zorphy_annotation` is added because the
  /// curated barrel re-exports the `@ZorphyEntity` / `@ZorphyState` /
  /// `@ZorphyIntent` archetype annotations, which live there, not in core
  /// (ZFA-002 / issue #116). The `test` dev-dependency lets the emitted package
  /// run its own `dart test` (`zfa self-host verify` acceptance, issue #128).
  String _pubspec(Manifest manifest, Iterable<String> emittedSources) {
    final deps = <String, String>{};
    for (final package in _importedPackages(emittedSources)) {
      // The facade's own package and `test` are emitted imports that are never
      // runtime dependencies: the barrel imports the facade itself, and the
      // smoke test imports `package:test/`, which is the dev-dependency below.
      if (package == 'zuraffa' || package == 'test') continue;
      deps[package] = switch (package) {
        'zorphy_annotation' => manifest.zorphyAnnotationConstraint,
        'zuraffa_core' => '^${manifest.coreVersion}',
        _ => _runtimeConstraint(manifest, package),
      };
    }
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

  /// The `package:` URIs the emitted [sources] import or re-export, by package
  /// name.
  ///
  /// The scan is over this emitter's **own** output, whose
  /// `package:`-imported directives `code_builder` renders one per line; it is
  /// never a scan of an input library, whose types are resolved through the
  /// analyzer (AGENTS.md rule 1). The `import` / `export` forms both count: the
  /// barrel contributes `zorphy_annotation` through a re-export, and the
  /// capability providers contribute `crypto` / `uuid` through imports.
  Set<String> _importedPackages(Iterable<String> sources) {
    final packages = <String>{};
    for (final source in sources) {
      for (final line in source.split('\n')) {
        final uri = _packageUri(line);
        if (uri == null) continue;
        packages.add(uri.split('/').first);
      }
    }
    return packages;
  }

  /// The `package:` URI one emitted [line] imports or re-exports, or `null`.
  ///
  /// Deliberately not a regular expression: every equivalent character-class
  /// rewrite of one (`[^/']` → `[^*']`) lands the same package name, so the
  /// mutation gate can never kill it (AGENTS.md rule 14 — change the shape, not
  /// the scope).
  String? _packageUri(String line) {
    for (final directive in const <String>['import ', 'export ']) {
      if (!line.startsWith(directive)) continue;
      final rest = line.substring(directive.length);
      if (!rest.startsWith(_kPackageScheme)) continue;
      final close = rest.indexOf("'", 1);
      if (close < 0) return null;
      return rest.substring(_kPackageScheme.length, close);
    }
    return null;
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
            // `replaceFirst` rather than a `'lib/'.length` slice: a mutated
            // prefix then fails to match and the barrel names a `lib/…` module
            // instead of silently keeping the same offset (AGENTS.md rule 14).
            .map((path) => path.replaceFirst('lib/', ''))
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

  /// The declared constraint for the runtime [package] an emitted capability
  /// provider imports, failing closed when the manifest declares none: a facade
  /// that imports `package:crypto/` without depending on `crypto` cannot
  /// resolve.
  String _runtimeConstraint(Manifest manifest, String package) {
    final constraint = manifest.runtimeDependencies[package];
    if (constraint != null) return constraint;
    throw ArgumentError.value(
      package,
      'runtimeDependencies',
      'an emitted capability provider imports package:$package/, so the '
          'manifest must declare its version constraint',
    );
  }

  /// The emitted `test/smoke_test.dart`: passing tests that import the facade
  /// barrel, so the package's own `dart test` is green (issue #128). It asserts
  /// the curated core surface (`ZfaContext.root()`) **and** probes every
  /// capability provider the emission actually emits — derived from [providers],
  /// never hardcoded, so a narrowed facade's own tests compile
  /// (`arrrrny/zuraffa_codegen#243`). [providers] is empty when [SelfHostAxis]
  /// excludes the capability axis, and then no axis probe is emitted at all,
  /// because every probe names a class that axis owns (issue #201).
  String _smokeTest(Manifest manifest, List<CapabilityProvider> providers) {
    final tests = <String>[
      "  test('the facade exposes the curated core surface', () {\n"
          '    expect(ZfaContext.root(), isA<ZfaContext>());\n'
          '  });',
    ];
    for (final provider in providers) {
      tests
        ..add('')
        ..add(_axisTest(provider));
    }
    return [
      _header(manifest.coreVersion),
      '',
      "import 'package:test/test.dart';",
      "import '${SpecUrls.zuraffa}';",
      '',
      'void main() {',
      ...tests,
      '}',
      '',
    ].join('\n');
  }

  /// The one smoke test asserting that the facade wires [provider]'s emitted
  /// class — a construction plus the matcher its result satisfies.
  static String _axisTest(CapabilityProvider provider) {
    final probe = _probe(provider);
    final className = CapabilityFactory.className(provider);
    return "  test('the facade wires the emitted $className', () {\n"
        '    expect(${probe.expression}, ${probe.matcher});\n'
        '  });';
  }

  /// The probe the emitted smoke test runs for [provider]: an expression that
  /// constructs the emitted class and the matcher its result satisfies.
  static ({String expression, String matcher}) _probe(
    CapabilityProvider provider,
  ) => switch (provider) {
    CapabilityProvider.systemClock => (
      expression: 'const SystemClockProvider().now()',
      matcher: 'isA<DateTime>()',
    ),
    CapabilityProvider.virtualClock => (
      expression: 'const VirtualClockProvider(0).now()',
      matcher: 'isA<DateTime>()',
    ),
    CapabilityProvider.uuidRandomId => (
      expression: 'const UuidRandomIdProvider().nextId()',
      matcher: 'isA<String>()',
    ),
    CapabilityProvider.seededRandomId => (
      expression: 'SeededRandomIdProvider(7).nextId()',
      matcher: 'isA<String>()',
    ),
    CapabilityProvider.sha256CryptoHash => (
      expression:
          'const Sha256CryptoHashProvider().sha256(const <int>[1, 2, 3])',
      matcher: 'isA<String>()',
    ),
    CapabilityProvider.mapI18n => (
      expression: 'const MapI18nProvider(<String, String>{}).activeLocale',
      matcher: 'isA<String>()',
    ),
    CapabilityProvider.inMemorySession => (
      expression: "InMemorySessionProvider().read('session')",
      matcher: 'isNull',
    ),
    CapabilityProvider.persistedSession => (
      expression:
          "PersistedSessionProvider(<String, Object?>{}).read('session')",
      matcher: 'isNull',
    ),
  };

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

/// The `package:` scheme an emitted directive URI starts with.
const String _kPackageScheme = "'package:";
