/// The deterministic `package:zuraffa` Layer 3 emitter (ZCG-011 / issue #45).
///
/// [ZuraffaPackageEmitter] is a pure function of a [Manifest] to the file
/// set of the `zuraffa` runtime facade. It is the composition root of the
/// real Layer 3 axis factories — capability, persistence, link, DI/bootstrap,
/// testing, route-runtime and sync — so the emitted package carries **real**
/// `code_builder` implementations behind every factory instead of the empty
/// `Zfa*Adapter {}` placeholders the façade shipped before (issue #128):
///
/// - `lib/src/capabilities/*` — the eight capability providers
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
/// and `lints` dev-dependencies), and a `test/smoke_test.dart` so the package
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
    }
    if (axes.contains(SelfHostAxis.testing)) {
      _addAll(
        files,
        const TestingFactory().emit(spec: _kAxisSpec, coreVersion: coreVersion),
      );
    }
    if (axes.contains(SelfHostAxis.sync)) {
      _addAll(files, const SyncFactory().emit(coreVersion: coreVersion));
    }
    if (axes.contains(SelfHostAxis.runtime)) {
      _addAll(files, const RuntimeFactory().emit(coreVersion: coreVersion));
    }

    files['lib/src/version.dart'] = _version(manifest);
    files['lib/zuraffa.dart'] = _barrel(manifest, files.keys);
    // The smoke test is emitted BEFORE the pubspec: the pubspec's dependency
    // set is derived from every emitted source, so a package the smoke test
    // imports must be seen by that derivation, not arrive by luck of another
    // file importing it.
    files['test/smoke_test.dart'] = _smokeTest(
      manifest,
      axes,
      capabilityProviders,
    );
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

  /// The `zuraffa` pubspec: `zuraffa_core` plus the manifest's runtime-only
  /// adapters **that the emitted files actually import** (issue #128), and no
  /// tool-time package (the zero-tool-time-deps invariant). The dependency set
  /// is owned by [Manifest.runtimeDependencies]
  /// (`arrrrny/zuraffa_codegen#99`) — the emitter renders it, never a literal —
  /// and an axis selection narrows it to the adapters its own files reference,
  /// so `--axes persistence` does not carry the capability axis's `crypto` /
  /// `uuid` (issue #201). Because the set narrows with the selection, the
  /// selection is the facade's **accumulated** content — a chain step states
  /// every axis that already landed plus its own, never a subtraction (the
  /// mixed-tree contract on `SelfHostAxis`). `zorphy_annotation` is added
  /// because the curated barrel re-exports the `@ZorphyEntity` / `@ZorphyState`
  /// / `@ZorphyIntent` archetype annotations, which live there, not in core
  /// (ZFA-002 / issue #116). The `test` dev-dependency lets the emitted package
  /// run its own `dart test` (`zfa self-host verify` acceptance, issue #128),
  /// and `lints` unblocks the facade's intended
  /// `package:lints/recommended.yaml` include (#770).
  String _pubspec(Manifest manifest, Iterable<String> emittedSources) {
    final imported = _importedPackages(emittedSources);
    final deps = <String, String>{
      for (final entry in manifest.runtimeDependencies.entries)
        if (imported.contains(entry.key)) entry.key: entry.value,
      if (imported.contains('zorphy_annotation'))
        'zorphy_annotation': _zorphyAnnotationConstraint(manifest),
      // A compatible range, never a bare exact pin (#553): the facade is
      // EMITTED from one core version, but ecosystem libraries depend on
      // `zuraffa_core: ^8.0.0-dev.N`, and an exact `8.0.0-dev.N` pin makes
      // those two constraints unsatisfiable in one solve. The lower bound is
      // the version the facade was emitted from (templated from the manifest,
      // never a literal) and the upper bound is the next major, so a solve
      // can pair the facade with a newer compatible kernel. The ceiling is
      // derived from the parsed major, never a literal `<8.0.0`: on the first
      // stable kernel (`8.0.0`) a literal ceiling would emit the empty range
      // `>=8.0.0 <8.0.0`. Recorded in the full-emission golden.
      // Quoted: an unquoted `>=…` is a YAML folded scalar, not a string.
      if (imported.contains('zuraffa_core'))
        'zuraffa_core':
            "'>=${manifest.coreVersion} "
            "<${Version.parse(manifest.coreVersion).major + 1}.0.0'",
    };
    final lines = <String>[
      'name: zuraffa',
      'description: Layer 3 runtime facade generated from zuraffa_core by '
          'zuraffa_codegen.',
      'version: ${manifest.coreVersion}',
      'repository: $_repositoryUrl',
      'environment:',
      '  sdk: $emittedSdkConstraint',
      'dependencies:',
    ];
    for (final name in deps.keys.toList()..sort()) {
      lines.add('  $name: ${deps[name]}');
    }
    lines.addAll(<String>[
      'dev_dependencies:',
      // Declaring `lints` unblocks the facade's intended
      // `package:lints/recommended.yaml` include: its hand-written
      // `analysis_options.yaml` stays self-contained while the emitter owns
      // the pubspec and declares no `lints` (issue #770).
      '  lints: ^6.1.0',
      '  test: ^1.25.0',
    ]);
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
  String _barrel(Manifest manifest, Iterable<String> emittedPaths) {
    final modules =
        emittedPaths
            .where((path) => path.startsWith('lib/') && path.endsWith('.dart'))
            // `replaceFirst` rather than a `'lib/'.length` slice: a mutated
            // prefix then fails to match and the barrel names a `lib/…` module
            // instead of silently keeping the same offset (AGENTS.md rule 14).
            .map((path) => path.replaceFirst('lib/', ''))
            .where(
              (rel) =>
                  rel != 'zuraffa.dart' &&
                  rel != 'zuraffa_testing.dart' &&
                  // Test-only harnesses leave the runtime barrel (#553).
                  !rel.startsWith('src/testing/'),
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
            "expect(MapI18nProvider(<String, String>{'k': 'v'}).t('k'), 'v');",
        CapabilityProvider.inMemorySession:
            "expect(InMemorySessionProvider().read('k'), isNull);",
        CapabilityProvider.processIdempotencyOwner:
            'expect(ProcessIdempotencyOwnerProvider().ownerId, isNotEmpty);\n'
            'expect(\n'
            '  ProcessIdempotencyOwnerProvider.resolveBootId(\n'
            '    isLinux: false,\n'
            '    isMacOS: true,\n'
            '    sysctl: (executable, arguments) {\n'
            "      expect(executable, 'sysctl');\n"
            "      expect(arguments, <String>['-n', 'kern.bootsessionuuid']);\n"
            "      return 'mac-boot';\n"
            '    },\n'
            '  ),\n'
            "  'mac-boot',\n"
            ');',
        CapabilityProvider.inMemoryKeyValueStore:
            "expect(InMemoryKeyValueStoreProvider().watch('k'), "
            'isA<ZfaSignal<Object?>>());',
      };

  /// The emitted `test/smoke_test.dart`: passing tests that import the facade
  /// barrel, so the package's own `dart test` is green (issue #128). It asserts
  /// the curated core surface (`ZfaContext.root()`) and exercises one real
  /// emitted symbol per probe-able [providers] entry ([_kProviderProbes]), so
  /// the test proves the facade surface the axis factories compose rather than
  /// core alone — and never names a provider the manifest did not emit. The
  /// probe set is empty unless the capability axis is part of [axes]: a probe
  /// names a symbol only that axis emits (issue #201).
  ///
  /// On top of the probes it carries the durable acceptance (issue #377): one
  /// durable task runs end-to-end against an in-memory task journal, is killed
  /// at a fault-injected checkpoint write, is resumed by a new owner from the
  /// journal, and completes exactly once; a second task asserts a committed
  /// phase's compensation ran. It is deterministic by construction
  /// ([_kDurableTests] runs under `ZfaVirtualClock`) and names only the durable
  /// runtime surface `zuraffa_core` publishes through its umbrella barrel (the
  /// manifest's `publicSurface`) plus the facade's curated re-exports, so it
  /// compiles against every axis selection.
  String _smokeTest(
    Manifest manifest,
    Set<SelfHostAxis> axes,
    List<CapabilityProvider> providers,
  ) {
    final probes = axes.contains(SelfHostAxis.capability)
        ? providers
              .map((provider) => _kProviderProbes[provider])
              .nonNulls
              .toList(growable: false)
        : const <String>[];
    // The durable acceptance drives `ZfaVirtualClock`, which the kernel moved
    // into its testing barrel on 8.0.0-dev.34 (kernel #294/#302). From there
    // on the clock is reachable only through `package:zuraffa_testing.dart`,
    // which the testing axis emits: a selection without that axis cannot run
    // the durable acceptance, so it is omitted rather than emitted against a
    // barrel that is not there (zuraffa_codegen#619).
    final proofInTesting = proofMachineryLivesInTesting(manifest.coreVersion);
    final hasTestingAxis = axes.contains(SelfHostAxis.testing);
    final emitDurableAcceptance = !proofInTesting || hasTestingAxis;
    final lines = <String>[
      _header(manifest.coreVersion),
      '',
      "import 'package:test/test.dart';",
      // The facade barrel re-exports the full kernel runtime and durable
      // barrels (#553), so importing them here too is an `unnecessary_import`
      // under `--fatal-infos`.
      "import '${SpecUrls.zuraffa}';",
      // Testing symbols come through the facade's own testing barrel, never a
      // direct `package:zuraffa_core/testing.dart` import: a Layer 3 consumer
      // sees one facade surface, and the direct kernel import is what the
      // facade exists to hide (zuraffa_codegen#619).
      if (proofInTesting && hasTestingAxis)
        "import 'package:zuraffa/zuraffa_testing.dart';",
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
      if (emitDurableAcceptance) ...[
        _kDurableTests,
        '}',
        _kDurableSupport,
      ] else
        '}',
      '',
    ];
    return lines.join('\n');
  }

  /// The durable kill/resume assertions of the emitted smoke test (issue #377),
  /// as the body of `main()` after the facade probes.
  ///
  /// Every wait is simulated: the recovery sweep runs under a
  /// `ZfaVirtualClock`, advanced explicitly past the dead owner's lease, so no
  /// test reads the wall clock, sleeps, or touches the network. The kill is a
  /// fault injected through a [_kDurableSupport] storage double, the resume
  /// goes through `ZfaTaskRegistry` / `resumeAll` (the real recovery path), and
  /// the assertions read the journal back (`loadCheckpoints`), not just the
  /// returned value.
  static const String _kDurableTests = r'''
  test(
    'a durable task killed mid-phase resumes from the journal and completes exactly once',
    () async {
      final executed = <String>[];
      final compensated = <String>[];
      final storage = _KillOnceStorage(InMemoryTaskStorage(), killAt: 'commit');
      final registry = ZfaTaskRegistry()
        ..register<Object?, Object?>(
          taskName: 'smoke_durable',
          decodeInitialInput: (wire) => wire['n'],
          buildTask: (input) => _task(
            input: input,
            executed: executed,
            compensated: compensated,
          ),
        );
      final clock = ZfaVirtualClock(0);
      final taskId = _task(executed: executed, compensated: compensated).taskId;

      await expectLater(
        ZfaTaskRunner(storage: storage, registry: registry, ownerId: 'lane-a')
            .runOrResume(
              _task(executed: executed, compensated: compensated),
              ZfaContext.root(clock: clock),
            ),
        throwsA(isA<StateError>()),
      );

      // The kill left the journal intact: `reserve` committed, `commit` never ran.
      expect((await storage.loadTask(taskId))!.status, ZfaTaskStatus.running);
      final journal = await storage.loadCheckpoints(taskId);
      expect(journal.single.phaseName, 'reserve');
      expect(journal.single.status, ZfaCheckpointStatus.committed);
      expect(executed, <String>['reserve']);

      // A new process waits out the dead owner's lease and recovers the record.
      clock.advance(const Duration(minutes: 1));
      final recovered = (await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-b',
      ).resumeAll(ZfaContext.root(clock: clock))).single;
      expect(recovered.status, ZfaTaskStatus.completed);
      expect(recovered.result.valueOrNull, 8);
      expect(
        executed,
        <String>['reserve', 'commit'],
        reason: 'the committed phase is replayed from the journal, not re-run',
      );

      // Completing is exactly once: another sweep finds no incomplete work and
      // re-runs no phase.
      final replay = await ZfaTaskRunner(
        storage: storage,
        registry: registry,
        ownerId: 'lane-c',
      ).resumeAll(ZfaContext.root(clock: clock));
      expect(replay, isEmpty);
      expect(executed, <String>['reserve', 'commit']);
      expect(compensated, isEmpty);
    },
  );

  test('a failing phase compensates its committed predecessor', () async {
    final executed = <String>[];
    final compensated = <String>[];
    final storage = InMemoryTaskStorage();
    final task = _task(
      executed: executed,
      compensated: compensated,
      commitFails: true,
    );

    final outcome = await ZfaTaskRunner(
      storage: storage,
      ownerId: 'lane-a',
    ).runOrResume(task, ZfaContext.root(clock: ZfaVirtualClock(0)));

    expect(outcome.isErr, isTrue);
    expect(compensated, <String>['reserve']);
    final journal = await storage.loadCheckpoints(task.taskId);
    expect(
      journal.firstWhere((entry) => entry.phaseName == 'reserve').status,
      ZfaCheckpointStatus.compensated,
    );
    expect((await storage.loadTask(task.taskId))!.status, ZfaTaskStatus.failed);
  });

  test('a retryable failure resumes only the failed phase', () async {
    final executed = <String>[];
    final storage = InMemoryTaskStorage();
    final registry = ZfaTaskRegistry()
      ..register<Object?, Object?>(
        taskName: 'smoke_retry',
        decodeInitialInput: (wire) => wire['n'],
        buildTask: (input) => _retryTask(input: input, executed: executed),
      );
    final clock = ZfaVirtualClock(0);
    final task = _retryTask(executed: executed);

    final first = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-a',
    ).runOrResume(task, ZfaContext.root(clock: clock));

    // The retryable failure parked the task for a retry instead of
    // compensating the committed phase.
    expect(first.isErr, isTrue);
    expect(executed, <String>['fetch', 'parse']);
    expect(
      (await storage.loadTask(task.taskId))!.status,
      ZfaTaskStatus.waiting,
    );

    // Nothing is due before the backoff elapses.
    final early = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-b',
    ).resumeDue(ZfaContext.root(clock: clock));
    expect(early, isEmpty);
    expect(executed, <String>['fetch', 'parse']);

    clock.advance(const Duration(seconds: 1));
    final resumed = await ZfaTaskRunner(
      storage: storage,
      registry: registry,
      ownerId: 'lane-b',
    ).resumeDue(ZfaContext.root(clock: clock));

    expect(resumed.single.status, ZfaTaskStatus.completed);
    expect(
      executed,
      <String>['fetch', 'parse', 'parse'],
      reason: 'the retry re-runs the failed phase only, never the committed '
          'fetch',
    );
  });

  test('the durable proof is deterministic under a virtual clock', () async {
    final clock = ZfaVirtualClock(7);
    Future<Object?> run() => ZfaTaskRunner(
      storage: InMemoryTaskStorage(),
      ownerId: 'lane-a',
    )
        .runOrResume(
          _task(executed: <String>[], compensated: <String>[]),
          ZfaContext.root(clock: clock),
        )
        .then((result) => result.valueOrNull);

    expect(await run(), await run());
    expect(await run(), 8);
    expect(clock.elapsed, Duration.zero, reason: 'nothing ever moves real time');
  });
''';

  /// The durable fixtures [_kDurableTests] keeps outside `main()`: the
  /// fault-injecting storage double and the two-phase task builder.
  ///
  /// `_KillOnceStorage` throws on the FIRST pending checkpoint write for
  /// `killAt` instead of landing it: that is exactly the state a process crash
  /// leaves behind (the previous phase's committed checkpoint is on disk, the
  /// next phase has not run), and unlike a phase that returns an error it is
  /// not caught by the runner's compensation path.
  static const String _kDurableSupport = r'''
/// A [ZfaTaskStorage] that simulates a process kill at the write-ahead
/// boundary: the first pending checkpoint write for [killAt] throws instead of
/// landing, so the journal keeps exactly the phases that committed before the
/// crash.
final class _KillOnceStorage implements ZfaTaskStorage {
  _KillOnceStorage(this._inner, {required this.killAt});

  final ZfaTaskStorage _inner;
  final String killAt;
  bool _armed = true;

  @override
  Future<void> upsertTask(ZfaTaskRecord record) => _inner.upsertTask(record);

  @override
  Future<ZfaTaskRecord?> loadTask(String taskId) => _inner.loadTask(taskId);

  @override
  Future<bool> tryAcquire(ZfaTaskRecord candidate, {required int nowMillis}) =>
      _inner.tryAcquire(candidate, nowMillis: nowMillis);

  @override
  Future<bool> renewLease({
    required String taskId,
    required String ownerId,
    required int newLeaseExpiresAtMillis,
  }) => _inner.renewLease(
    taskId: taskId,
    ownerId: ownerId,
    newLeaseExpiresAtMillis: newLeaseExpiresAtMillis,
  );

  @override
  Future<bool> updateTaskStatus(
    String taskId,
    ZfaTaskStatus status, {
    required String ownerId,
  }) => _inner.updateTaskStatus(taskId, status, ownerId: ownerId);

  @override
  Future<List<ZfaTaskRecord>> listIncompleteTasks() =>
      _inner.listIncompleteTasks();

  @override
  Future<List<ZfaTaskRecord>> listDueTasks(int nowMillis) =>
      _inner.listDueTasks(nowMillis);

  @override
  Future<bool> recordAttempt({
    required String taskId,
    required String ownerId,
    required int attemptCount,
    required int? nextAttemptAtMillis,
    required Map<String, Object?> lastFailure,
    required int updatedAtMillis,
  }) => _inner.recordAttempt(
    taskId: taskId,
    ownerId: ownerId,
    attemptCount: attemptCount,
    nextAttemptAtMillis: nextAttemptAtMillis,
    lastFailure: lastFailure,
    updatedAtMillis: updatedAtMillis,
  );

  @override
  Future<bool> saveCheckpoint(
    ZfaTaskCheckpoint checkpoint, {
    required String ownerId,
  }) async {
    if (_armed &&
        checkpoint.phaseName == killAt &&
        checkpoint.status == ZfaCheckpointStatus.pending) {
      _armed = false;
      throw StateError('simulated process kill before phase $killAt');
    }
    return _inner.saveCheckpoint(checkpoint, ownerId: ownerId);
  }

  @override
  Future<List<ZfaTaskCheckpoint>> loadCheckpoints(String taskId) =>
      _inner.loadCheckpoints(taskId);

  @override
  Future<void> compactCompletedBefore(int maxRetainedCompleted) =>
      _inner.compactCompletedBefore(maxRetainedCompleted);
}

/// One durable task: `reserve` commits a value, `commit` derives the final
/// answer from it. Both phase bodies record their execution, and `reserve`
/// declares a compensation that records its own run.
ZfaTask<Object?, Object?> _task({
  Object? input = 3,
  required List<String> executed,
  required List<String> compensated,
  bool commitFails = false,
}) => ZfaTask<Object?, Object?>(
  name: 'smoke_durable',
  version: 1,
  input: input,
  extractIdentity: (value) => <String, Object?>{'n': value},
  encodeInitialInput: (value) => <String, Object?>{'n': value},
  decodeFinalOutput: (wire) => wire['n'],
  phases: <ZfaTaskPhase<Object?, Object?>>[
    ZfaTaskPhase<Object?, Object?>(
      name: 'reserve',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('reserve');
        return Result<Object?, AppFailure>.ok((value! as int) + 1);
      },
      compensate: (value, runtime) async {
        compensated.add('reserve');
        return const Result<void, AppFailure>.ok(null);
      },
    ),
    ZfaTaskPhase<Object?, Object?>(
      name: 'commit',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('commit');
        if (commitFails) {
          return Result<Object?, AppFailure>.err(
            AppFailure.policyDenied(message: 'commit refused by the test double'),
          );
        }
        return Result<Object?, AppFailure>.ok((value! as int) * 2);
      },
    ),
  ],
);

/// One retrying durable task: `fetch` commits a value, `parse` fails its
/// first attempt with a retryable failure and succeeds on the retry.
///
/// The shared [executed] log is both the assertion surface and the attempt
/// counter: a task rebuilt by the registry on resume starts a fresh closure,
/// so the phase reads how many times it already ran from the log, never from
/// a captured counter that a resume would reset.
ZfaTask<Object?, Object?> _retryTask({
  Object? input = 4,
  required List<String> executed,
}) => ZfaTask<Object?, Object?>(
  name: 'smoke_retry',
  version: 1,
  input: input,
  extractIdentity: (value) => <String, Object?>{'n': value},
  encodeInitialInput: (value) => <String, Object?>{'n': value},
  decodeFinalOutput: (wire) => wire['n'],
  retryPolicy: ZfaTaskRetryPolicy.linear(
    maxAttempts: 2,
    retryBackoff: const Duration(seconds: 1),
  ),
  phases: <ZfaTaskPhase<Object?, Object?>>[
    ZfaTaskPhase<Object?, Object?>(
      name: 'fetch',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        executed.add('fetch');
        return Result<Object?, AppFailure>.ok((value! as int) + 1);
      },
    ),
    ZfaTaskPhase<Object?, Object?>(
      name: 'parse',
      decodeInput: (wire) => wire['n'],
      encodeInput: (value) => <String, Object?>{'n': value},
      decodeOutput: (wire) => wire['n'],
      encodeOutput: (value) => <String, Object?>{'n': value},
      execute: (value, runtime) async {
        final attempt = executed.where((step) => step == 'parse').length + 1;
        executed.add('parse');
        if (attempt == 1) {
          return Result<Object?, AppFailure>.err(
            AppFailure.network(message: 'transient network failure'),
          );
        }
        return Result<Object?, AppFailure>.ok((value! as int) * 2);
      },
    ),
  ],
);
''';

  /// Runs one `DartFormatter` pass over every emitted Dart file.
  ///
  /// The emitter's output is the verify pin, so a file it writes unformatted
  /// makes the facade's `dart format --set-exit-if-changed` gate and
  /// `self-host verify` mutually exclusive: formatting the tree breaks the pin,
  /// keeping the pin fails the gate (issue #365). The axis factories are
  /// code_builder and already formatted, but `_smokeTest` is assembled from
  /// lines and a capability provider can drift, so the pass is over the whole
  /// map rather than a hand-maintained list of suspects. `pubspec.yaml` is not
  /// Dart and is left untouched.
  static void _formatDartFiles(Map<String, String> files) {
    final formatter = DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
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

  /// The `zorphy_annotation` constraint the emitted facade pubspec pins
  /// (ZFA-002 / issue #116): the curated barrel re-exports the archetype
  /// annotations, which live in `zorphy_annotation`, so the facade depends on
  /// it.
  ///
  /// The manifest carries the pin `zuraffa_core` itself declares, so the facade
  /// can never sit below its kernel. This package's own line is a floor on top
  /// of it: a facade that re-exports the archetype annotations the generator
  /// emitted must not resolve an annotation below the one that emitted them,
  /// and the kernel's pin can trail this generator's line for a release window
  /// (arrrrny/zuraffa_core#342). The intersection decides: when it is exactly
  /// this package's line, that line is emitted with its caret text; when it is
  /// exactly the kernel's pin, that pin is kept verbatim; a partial overlap
  /// emits the intersection itself, so the facade is never below the floor and
  /// never contradicts its kernel. An unsatisfiable pin is kept verbatim: no
  /// emitted constraint can satisfy both, and the facade must not contradict
  /// its own kernel (issue #770).
  String _zorphyAnnotationConstraint(Manifest manifest) {
    final declared = VersionConstraint.parse(
      manifest.zorphyAnnotationConstraint,
    );
    final floor = VersionConstraint.parse(packageZorphyAnnotationConstraint);
    final intersection = declared.intersect(floor);
    if (intersection == floor) return packageZorphyAnnotationConstraint;
    if (intersection == declared || intersection.isEmpty) {
      return manifest.zorphyAnnotationConstraint;
    }
    // Quoted: an unquoted `>=…` is a YAML folded scalar, not a string.
    return "'$intersection'";
  }
}

/// The `package:` scheme an emitted directive URI starts with.
const String _kPackageScheme = "'package:";
