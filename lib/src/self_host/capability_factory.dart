/// The Layer 3 capability-axis factory (ZCG-011 / issue #110).
///
/// [CapabilityFactory] emits the twelve `Service -> Provider`
/// implementations for Layer 3 (`package:zuraffa`):
/// - `lib/src/capabilities/system_clock_provider.dart`
/// - `lib/src/capabilities/virtual_clock_provider.dart`
/// - `lib/src/capabilities/uuid_random_id_provider.dart`
/// - `lib/src/capabilities/seeded_random_id_provider.dart`
/// - `lib/src/capabilities/sha256_crypto_hash_provider.dart`
/// - `lib/src/capabilities/map_i18n_provider.dart`
/// - `lib/src/capabilities/in_memory_session_provider.dart`
/// - `lib/src/capabilities/persisted_session_provider.dart`
/// - `lib/src/capabilities/process_idempotency_owner_provider.dart`
/// - `lib/src/capabilities/clock_scheduler_provider.dart`
/// - `lib/src/capabilities/in_memory_key_value_store_provider.dart`
/// - `lib/src/capabilities/file_key_value_store_provider.dart`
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
        'lib/src/capabilities/${_moduleStem(provider)}.dart': _emitProvider(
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
      lib.directives.addAll(_imports(provider));
      if (provider == CapabilityProvider.fileKeyValueStore) {
        lib.body.addAll(_fileRowsTypedefs());
      }
      lib.body.add(
        Class((b) {
          b
            ..name = className
            ..modifier = ClassModifier.final$
            ..implements.add(refer(service, _zuraffaCoreUrl))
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
          '/// [t] accepts [params] for interface parity but does not\n'
          '/// interpolate it; this minimal map double returns the raw\n'
          '/// template (or [key] when unmapped).',
    CapabilityProvider.persistedSession =>
      '\n'
          '///\n'
          '/// [tokens] seeds the session and is copied, never held by\n'
          '/// reference. [store] is the durable backing seam: a [write] is\n'
          '/// persisted through it before the snapshot observes it, and\n'
          '/// [hydrate] reloads the seeded keys. [KeyValueStore] has no\n'
          '/// delete, so a `null` write is a tombstone and [hydrate] reads\n'
          '/// `Ok(null)` as absent.',
    CapabilityProvider.processIdempotencyOwner =>
      '\n'
          '///\n'
          '/// [ownerId] is this process\'s identity — `<host>-<pid>-<bootId>`.\n'
          '/// A durable lease is renewed only when its record carries this id,\n'
          '/// so it must be stable for the process\'s whole life and distinct\n'
          '/// across processes; pass [ownerId] to override it in tests.\n'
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
          '/// The replayed rows are cached per instance and dropped by this\n'
          '/// instance\'s own writes and by [refresh]; a write from another\n'
          '/// instance or process over the same collection is invisible until\n'
          '/// [refresh] is called.\n'
          '///\n'
          '/// [watch] retains at most [_maxWatchers] signals in watch order:\n'
          '/// beyond that the least-recently-watched key is evicted and its\n'
          '/// signal freezes at the last value published to it.',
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
  List<Directive> _imports(CapabilityProvider provider) => [
    if (provider == CapabilityProvider.systemClock ||
        provider == CapabilityProvider.virtualClock ||
        provider == CapabilityProvider.clockScheduler ||
        provider == CapabilityProvider.persistedSession ||
        provider == CapabilityProvider.fileKeyValueStore)
      Directive.import('dart:async'),
    if (provider == CapabilityProvider.processIdempotencyOwner)
      Directive.import('dart:io'),
    if (provider == CapabilityProvider.seededRandomId)
      Directive.import('dart:math'),
    Directive.import(_zuraffaCoreUrl),
    if (provider == CapabilityProvider.uuidRandomId)
      Directive.import('package:uuid/uuid.dart'),
    if (provider == CapabilityProvider.sha256CryptoHash)
      Directive.import('package:crypto/crypto.dart', as: 'crypto'),
  ];

  /// Adds the fields, constructor, and override methods for [provider].
  void _configureMembers(ClassBuilder b, CapabilityProvider provider) {
    switch (provider) {
      case CapabilityProvider.systemClock:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.addAll([
            _method('now', 'return DateTime.now();', returnType: 'DateTime'),
            _method(
              'sleep',
              'return Future<void>.delayed(duration);',
              returnType: 'Future<void>',
              params: [(name: 'duration', type: 'Duration')],
            ),
          ]);
      case CapabilityProvider.virtualClock:
        b
          ..fields.add(
            Field(
              (f) => f
                ..name = '_nowMs'
                ..modifier = FieldModifier.final$
                ..type = refer('int'),
            ),
          )
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'nowMs'
                      ..type = refer('int'),
                  ),
                )
                ..initializers.add(refer('_nowMs').assign(refer('nowMs')).code),
            ),
          )
          ..methods.addAll([
            _method(
              'now',
              'return DateTime.fromMillisecondsSinceEpoch(_nowMs);',
              returnType: 'DateTime',
            ),
            _method(
              'sleep',
              'return Future<void>.value();',
              returnType: 'Future<void>',
              params: [(name: 'duration', type: 'Duration')],
            ),
          ]);
      case CapabilityProvider.uuidRandomId:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _method(
              'nextId',
              'return const Uuid().v4();',
              returnType: 'String',
            ),
          );
      case CapabilityProvider.seededRandomId:
        b
          ..fields.add(
            Field(
              (f) => f
                ..name = '_random'
                ..modifier = FieldModifier.final$
                ..type = refer('Random'),
            ),
          )
          ..constructors.add(
            Constructor(
              (c) => c
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'seed'
                      ..type = refer('int'),
                  ),
                )
                ..initializers.add(
                  refer('_random')
                      .assign(refer('Random').call([refer('seed')]))
                      .code,
                ),
            ),
          )
          ..methods.add(
            _method(
              'nextId',
              'return _random.nextInt(1 << 32).toRadixString(16).padLeft(8, \'0\');',
              returnType: 'String',
            ),
          );
      case CapabilityProvider.sha256CryptoHash:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _method(
              'sha256',
              'return crypto.sha256.convert(bytes).toString();',
              returnType: 'String',
              params: [(name: 'bytes', type: 'List<int>')],
            ),
          );
      case CapabilityProvider.mapI18n:
        b
          ..fields.add(
            Field(
              (f) => f
                ..name = '_messages'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, String>'),
            ),
          )
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'messages'
                      ..type = refer('Map<String, String>'),
                  ),
                )
                ..initializers.add(
                  refer('_messages').assign(refer('messages')).code,
                ),
            ),
          )
          ..methods.addAll([
            _method(
              'activeLocale',
              'return \'en\';',
              returnType: 'String',
              getter: true,
            ),
            _method(
              't',
              'return _messages[key] ?? key;',
              returnType: 'String',
              params: [(name: 'key', type: 'String')],
              optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
            ),
          ]);
      case CapabilityProvider.inMemorySession:
        b
          ..fields.add(
            Field(
              (f) => f
                ..name = '_tokens'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, Object?>'),
            ),
          )
          ..constructors.add(
            Constructor(
              (c) => c
                ..initializers.add(
                  refer('_tokens').assign(literalMap(<String, Object?>{})).code,
                ),
            ),
          )
          ..methods.addAll(_sessionMethods());
      case CapabilityProvider.persistedSession:
        b
          ..fields.addAll([
            Field(
              (f) => f
                ..name = '_tokens'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, Object?>'),
            ),
            Field(
              (f) => f
                ..name = '_store'
                ..modifier = FieldModifier.final$
                ..type = refer('KeyValueStore?'),
            ),
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'tokens'
                      ..type = refer('Map<String, Object?>'),
                  ),
                )
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'store'
                      ..named = true
                      ..type = refer('KeyValueStore?'),
                  ),
                )
                ..initializers.add(
                  Code('_tokens = <String, Object?>{...tokens}'),
                )
                ..initializers.add(refer('_store').assign(refer('store')).code),
            ),
          )
          ..methods.addAll([
            ..._sessionMethods(persist: true),
            _method(
              '_persist',
              'final result = await store.write(key, value);\n'
                  'if (result.isOk) {\n'
                  '  _tokens[key] = value;\n'
                  '}',
              returnType: 'Future<void>',
              params: [
                (name: 'store', type: 'KeyValueStore'),
                (name: 'key', type: 'String'),
                (name: 'value', type: 'Object?'),
              ],
              override: false,
              modifier: MethodModifier.async,
              docs: [
                '/// Persists [key] first, then publishes it to the snapshot.',
                '///',
                '/// A rejected durable write leaves [read] at the previous',
                '/// value, so a failed persist is never mistaken for a',
                '/// successful one.',
              ],
            ),
            _method(
              '_clearStore',
              'for (final key in keys) {\n'
                  '  await store.write(key, null);\n'
                  '}',
              returnType: 'Future<void>',
              params: [
                (name: 'store', type: 'KeyValueStore'),
                (name: 'keys', type: 'List<String>'),
              ],
              override: false,
              modifier: MethodModifier.async,
              docs: [
                '/// Retires [keys] from [store] with a `null` tombstone.',
                '///',
                '/// [KeyValueStore] has no delete, so a `null` write is the',
                '/// tombstone [hydrate] reads as absent. The writes are',
                '/// sequenced, never dropped: each is awaited before the next.',
              ],
            ),
            _method(
              'hydrate',
              'final store = _store;\n'
                  'if (store == null) {\n'
                  '  return;\n'
                  '}\n'
                  'for (final key in _tokens.keys.toList()) {\n'
                  '  final result = await store.read(key);\n'
                  '  if (result.isErr) {\n'
                  '    continue;\n'
                  '  }\n'
                  '  final value = result.valueOrNull;\n'
                  '  if (value == null) {\n'
                  '    _tokens.remove(key);\n'
                  '  } else {\n'
                  '    _tokens[key] = value;\n'
                  '  }\n'
                  '}',
              returnType: 'Future<void>',
              modifier: MethodModifier.async,
              override: false,
              docs: [
                '/// Reloads every key the snapshot knows from [store].',
                '///',
                '/// [KeyValueStore] cannot list keys, so a persisted key',
                '/// absent from the seed (and never written since) cannot be',
                '/// discovered here. `Ok(null)` is a tombstone, not a value:',
                '/// it removes the key instead of overwriting a seed with',
                '/// `null`.',
              ],
            ),
          ]);
      case CapabilityProvider.processIdempotencyOwner:
        b
          ..fields.addAll([
            Field(
              (f) => f
                ..name = 'ownerId'
                ..modifier = FieldModifier.final$
                ..type = refer('String')
                ..annotations.add(refer('override')),
            ),
            Field(
              (f) => f
                ..name = '_fallbackBootId'
                ..modifier = FieldModifier.final$
                ..static = true
                ..type = refer('String')
                ..assignment = Code(
                  'DateTime.now().microsecondsSinceEpoch.toRadixString(16)',
                ),
            ),
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'ownerId'
                      ..named = true
                      ..type = refer('String?'),
                  ),
                )
                ..initializers.add(
                  Code(
                    "ownerId = ownerId ?? '\${Platform.localHostname}-\$pid-\${_bootId()}'",
                  ),
                ),
            ),
          )
          ..methods.add(
            _method(
              '_bootId',
              "final procBootId = File('/proc/sys/kernel/random/boot_id');\n"
                  'if (procBootId.existsSync()) {\n'
                  '  return procBootId.readAsStringSync().trim();\n'
                  '}\n'
                  'return _fallbackBootId;',
              returnType: 'String',
              override: false,
              static: true,
            ),
          );
      case CapabilityProvider.clockScheduler:
        b
          ..fields.add(
            Field(
              (f) => f
                ..name = '_clock'
                ..modifier = FieldModifier.final$
                ..type = refer('ClockService'),
            ),
          )
          ..constructors.add(
            Constructor(
              (c) => c
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = '_clock'
                      ..toThis = true,
                  ),
                ),
            ),
          )
          ..methods.addAll([
            _method(
              'schedule',
              'final cancellation = CancellationToken();\n'
                  'unawaited(\n'
                  '  _fireAfter(delay, cancellation, fire).catchError(\n'
                  '    (Object error, StackTrace stackTrace) =>\n'
                  '        Zone.current.handleUncaughtError(error, stackTrace),\n'
                  '  ),\n'
                  ');\n'
                  'return cancellation;',
              returnType: 'ZfaCancellation',
              params: [
                (name: 'delay', type: 'Duration'),
                (name: 'fire', type: 'void Function()'),
              ],
            ),
            _method(
              '_fireAfter',
              'if (cancellation.isCancelled) {\n'
                  '  return;\n'
                  '}\n'
                  'await Future.any<void>(<Future<void>>[\n'
                  '  _clock.sleep(delay),\n'
                  '  cancellation.onCancel,\n'
                  ']);\n'
                  'if (cancellation.isCancelled) {\n'
                  '  return;\n'
                  '}\n'
                  'fire();',
              returnType: 'Future<void>',
              params: [
                (name: 'delay', type: 'Duration'),
                (name: 'cancellation', type: 'CancellationToken'),
                (name: 'fire', type: 'void Function()'),
              ],
              docs: [
                '/// Fires [fire] after [delay], unless [cancellation] fires first.',
                '///',
                '/// The pre-check short-circuits an already-cancelled token, but a',
                '/// token that is NOT cancelled accumulates one `onCancel`',
                '/// completer per call: the kernel offers no public way to',
                '/// withdraw one (`addCancelListener` is `@internal`), and',
                '/// `Future.any` leaves the losing `_clock.sleep` future pending',
                '/// until the clock advances. Both are bounded by the number of',
                '/// fires, never by the delay.',
              ],
              override: false,
              modifier: MethodModifier.async,
            ),
            _method(
              'tick',
              'while (true) {\n'
                  '  await _clock.sleep(period);\n'
                  '  yield _clock.now();\n'
                  '}',
              returnType: 'Stream<DateTime>',
              params: [(name: 'period', type: 'Duration')],
              modifier: MethodModifier.asyncStar,
            ),
          ]);
      case CapabilityProvider.inMemoryKeyValueStore:
        b
          ..fields.addAll([
            Field(
              (f) => f
                ..name = '_values'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, Object?>')
                ..assignment = literalMap(<String, Object?>{}).code,
            ),
            Field(
              (f) => f
                ..name = '_watchers'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, ZfaSignal<Object?>>')
                ..assignment = literalMap(<String, Object?>{}).code,
            ),
          ])
          ..methods.addAll([
            _method(
              'read',
              'return Result<Object?, AppFailure>.ok(_values[key]);',
              returnType: 'Future<Result<Object?, AppFailure>>',
              params: [(name: 'key', type: 'String')],
              modifier: MethodModifier.async,
            ),
            _method(
              'write',
              '_values[key] = value;\n'
                  '_watchers[key]?.value = value;\n'
                  'return Result<void, AppFailure>.ok(null);',
              returnType: 'Future<Result<void, AppFailure>>',
              params: [
                (name: 'key', type: 'String'),
                (name: 'value', type: 'Object?'),
              ],
              modifier: MethodModifier.async,
            ),
            _method(
              'watch',
              'return _watchers.putIfAbsent(\n'
                  '  key,\n'
                  '  () => ZfaSignal<Object?>(this, _values[key]),\n'
                  ');',
              returnType: 'ZfaSignal<Object?>',
              params: [(name: 'key', type: 'String')],
            ),
          ]);
      case CapabilityProvider.fileKeyValueStore:
        b
          ..fields.addAll([
            Field(
              (f) => f
                ..name = 'rows'
                ..modifier = FieldModifier.final$
                ..type = refer('FileRowsReader'),
            ),
            Field(
              (f) => f
                ..name = 'put'
                ..modifier = FieldModifier.final$
                ..type = refer('FileRowsWriter'),
            ),
            Field(
              (f) => f
                ..name = 'collection'
                ..modifier = FieldModifier.final$
                ..type = refer('String'),
            ),
            Field(
              (f) => f
                ..name = '_watchers'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, ZfaSignal<Object?>>')
                ..assignment = literalMap(<String, Object?>{}).code,
            ),
            Field(
              (f) => f
                ..name = '_writes'
                ..modifier = FieldModifier.final$
                ..type = refer('Map<String, int>')
                ..assignment = literalMap(<String, Object?>{}).code,
            ),
            Field(
              (f) => f
                ..name = '_cache'
                ..type = refer('Map<String, Object?>?'),
            ),
            Field(
              (f) => f
                ..name = '_revision'
                ..type = refer('int')
                ..assignment = Code('0'),
            ),
            Field(
              (f) => f
                ..name = '_maxWatchers'
                ..docs.add(
                  '/// The watcher bound: beyond it the least-recently-watched\n'
                  '/// key is evicted and its signal freezes at its last value.',
                )
                ..modifier = FieldModifier.constant
                ..static = true
                ..type = refer('int')
                ..assignment = Code('64'),
            ),
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..optionalParameters.addAll([
                  Parameter(
                    (p) => p
                      ..name = 'rows'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
                  Parameter(
                    (p) => p
                      ..name = 'put'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
                  Parameter(
                    (p) => p
                      ..name = 'collection'
                      ..named = true
                      ..toThis = true
                      ..defaultTo = literalString('key_value_store').code,
                  ),
                ]),
            ),
          )
          ..methods.addAll([
            _method(
              'read',
              'final seen = _writes[key] ?? 0;\n'
                  'try {\n'
                  '  final values = await _values();\n'
                  '  final value = values[key];\n'
                  '  if ((_writes[key] ?? 0) == seen) {\n'
                  '    _watchers[key]?.value = value;\n'
                  '  }\n'
                  '  return Result<Object?, AppFailure>.ok(value);\n'
                  '} on Object catch (error, stackTrace) {\n'
                  '  return Result<Object?, AppFailure>.err(\n'
                  '    AppFailure.storage(\n'
                  "      message: 'key_value_store read failed: ' +\n"
                  '          AppFailure.from(error, stackTrace).message,\n'
                  "      code: 'key_value_store.read.failed',\n"
                  '    ),\n'
                  '  );\n'
                  '}',
              returnType: 'Future<Result<Object?, AppFailure>>',
              params: [(name: 'key', type: 'String')],
              modifier: MethodModifier.async,
            ),
            _method(
              'write',
              'try {\n'
                  '  await put(collection, key, <String, Object?>{\n'
                  "    'key': key,\n"
                  "    'value': value,\n"
                  '  });\n'
                  '  _writes[key] = (_writes[key] ?? 0) + 1;\n'
                  '  _revision++;\n'
                  '  _cache = null;\n'
                  '  _watchers[key]?.value = value;\n'
                  '  return Result<void, AppFailure>.ok(null);\n'
                  '} on Object catch (error, stackTrace) {\n'
                  '  return Result<void, AppFailure>.err(\n'
                  '    AppFailure.storage(\n'
                  "      message: 'key_value_store write failed: ' +\n"
                  '          AppFailure.from(error, stackTrace).message,\n'
                  "      code: 'key_value_store.write.failed',\n"
                  '    ),\n'
                  '  );\n'
                  '}',
              returnType: 'Future<Result<void, AppFailure>>',
              params: [
                (name: 'key', type: 'String'),
                (name: 'value', type: 'Object?'),
              ],
              modifier: MethodModifier.async,
            ),
            _method(
              'watch',
              'final signal =\n'
                  '    _watchers.remove(key) ?? ZfaSignal<Object?>(this, null);\n'
                  'while (_watchers.length >= _maxWatchers) {\n'
                  '  _watchers.remove(_watchers.keys.first);\n'
                  '}\n'
                  '_watchers[key] = signal;\n'
                  'unawaited(_hydrate(key));\n'
                  'return signal;',
              returnType: 'ZfaSignal<Object?>',
              params: [(name: 'key', type: 'String')],
            ),
            _method(
              'refresh',
              '_revision++;\n'
                  '_cache = null;',
              returnType: 'void',
              override: false,
              docs: [
                '/// Drops the cached rows so the next read replays the collection.',
                '///',
                '/// Call it when another provider instance or process may have',
                '/// appended to the same collection.',
              ],
            ),
            _method(
              '_values',
              'final cached = _cache;\n'
                  'if (cached != null) {\n'
                  '  return cached;\n'
                  '}\n'
                  'final revision = _revision;\n'
                  'final values = <String, Object?>{};\n'
                  'for (final row in await rows(collection)) {\n'
                  "  final rowKey = row['key'];\n"
                  '  if (rowKey is String) {\n'
                  "    values[rowKey] = row['value'];\n"
                  '  }\n'
                  '}\n'
                  'if (_revision == revision) {\n'
                  '  _cache = values;\n'
                  '}\n'
                  'return values;',
              returnType: 'Future<Map<String, Object?>>',
              override: false,
              modifier: MethodModifier.async,
            ),
            _method(
              '_hydrate',
              'await read(key);',
              returnType: 'Future<void>',
              params: [(name: 'key', type: 'String')],
              override: false,
              modifier: MethodModifier.async,
            ),
          ]);
    }
  }

  /// The three `SessionService` methods shared by the session providers.
  List<Method> _sessionMethods({bool persist = false}) => [
    _method(
      'read',
      'return _tokens[key];',
      returnType: 'Object?',
      params: [(name: 'key', type: 'String')],
    ),
    _method(
      'write',
      persist
          ? 'final store = _store;\n'
                'if (store == null) {\n'
                '  _tokens[key] = value;\n'
                '  return;\n'
                '}\n'
                'unawaited(_persist(store, key, value));'
          : '_tokens[key] = value;',
      returnType: 'void',
      params: [(name: 'key', type: 'String'), (name: 'value', type: 'Object?')],
    ),
    _method(
      'clear',
      persist
          ? 'final store = _store;\n'
                'final keys = _tokens.keys.toList();\n'
                '_tokens.clear();\n'
                'if (store != null) {\n'
                '  unawaited(_clearStore(store, keys));\n'
                '}'
          : '_tokens.clear();',
      returnType: 'void',
    ),
  ];

  /// A single method (or getter) with a code body.
  ///
  /// [override] adds `@override` (an interface implementation); [static] marks
  /// a static member; [modifier] carries `async` / `async*` / `sync*`.
  Method _method(
    String name,
    String body, {
    required String returnType,
    List<({String name, String type})> params = const [],
    List<({String name, String type})> optionalParams = const [],
    bool getter = false,
    bool override = true,
    bool static = false,
    MethodModifier? modifier,
    List<String> docs = const [],
  }) => Method((m) {
    m
      ..name = name
      ..returns = refer(returnType)
      ..body = Code(body);
    if (docs.isNotEmpty) {
      m.docs.addAll(docs);
    }
    if (override) {
      m.annotations.add(refer('override'));
    }
    if (static) {
      m.static = true;
    }
    if (modifier != null) {
      m.modifier = modifier;
    }
    if (getter) {
      m.type = MethodType.getter;
    }
    for (final param in params) {
      m.requiredParameters.add(
        Parameter((p) {
          p
            ..name = param.name
            ..type = refer(param.type);
        }),
      );
    }
    for (final param in optionalParams) {
      m.optionalParameters.add(
        Parameter((p) {
          p
            ..name = param.name
            ..type = refer(param.type);
        }),
      );
    }
  });

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
