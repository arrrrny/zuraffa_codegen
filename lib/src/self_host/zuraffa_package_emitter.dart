// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
/// The deterministic `package:zuraffa` Layer 3 emitter (ZCG-011 / issue #45).
///
/// [ZuraffaPackageEmitter] is a pure function of a [Manifest] to the file
/// set of the `zuraffa` runtime facade. It is the composition root of the
/// real Layer 3 axis factories — capability, persistence, link, DI/bootstrap,
/// testing, route-runtime and sync — so the emitted package carries **real**
/// `code_builder` implementations behind every factory instead of the empty
/// `Zfa*Adapter {}` placeholders the façade shipped before (issue #128):
///
/// - `lib/src/data/providers/*` — the eight capability providers
///   ([CapabilityFactory]);
/// - `lib/src/persistence/*` — the four `ZfaStoreAdapter<T>` data sources
///   ([PersistenceFactory]);
/// - `lib/src/link/*` — the three `ZfaLink` transports ([LinkFactory]);
/// - `lib/src/di/*` — the container and bootstrap
///   ([DiBootstrapFactory]);
/// - `lib/src/testing/*` + `lib/zuraffa_testing.dart` — the proof harness and
///   world differential gate ([TestingFactory]).
///
/// The route surface binds to the kernel's own route contract
/// (`ZfaRouteState`, `ZfaRouteGuard`, `ZfaRouteParams`, `ZfaNavigationPort`),
/// so this emitter no longer carries a facade-side route runtime (issue #551).
///
/// On top of those it emits a curated `lib/zuraffa.dart` barrel (the core +
/// annotation allowlist plus every emitted module), a `pubspec.yaml` whose
/// dependency set is exactly what the emitted files import (plus the `test`
/// and `lints` dev-dependencies and the `zuraffa_ci` CI tool), and a
/// `test/smoke_test.dart` so the package
/// passes its own `dart test` (`zfa self-host verify` acceptance, issue #128).
/// Emission is 100%
/// `package:code_builder` for the Dart it generates (zero `StringBuffer`) and
/// byte-deterministic: the same manifest always yields the same bytes, which is
/// what the self-host verifier's SHA-256 gate pins.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_codegen/src/version.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/barrel_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/runtime_factory.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart' as codegen;

part 'zuraffa_package_pubspec.dart';
part 'zuraffa_package_smoke_emitter.dart';
part 'zuraffa_package_smoke_templates.dart';

/// Emits the `zuraffa` Layer 3 package from a [Manifest].
final class ZuraffaPackageEmitter {
  /// Creates an emitter.
  const ZuraffaPackageEmitter();

  /// The canonical `zuraffa` repository URL the emitted pubspec declares.
  ///
  /// `dart pub publish --dry-run` exits 65 when neither `homepage` nor
  /// `repository` is present, and the emitted pubspec is emitter-owned: a
  /// hand-added field is reverted by the next emit (issue #267 /
  /// `arrrrny/zuraffa#2332`).
  static const String _repositoryUrl = 'https://github.com/arrrrny/zuraffa';

  /// Plans every file of the `zuraffa` package, in sorted path order.
  ///
  /// The axis factories own their file sets; this emitter composes the
  /// ones [axes] selects, then derives the curated barrel from the emitted
  /// module paths, the pubspec from what those files import, and the smoke test
  /// from what is actually there. The manifest's `capabilities` / `bridges`
  /// lists no longer drive empty adapters — the real capability surface comes
  /// from [CapabilityFactory] (issue #128).
  ///
  /// [axes] defaults to [SelfHostAxis.all], so a caller that does not state a
  /// selection gets today's whole-facade emission byte-for-byte (issue #201).
  List<FileOperation> emit(
    Manifest manifest, {
    Set<SelfHostAxis> axes = SelfHostAxis.all,
    List<PersistenceMechanism> persistenceMechanisms =
        PersistenceMechanism.values,
  }) {
    final files = <String, String>{};
    final coreVersion = manifest.coreVersion;
    var capabilityProviders = const <CapabilityProvider>[];

    if (axes.contains(SelfHostAxis.capability)) {
      capabilityProviders = CapabilityFactory.resolve(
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
    }
    if (axes.contains(SelfHostAxis.persistence)) {
      _addAll(
        files,
        const PersistenceFactory().emit(
          coreVersion: coreVersion,
          mechanisms: persistenceMechanisms,
        ),
      );
    }
    if (axes.contains(SelfHostAxis.link)) {
      _addAll(files, const LinkFactory().emit(coreVersion: coreVersion));
    }
    if (axes.contains(SelfHostAxis.di)) {
      // The composition root leases under the process-owner capability's
      // identity (#877), so the provider is part of the DI tree even when the
      // capability axis is unselected or the manifest's capability list omits
      // it: the bootstrap's import is a hard dependency, never a dangling
      // one. When the capability axis already emitted it the bytes are
      // identical, so the map entry is unchanged.
      _addAll(
        files,
        const CapabilityFactory().emit(
          coreVersion: coreVersion,
          providers: const <CapabilityProvider>[
            CapabilityProvider.processIdempotencyOwner,
          ],
        ),
      );
      _addAll(
        files,
        const DiBootstrapFactory().emit(
          spec: _kAxisSpec,
          coreVersion: coreVersion,
          durableBackends: _durableBackendsFor(persistenceMechanisms),
        ),
      );
      // Issue #2650: the umbrella must not re-declare core's DI types. The
      // genuinely identical `ZfaContainer` is replaced with a re-export shim so
      // the umbrella shares core's single type identity. `ZuraffaBootstrap` is
      // deliberately NOT re-exported: the umbrella's copy carries the stable
      // dart:io `<host>-<pid>-<bootId>` default lease owner, while core's
      // `zuraffa_bootstrap` defaults to a random per-instantiation id (core
      // `lifecycle.dart:116`), so re-exporting core's would regress the stable
      // identity and fail the identity test. The umbrella's `ZuraffaBootstrap`
      // copy (with its `facade.dart` / `lifecycle.dart` parts) is kept, and so is
      // the co-located `ZfaStartupReport` copy (identical code, same library).
      // Follow-up: make core's `zuraffa_bootstrap` default to the stable
      // per-process owner so `ZuraffaBootstrap` can be re-exported safely.
      files['lib/src/di/zfa_container.dart'] = _diReexportShim(const <String>[
        'ZfaContainer',
      ], coreVersion);
      // zuraffa_bootstrap.dart / facade.dart / lifecycle.dart are KEPT as the
      // umbrella-local ZuraffaBootstrap copy (stable dart:io default owner).
    }
    if (axes.contains(SelfHostAxis.testing)) {
      _addAll(
        files,
        const TestingFactory().emit(spec: _kAxisSpec, coreVersion: coreVersion),
      );
    }
    if (axes.contains(SelfHostAxis.sync)) {
      // The HTTP-JSON transport reads time through the capability axis'
      // SystemClockProvider (#1179): the sync axis carries the provider it
      // imports, exactly like the DI axis carries the process-owner one, so a
      // sync-only selection is never a dangling import.
      _addAll(
        files,
        const CapabilityFactory().emit(
          coreVersion: coreVersion,
          providers: const <CapabilityProvider>[CapabilityProvider.systemClock],
        ),
      );
      _addAll(files, const SyncFactory().emit(coreVersion: coreVersion));
    }
    if (axes.contains(SelfHostAxis.runtime)) {
      _addAll(files, const RuntimeFactory().emit(coreVersion: coreVersion));
    }

    files['lib/src/version.dart'] = _version(manifest);
    // The smoke test is emitted BEFORE the pubspec: the pubspec's dependency
    // set is derived from every emitted source, so a package the smoke test
    // imports must be seen by that derivation, not arrive by luck of another
    // file importing it.
    files['test/smoke_test.dart'] = _smokeTest(
      manifest,
      axes,
      capabilityProviders,
    );
    // And the barrel is emitted AFTER the smoke test: its module filter takes
    // the whole emitted path set, so the non-`lib/` smoke-test path is a real
    // input the filter must reject (a filter that admits it exports a test
    // file from the runtime barrel).
    // The web barrel is emitted right behind the runtime barrel (issue #2138):
    // its purity filter takes the same whole emitted path set, and the pubspec's
    // dependency set is derived from every emitted source, so the web barrel
    // must be in the map before _pubspec runs. From dev.77+ (#2760),
    // `lib/zuraffa.dart` switches between `io.dart` (native) and
    // `zuraffa_web.dart` (JS-interop) so dart2js never pulls `dart:ffi`,
    // `dart:io`, or native `sqlite3` into the web graph.
    if (_usesPlatformBarrelSplit(coreVersion)) {
      files['lib/io.dart'] = _barrel(manifest, files);
      files['lib/zuraffa_web.dart'] = const BarrelFactory()
          .emitWebBarrel(emittedFiles: files, coreVersion: coreVersion)
          .single
          .content!;
      files['lib/zuraffa.dart'] = const BarrelFactory()
          .emitPlatformUmbrellaBarrel(coreVersion: coreVersion)
          .single
          .content!;
    } else {
      files['lib/zuraffa.dart'] = _barrel(manifest, files);
      files['lib/zuraffa_web.dart'] = const BarrelFactory()
          .emitWebBarrel(emittedFiles: files, coreVersion: coreVersion)
          .single
          .content!;
    }
    files['pubspec.yaml'] = _pubspec(manifest, files.values);
    _formatDartFiles(files);

    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The durable storage backends a persistence selection implies
  /// (zuraffa_codegen#619).
  ///
  /// The store-adapter mechanisms and the durable-runtime backends are
  /// distinct artifacts (`Q8`), but they share one selection: `sqlite` selects
  /// both the sqlite store adapter and `SqliteDurableStorage`; `file_wal`
  /// selects the WAL store adapter and `JsonlDurableStorage`; `in_memory` and
  /// `hive` carry no durable file backend (the kernel's in-memory doubles need
  /// none, and the hive descriptor is refused by the bootstrap). A selection
  /// that names neither durable-bearing mechanism emits no durable storage and
  /// every durable arm throws a typed unsupported-backend failure.
  static Set<DurableStorageBackend> _durableBackendsFor(
    List<PersistenceMechanism> mechanisms,
  ) => <DurableStorageBackend>{
    if (mechanisms.contains(PersistenceMechanism.sqlite))
      DurableStorageBackend.sqlite,
    if (mechanisms.contains(PersistenceMechanism.fileWal))
      DurableStorageBackend.jsonl,
  };

  /// The one axis specification the DI-bootstrap and testing factories emit
  /// against, declared once (issue #172, the follow-up nit on
  /// `arrrrny/zuraffa_codegen#135`).
  ///
  /// This is `zuraffa_core`'s `ZfaLayerSpec` — the six-axis descriptor, after
  /// #575 retired the self-hosted route axis in favour of the kernel's own
  /// `ZfaNavigationPort` / `ZfaRoute*` surface. The
  /// spec [BarrelFactory] takes is a **different** type that happens to share
  /// the name (the codegen-owned curated export allowlist in
  /// `src/self_host/zfa_layer_spec.dart`, whose only field is
  /// `publicExports`), so the two cannot be folded into one const: the barrel
  /// keeps its own `const codegen.ZfaLayerSpec()`, this one is the single
  /// declaration of the emitter's axis spec.
  static final ZfaLayerSpec _kAxisSpec = ZfaLayerSpec.fromTrusted(
    publicExports: const <String>[],
    persistence: ZfaPersistenceDescriptor.inMemory(),
    capabilities: const <ZfaCapabilityDescriptor>[
      ZfaCapabilityDescriptor.clock,
      ZfaCapabilityDescriptor.randomId,
      ZfaCapabilityDescriptor.cryptoHash,
      ZfaCapabilityDescriptor.i18n,
      ZfaCapabilityDescriptor.session,
      ZfaCapabilityDescriptor.idempotencyOwner,
      ZfaCapabilityDescriptor.scheduler,
      ZfaCapabilityDescriptor.keyValueStore,
    ],
    links: ZfaLinkDescriptor.inProcess,
    diContract: ZfaDiBootstrapDescriptor.fromTrusted(
      entrypoint: 'bootstrap',
      singletonPolicy: ZfaSingletonPolicy.eager(),
      recoveryPolicy: ZfaRecoveryPolicy.recoverOnStartup(),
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

  /// The `zuraffa` barrel: the kernel + annotation public surface
  /// (`BarrelFactory.curatedDirectives`, so every compiler-only
  /// `Zfa*Descriptor` type is structurally hidden while the whole runtime and
  /// durable kernel is re-exported — ZFA-002 / issue #116, #553) plus every
  /// emitted `lib/src/**.dart` **runtime** module.
  ///
  /// The two package barrels are excluded, and so is `lib/src/testing/**`:
  /// the test-only proof harnesses and fault injectors live exclusively in
  /// `zuraffa_testing.dart` (#553), never in the runtime import graph. The
  /// module list is derived from [emittedPaths] and sorted, so the barrel is
  /// byte-deterministic regardless of the manifest's iteration order.
  String _barrel(Manifest manifest, Map<String, String> emittedFiles) {
    final modules =
        emittedFiles.keys
            .where((path) => path.startsWith('lib/') && path.endsWith('.dart'))
            // `replaceFirst` rather than a `'lib/'.length` slice: a mutated
            // prefix then fails to match and the barrel names a `lib/…` module
            // instead of silently keeping the same offset (AGENTS.md rule 14).
            .map((path) => path.replaceFirst('lib/', ''))
            .where(
              (rel) =>
                  rel != 'zuraffa.dart' &&
                  rel != 'io.dart' &&
                  rel != 'zuraffa_web.dart' &&
                  rel != 'zuraffa_testing.dart' &&
                  // Test-only harnesses leave the runtime barrel (#553).
                  !rel.startsWith('src/testing/'),
            )
            // A `part of` file is internal to its root library, not a standalone
            // module — exporting it from the barrel would re-export part
            // internals (issues #1868/#1871: the sqlite and jsonl split's part files).
            .where((rel) => !_isPartOf(emittedFiles['lib/$rel']))
            .toList()
          ..sort();
    final library = CodeBuilderFactory.buildLibrary(
      directives: [
        // Not `_kAxisSpec`: `BarrelFactory` consumes the codegen-owned curated
        // export allowlist, a different type under the same name (issue #172).
        ...const BarrelFactory().curatedDirectives(
          const codegen.ZfaLayerSpec.fromTrusted(),
        ),
        // dev.73 moved the link library out of `runtime.dart` into `io.dart`
        // (which re-exports it). The emitted link adapters implement
        // `core.ZfaLink<T>` and name the link concretes, so the facade must
        // re-export that surface from `io.dart` or it isn't closed over its own
        // barrel (#2680 / closure test). Gated on the core version so pre-move
        // cores (where `runtime.dart` already exports the links) keep their exact
        // bytes. The web barrel stays platform-free and does not get this.
        ...?_linkSurfaceExport(manifest.coreVersion),
        for (final rel in modules) Directive.export(rel),
      ],
    );
    return _withHeader(manifest, CodeBuilderFactory.emit(library));
  }

  /// Whether [coreVersion] uses the `io.dart` / `zuraffa_web.dart` platform
  /// barrel split (issue #2760).
  bool _usesPlatformBarrelSplit(String coreVersion) {
    final Version version;
    try {
      version = Version.parse(coreVersion);
    } on FormatException {
      return false;
    }
    return version >= Version.parse('8.0.0-dev.77');
  }

  /// The extra facade-barrel export needed when the core moved the link library
  /// out of `runtime.dart` into `io.dart` (dev.73+), or `null` otherwise.
  ///
  /// The emitted link adapters implement and delegate to the kernel's link
  /// types, so the facade must re-export that surface from the public `io.dart`
  /// barrel for the facade to be closed over its own exports. Re-exporting
  /// `io.dart` wholesale would leak the compiler-only descriptors and the
  /// bootstrap/persistence surface, so only the link types are shown. Before
  /// dev.73 `runtime.dart` already exported the links, so no extra export is
  /// added and pre-move emissions stay byte-identical.
  List<Directive>? _linkSurfaceExport(String coreVersion) {
    final Version version;
    try {
      version = Version.parse(coreVersion);
    } on FormatException {
      return null;
    }
    if (version < Version.parse('8.0.0-dev.73')) return null;
    return [
      Directive.export(
        'package:zuraffa_core/io.dart',
        show: const <String>[
          'ZfaLink',
          'ZfaLinkBase',
          'InMemoryZfaLink',
          'IsolateZfaLink',
          'SocketZfaLink',
        ],
      ),
    ];
  }

  /// Whether [content] declares itself a part of another library (`part of ...`),
  /// which makes it internal to that root rather than a standalone module.
  bool _isPartOf(String? content) =>
      content != null &&
      RegExp(r'^part of\b', multiLine: true).hasMatch(content);

  /// Issue #2650: re-export shim for a `zuraffa` DI type that `zuraffa_core`
  /// already declares. The umbrella must not re-declare the type — a second
  /// identity shadows core's and forces consumers to `hide`/`show` — so the
  /// shim re-exports core's class under the umbrella's proof.v2 header.
  /// Emitted with `code_builder` (rule 2: zero `StringBuffer`) and
  /// byte-deterministic.
  String _diReexportShim(List<String> showSymbols, String coreVersion) {
    final library = Library((lib) {
      lib.directives.add(
        Directive.export(
          'package:zuraffa_core/zuraffa_core.dart',
          show: showSymbols,
        ),
      );
    });
    const header =
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
        '// proof.v2 | package:zuraffa | layer:3 | '
        'source:zuraffa_core@';
    return '$header$coreVersion\n\n${CodeBuilderFactory.emit(library)}';
  }

  /// Runs one `DartFormatter` pass over every emitted Dart file.
  ///
  /// The emitter's output is the verify pin, so a file it writes unformatted
  /// makes the facade's `dart format --set-exit-if-changed` gate and
  /// `self-host verify` mutually exclusive: formatting the tree breaks the pin,
  /// keeping the pin fails the gate (issue #365). The formatter runs at the
  /// language version the emitted pubspec pins ([emittedSdkConstraint]), not
  /// at dart_style's own ceiling, so the pin and the gate parse the tree the
  /// same way (issue #1353). The axis factories are
  /// code_builder and already formatted, but `_smokeTest` is assembled from
  /// lines and a capability provider can drift, so the pass is over the whole
  /// map rather than a hand-maintained list of suspects. `pubspec.yaml` is not
  /// Dart and is left untouched.
  static void _formatDartFiles(Map<String, String> files) {
    final formatter = DartFormatter(
      languageVersion: sdkLanguageVersion(emittedSdkConstraint),
    );
    for (final path in files.keys.toList(growable: false)) {
      if (!path.endsWith('.dart')) continue;
      files[path] = formatter.format(files[path]!, uri: path);
    }
  }

  /// Adds every content-bearing [ops] entry to [files], skipping any operation
  /// that carries no content — the single guard the axis loops share so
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

  /// The emitted version constants.
  ///
  /// The Layer 3 repo's publish gate extracts the `version` constant by
  /// matching its assignment text and refuses to publish when it disagrees with
  /// `pubspec.yaml`. That makes the constant load-bearing, so it has to be
  /// emitter output like everything else under `lib/` — it was not: a
  /// hand-written `lib/src/version.dart` lived inside the generated package and
  /// only `verify --strict` ever noticed it.
  ///
  /// The doc comments deliberately avoid reproducing the matcher pattern: the
  /// gate reads a repeating line as the version (measured in the Layer 3 repo).
  String _version(Manifest manifest) =>
      '${_header(manifest.coreVersion)}\n\n'
      '/// Version constants for the `zuraffa` facade.\n'
      '///\n'
      '/// In lockstep with `pubspec.yaml`: the publish gate reads this constant\n'
      '/// and refuses a release whose two sources disagree.\n'
      'library;\n'
      '\n'
      '/// The package version of `zuraffa` (prerelease line `8.0.0-dev.N`).\n'
      "const String version = '${manifest.coreVersion}';\n"
      '\n'
      '/// The same value under the name the rest of the fleet uses.\n'
      'const String packageVersion = version;\n';

  /// The two-line `proof.v2` provenance header.
  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}
