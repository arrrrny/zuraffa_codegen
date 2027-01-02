// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
/// The Layer 3 capability-axis factory (ZCG-011 / issue #110).
///
/// [CapabilityFactory] emits the twelve `Service -> Provider`
/// implementations for Layer 3 (`package:zuraffa`):
/// - `lib/src/data/providers/system_clock_provider.dart`
/// - `lib/src/data/providers/virtual_clock_provider.dart`
/// - `lib/src/data/providers/uuid_random_id_provider.dart`
/// - `lib/src/data/providers/seeded_random_id_provider.dart`
/// - `lib/src/data/providers/sha256_crypto_hash_provider.dart`
/// - `lib/src/data/providers/map_i18n_provider.dart`
/// - `lib/src/data/providers/in_memory_session_provider.dart`
/// - `lib/src/data/providers/persisted_session_provider.dart`
/// - `lib/src/data/providers/process_idempotency_owner_provider.dart`
/// - `lib/src/data/providers/clock_scheduler_provider.dart`
/// - `lib/src/data/providers/in_memory_key_value_store_provider.dart`
/// - `lib/src/data/providers/file_key_value_store_provider.dart`
///
/// Each provider is a `final class` implementing its Layer 1 service interface
/// (`ClockService`, `RandomIdService`, `CryptoHashService`, `I18nService`,
/// `SessionService`, `IdempotencyOwnerService`, `SchedulerService`,
/// `KeyValueStore`) with a deterministic test double and a production variant.
///
/// The manifest speaks capability names; [capabilityProviders] is the single
/// translation from a name to the providers it emits, and
/// [providerDependencies] the translation to the external packages those
/// providers import. The facade's pubspec is derived from what the emitted
/// files actually import, never from a static list.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and each provider imports only `package:zuraffa_core` plus the single external
/// driver package it needs (`uuid`, `crypto`) — no cross-factory imports (leaf axis).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

import 'package:zuraffa_codegen/src/self_host/capability_clock_identity_members.dart';
import 'package:zuraffa_codegen/src/self_host/capability_key_value_store_members.dart';
import 'package:zuraffa_codegen/src/self_host/capability_localization_members.dart';
import 'package:zuraffa_codegen/src/self_host/capability_session_store_members.dart';
import 'package:pub_semver/pub_semver.dart';

/// The twelve capability providers Layer 3 emits.
enum CapabilityProvider {
  /// System wall-clock provider.
  systemClock,

  /// Deterministic virtual clock provider.
  virtualClock,

  /// UUID v4 random ID provider.
  uuidRandomId,

  /// Seeded deterministic random ID provider.
  seededRandomId,

  /// SHA-256 crypto hash provider.
  sha256CryptoHash,

  /// In-memory map i18n provider.
  mapI18n,

  /// Volatile in-memory session provider.
  inMemorySession,

  /// Persistent session provider.
  persistedSession,

  /// Stable per-process idempotency owner identity.
  processIdempotencyOwner,

  /// Clock-backed scheduler, with no real `Timer`.
  clockScheduler,

  /// Volatile in-memory key/value store.
  inMemoryKeyValueStore,

  /// JSONL-backed key/value store over the emitted rows seam.
  fileKeyValueStore,
}

/// The deterministic Layer 3 capability factory (ZCG-011 / issue #110).
final class CapabilityFactory {
  /// Creates a capability factory.
  const CapabilityFactory();

  /// Capability name → the providers that implement it.
  ///
  /// This map is the only set of capabilities a manifest may declare. It exists
  /// because the two sides had drifted: the manifest listed nine capabilities
  /// of which six had no emitter (`secure_storage`, `biometrics`, `share`,
  /// `clipboard`, `app_update`, `device`, `mcp`), while three emittable ones
  /// (`clock`, `random_id`, `crypto_hash`) were never declared — so the facade
  /// shipped providers nobody asked for and silently dropped capabilities
  /// somebody did.
  static const Map<String, List<CapabilityProvider>> capabilityProviders =
      <String, List<CapabilityProvider>>{
        'clock': <CapabilityProvider>[
          CapabilityProvider.systemClock,
          CapabilityProvider.virtualClock,
        ],
        'crypto_hash': <CapabilityProvider>[
          CapabilityProvider.sha256CryptoHash,
        ],
        'i18n': <CapabilityProvider>[CapabilityProvider.mapI18n],
        'random_id': <CapabilityProvider>[
          CapabilityProvider.seededRandomId,
          CapabilityProvider.uuidRandomId,
        ],
        'session': <CapabilityProvider>[
          CapabilityProvider.inMemorySession,
          CapabilityProvider.persistedSession,
        ],
        'idempotency_owner': <CapabilityProvider>[
          CapabilityProvider.processIdempotencyOwner,
        ],
        'scheduler': <CapabilityProvider>[CapabilityProvider.clockScheduler],
        'key_value_store': <CapabilityProvider>[
          CapabilityProvider.inMemoryKeyValueStore,
          CapabilityProvider.fileKeyValueStore,
        ],
      };

  /// The capability names this factory can emit, sorted.
  static List<String> get capabilityNames =>
      capabilityProviders.keys.toList()..sort();

  /// The external runtime package each provider imports, if any.
  ///
  /// The dependency side of [capabilityProviders]:
  /// [CapabilityProvider.uuidRandomId] imports `uuid` and
  /// [CapabilityProvider.sha256CryptoHash] imports `crypto`; every other
  /// provider imports only `package:zuraffa_core`. This is the
  /// provider→external-package contract used by tests and validation, not the
  /// pubspec source: the facade's pubspec is derived from what the emitted
  /// files actually import, so a narrowed manifest never declares a dependency
  /// no emitted file imports (the issue #128 dependency gate).
  static const Map<CapabilityProvider, String> providerDependencies =
      <CapabilityProvider, String>{
        CapabilityProvider.uuidRandomId: 'uuid',
        CapabilityProvider.sha256CryptoHash: 'crypto',
      };

  /// The external runtime packages [providers] import, sorted by name.
  static List<String> dependenciesOf(List<CapabilityProvider> providers) {
    final names = <String>{};
    for (final provider in providers) {
      final dependency = providerDependencies[provider];
      if (dependency != null) names.add(dependency);
    }
    return names.toList()..sort();
  }

  /// Resolves [capabilities] to their providers, failing closed on an unknown
  /// name — a declared capability without an emitter is a manifest bug, not an
  /// empty emission.
  static List<CapabilityProvider> resolve(List<String> capabilities) {
    final providers = <CapabilityProvider>{};
    for (final name in capabilities) {
      final resolved = capabilityProviders[name];
      if (resolved == null) {
        throw ArgumentError.value(
          name,
          'capabilities',
          'no emitter for this capability; the emittable set is '
              '${capabilityNames.join(', ')}',
        );
      }
      providers.addAll(resolved);
    }
    return providers.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  /// Plans the capability provider files for [capabilities] (or an explicit
  /// [providers] list) in sorted path order.
  ///
  /// Pass at most one of the two: [capabilities] are resolved through
  /// [capabilityProviders], so a provider list alongside them is ambiguous and
  /// fails closed with an [ArgumentError]. With neither, every provider is
  /// emitted.
  List<FileOperation> emit({
    required String coreVersion,
    List<CapabilityProvider>? providers,
    List<String>? capabilities,
  }) {
    if (providers != null && capabilities != null) {
      throw ArgumentError(
        'pass either providers or capabilities, not both: capabilities are '
        'resolved through CapabilityFactory.capabilityProviders, so a provider '
        'list alongside them is ambiguous',
      );
    }
    final resolved = capabilities == null
        ? (providers ?? CapabilityProvider.values)
        : CapabilityFactory.resolve(capabilities);
    return _emitProviders(coreVersion: coreVersion, providers: resolved);
  }

  /// Plans the provider files for an already-resolved [providers] list.
  List<FileOperation> _emitProviders({
    required String coreVersion,
    required List<CapabilityProvider> providers,
  }) {
    final files = <String, String>{
      for (final provider in providers)
        'lib/src/data/providers/${_moduleStem(provider)}.dart': _emitProvider(
          coreVersion,
          provider,
        ),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [provider].
  String _moduleStem(CapabilityProvider provider) => switch (provider) {
    CapabilityProvider.systemClock => 'system_clock_provider',
    CapabilityProvider.virtualClock => 'virtual_clock_provider',
    CapabilityProvider.uuidRandomId => 'uuid_random_id_provider',
    CapabilityProvider.seededRandomId => 'seeded_random_id_provider',
    CapabilityProvider.sha256CryptoHash => 'sha256_crypto_hash_provider',
    CapabilityProvider.mapI18n => 'map_i18n_provider',
    CapabilityProvider.inMemorySession => 'in_memory_session_provider',
    CapabilityProvider.persistedSession => 'persisted_session_provider',
    CapabilityProvider.processIdempotencyOwner =>
      'process_idempotency_owner_provider',
    CapabilityProvider.clockScheduler => 'clock_scheduler_provider',
    CapabilityProvider.inMemoryKeyValueStore =>
      'in_memory_key_value_store_provider',
    CapabilityProvider.fileKeyValueStore => 'file_key_value_store_provider',
  };

  /// The class name for [provider].
  String _className(CapabilityProvider provider) => switch (provider) {
    CapabilityProvider.systemClock => 'SystemClockProvider',
    CapabilityProvider.virtualClock => 'VirtualClockProvider',
    CapabilityProvider.uuidRandomId => 'UuidRandomIdProvider',
    CapabilityProvider.seededRandomId => 'SeededRandomIdProvider',
    CapabilityProvider.sha256CryptoHash => 'Sha256CryptoHashProvider',
    CapabilityProvider.mapI18n => 'MapI18nProvider',
    CapabilityProvider.inMemorySession => 'InMemorySessionProvider',
    CapabilityProvider.persistedSession => 'PersistedSessionProvider',
    CapabilityProvider.processIdempotencyOwner =>
      'ProcessIdempotencyOwnerProvider',
    CapabilityProvider.clockScheduler => 'ClockSchedulerProvider',
    CapabilityProvider.inMemoryKeyValueStore => 'InMemoryKeyValueStoreProvider',
    CapabilityProvider.fileKeyValueStore => 'FileKeyValueStoreProvider',
  };

  /// The Layer 1 service interface implemented by [provider].
  String _serviceInterface(CapabilityProvider provider) => switch (provider) {
    CapabilityProvider.systemClock ||
    CapabilityProvider.virtualClock => 'ClockService',
    CapabilityProvider.uuidRandomId ||
    CapabilityProvider.seededRandomId => 'RandomIdService',
    CapabilityProvider.sha256CryptoHash => 'CryptoHashService',
    CapabilityProvider.mapI18n => 'I18nService',
    CapabilityProvider.inMemorySession ||
    CapabilityProvider.persistedSession => 'SessionService',
    CapabilityProvider.processIdempotencyOwner => 'IdempotencyOwnerService',
    CapabilityProvider.clockScheduler => 'SchedulerService',
    CapabilityProvider.inMemoryKeyValueStore ||
    CapabilityProvider.fileKeyValueStore => 'KeyValueStore',
  };

  /// Emits one `final class <ClassName> implements <Service>` with real bodies.
  String _emitProvider(String coreVersion, CapabilityProvider provider) {
    final className = _className(provider);
    final service = _serviceInterface(provider);
    final spec = Library((lib) {
      lib.directives.addAll(_imports(coreVersion, provider));
      if (provider == CapabilityProvider.fileKeyValueStore) {
        lib.body.addAll(_fileRowsTypedefs());
      }
      lib.body.add(
        Class((b) {
          b
            ..name = className
            ..modifier = ClassModifier.final$
            ..implements.add(refer(service, _serviceCoreUrl(coreVersion, provider)))
            ..docs.add(
              '/// Layer 3 `$className` capability provider (ZCG-011).'
              '${_extraDocs(provider)}',
            );
          _configureMembers(b, provider);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// The provider-specific doc lines appended to the emitted class doc.
  String _extraDocs(CapabilityProvider provider) => switch (provider) {
    CapabilityProvider.mapI18n =>
      '\n'
          '///\n'
          '/// [messages] seeds the base catalog and is copied, never held\n'
          '/// by reference. [t] interpolates `{name}` placeholders from\n'
          '/// [params]; [plural] selects the CLDR category template\n'
          '/// `<key>.<category>` (falling back to `<key>.other`, then\n'
          '/// [key]); [applyOverlay] merges an OTA patch into the catalog\n'
          '/// and publishes it on [overlayUpdates].',
    CapabilityProvider.persistedSession =>
      '\n'
          '///\n'
          '/// [tokens] seeds the session and is copied, never held by\n'
          '/// reference. [store] is the durable backing seam: [write],\n'
          '/// [clear] and [hydrate] are serialized through one queue, so\n'
          '/// they settle in call order. [KeyValueStore] has no delete,\n'
          '/// so a `null` write is a tombstone and [hydrate] reads\n'
          '/// `Ok(null)` as absent. [settled] waits for the queue and\n'
          '/// [takeFailure] reports the first rejected mutation;\n'
          '/// [failedTombstones] exposes the tombstones still pending\n'
          '/// retry and [dispose] drains the queue.',
    CapabilityProvider.processIdempotencyOwner =>
      '\n'
          '///\n'
          '/// [ownerId] is this process\'s identity — `<host>-<pid>-<bootId>`.\n'
          '/// A durable lease is renewed only when its record carries this id,\n'
          '/// so it must be stable for the process\'s whole life and distinct\n'
          '/// across processes; pass [ownerId] to override it in tests.\n'
          '///\n'
          '/// The boot id is resolved by ONE ladder (procfs, the macOS boot\n'
          '/// session UUID, then a single per-isolate fallback) shared with\n'
          '/// every other consumer of this capability in the same isolate,\n'
          '/// so two derivations cannot disagree on a host without procfs.\n'
          '/// [resolveBootId] is that ladder with its platform inputs\n'
          '/// injectable, so a test exercises every branch on any host.\n'
          '///\n'
          '/// VM-only: reads `dart:io` ([Platform], [pid], [File]), so a web\n'
          '/// build cannot compile this provider; keep it out of a web\n'
          '/// manifest\'s capability list.',
    CapabilityProvider.clockScheduler =>
      '\n'
          '///\n'
          '/// Every wait goes through [ClockService], never a real `Timer`: a\n'
          '/// virtual clock in a test makes [schedule] and [tick] fire exactly\n'
          '/// when time is advanced, with zero wall-clock waits.',
    CapabilityProvider.inMemoryKeyValueStore =>
      '\n'
          '///\n'
          '/// Volatile: entries live in a map for the provider\'s lifetime and\n'
          '/// [watch] publishes each write to that key\'s subscribers.',
    CapabilityProvider.fileKeyValueStore =>
      '\n'
          '///\n'
          '/// Every entry is a row persisted through the rows seam: [rows] is\n'
          '/// `PersistentStoreRows.rows` and [put] is `PersistentStoreRows.put`,\n'
          '/// so the host wires the append-only JSONL driver without this axis\n'
          '/// importing the persistence axis.\n'
          '///\n'
          '/// The replayed rows are cached per instance: this instance\'s own\n'
          '/// writes update the cache in place, serialized so disk order\n'
          '/// matches the cache and the watcher notifications, and [refresh]\n'
          '/// drops it; a write from another instance or process over the\n'
          '/// same collection is invisible until [refresh] is called.\n'
          '///\n'
          '/// [watch] retains at most [_maxWatchers] signals in watch order:\n'
          '/// beyond that the least-recently-watched key is evicted and its\n'
          '/// signal freezes at the last value published to it. A warm\n'
          '/// cache seeds the signal synchronously, and re-watching a key\n'
          '/// resyncs its signal from the cache; [dispose] releases every\n'
          '/// retained signal.',
    _ => '',
  };

  /// The rows-seam signatures the file-backed key/value store consumes.
  ///
  /// Declared here instead of importing `../persistence/persistent_rows.dart`:
  /// the capability axis must compile alone (`--axes capability`), and a
  /// cross-axis import would leave that emitted tree with a dangling URI. The
  /// host passes `PersistentStoreRows.rows` / `.put`, so the seam is reused
  /// without the axes depending on each other.
  List<TypeDef> _fileRowsTypedefs() => [
    TypeDef(
      (t) => t
        ..name = 'FileRowsReader'
        ..definition = refer(
          'Future<List<Map<String, Object?>>> Function(String collection)',
        ),
    ),
    TypeDef(
      (t) => t
        ..name = 'FileRowsWriter'
        ..definition = refer(
          'Future<void> Function('
          'String collection, Object key, Map<String, Object?> row)',
        ),
    ),
  ];

  /// The import directives [provider] needs — only what it uses, so the emitted
  /// output carries no `unused_import`.
  List<Directive> _imports(String coreVersion, CapabilityProvider provider) => [
    if (provider == CapabilityProvider.systemClock ||
        provider == CapabilityProvider.virtualClock ||
        provider == CapabilityProvider.clockScheduler ||
        provider == CapabilityProvider.mapI18n ||
        provider == CapabilityProvider.persistedSession ||
        provider == CapabilityProvider.fileKeyValueStore)
      Directive.import('dart:async'),
    if (provider == CapabilityProvider.processIdempotencyOwner)
      Directive.import('dart:io'),
    if (provider == CapabilityProvider.seededRandomId)
      Directive.import('dart:math'),
    ..._coreImports(coreVersion, provider),
    if (provider == CapabilityProvider.uuidRandomId)
      Directive.import('package:uuid/uuid.dart'),
    if (provider == CapabilityProvider.sha256CryptoHash)
      Directive.import('package:crypto/crypto.dart', as: 'crypto'),
  ];

  /// The core import directives for one provider.
  ///
  /// Web-safe providers consume the kernel through `runtime.dart` (and
  /// `durable.dart` for the persistent ones, which need `ZfaModule`/`ZfaStore`)
  /// instead of the umbrella — the umbrella re-exports `zuraffa_bootstrap`,
  /// which is native, so an umbrella import would leak `dart:ffi` into the
  /// facade web barrel (issue #2763 / :43). `processIdempotencyOwner` is
  /// native (`dart:io`) and keeps the umbrella; `barrel_factory` excludes it
  /// from the web barrel. The gate falls back to the umbrella for core
  /// versions before `durable.dart` shipped (dev.68), so the pre-barrel
  /// goldens stay byte-identical.
  List<Directive> _coreImports(String coreVersion, CapabilityProvider provider) {
    final webSafeCore = _isWebSafeCore(coreVersion, provider);
    if (!webSafeCore) {
      return [Directive.import(_zuraffaCoreUrl)];
    }
    final persistent = provider == CapabilityProvider.persistedSession ||
        provider == CapabilityProvider.fileKeyValueStore;
    return [
      Directive.import('package:zuraffa_core/runtime.dart'),
      if (persistent) Directive.import('package:zuraffa_core/durable.dart'),
    ];
  }

  /// The barrel a web-safe provider imports its service interface from.
  ///
  /// The capability interfaces live in `runtime.dart`'s `zfa_services`, so a
  /// web-safe provider implements them from there; the native owner and
  /// pre-`dev.68` cores keep the umbrella so the file has one core import.
  String _serviceCoreUrl(String coreVersion, CapabilityProvider provider) =>
      _isWebSafeCore(coreVersion, provider)
          ? 'package:zuraffa_core/runtime.dart'
          : _zuraffaCoreUrl;

  /// Whether [provider] may consume the kernel through `runtime`/`durable`
  /// rather than the umbrella on [coreVersion].
  bool _isWebSafeCore(String coreVersion, CapabilityProvider provider) =>
      Version.parse(coreVersion) >= Version.parse('8.0.0-dev.68') &&
      provider != CapabilityProvider.processIdempotencyOwner;

  /// Adds the fields, constructor, and override methods for [provider].
  void _configureMembers(ClassBuilder b, CapabilityProvider provider) {
    switch (provider) {
      case CapabilityProvider.systemClock:
        b.configureSystemClock();
      case CapabilityProvider.virtualClock:
        b.configureVirtualClock();
      case CapabilityProvider.uuidRandomId:
        b.configureUuidRandomId();
      case CapabilityProvider.seededRandomId:
        b.configureSeededRandomId();
      case CapabilityProvider.sha256CryptoHash:
        b.configureSha256CryptoHash();
      case CapabilityProvider.mapI18n:
        b.configureMapI18n();
      case CapabilityProvider.inMemorySession:
        b.configureInMemorySession();
      case CapabilityProvider.persistedSession:
        b.configurePersistedSession();
      case CapabilityProvider.processIdempotencyOwner:
        b.configureProcessIdempotencyOwner();
      case CapabilityProvider.clockScheduler:
        b.configureClockScheduler();
      case CapabilityProvider.inMemoryKeyValueStore:
        b.configureInMemoryKeyValueStore();
      case CapabilityProvider.fileKeyValueStore:
        b.configureFileKeyValueStore();
    }
  }

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
