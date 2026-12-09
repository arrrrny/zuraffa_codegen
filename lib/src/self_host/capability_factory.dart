/// The Layer 3 capability-axis factory (ZCG-011 / issue #110).
///
/// [CapabilityFactory] emits the eight `Service -> Provider` implementations
/// for Layer 3 (`package:zuraffa`):
/// - `lib/src/capabilities/system_clock_provider.dart`
/// - `lib/src/capabilities/virtual_clock_provider.dart`
/// - `lib/src/capabilities/uuid_random_id_provider.dart`
/// - `lib/src/capabilities/seeded_random_id_provider.dart`
/// - `lib/src/capabilities/sha256_crypto_hash_provider.dart`
/// - `lib/src/capabilities/map_i18n_provider.dart`
/// - `lib/src/capabilities/in_memory_session_provider.dart`
/// - `lib/src/capabilities/persisted_session_provider.dart`
///
/// Each provider is a `final class` implementing its Layer 1 service interface
/// (`ClockService`, `RandomIdService`, `CryptoHashService`, `I18nService`,
/// `SessionService`) with a deterministic test double and a production variant.
///
/// The eight providers are grouped into the five capabilities a manifest
/// declares ([capabilityProviders]): `clock` and `random_id` each own a
/// test-double/production pair, `crypto_hash`, `i18n` and `session` own two
/// providers. The manifest's capability list is the axis that decides which of
/// these files exist, so this factory is also the single owner of the external
/// packages they pull in ([dependenciesOf]) — a facade that omits `crypto_hash`
/// imports no `package:crypto/`, and must therefore declare no `crypto`.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and each provider imports only `package:zuraffa_core` plus the single external
/// driver package it needs (`uuid`, `crypto`) — no cross-factory imports (leaf axis).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The eight capability providers Layer 3 emits.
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
      };

  /// The capability names this factory can emit, sorted.
  static List<String> get capabilityNames =>
      capabilityProviders.keys.toList()..sort();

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
  /// Pass one of the two, never both: `providers` is the already-resolved set
  /// (the emitter resolves the manifest once and reuses it for the pubspec and
  /// the smoke test), `capabilities` is resolved here. Passing both used to
  /// silently ignore `providers` (`arrrrny/zuraffa_codegen#241` nit, #242), so
  /// the caller believed a set it did not get.
  List<FileOperation> emit({
    required String coreVersion,
    List<CapabilityProvider>? providers,
    List<String>? capabilities,
  }) {
    if (providers != null && capabilities != null) {
      throw ArgumentError(
        'pass either `providers` (already resolved) or `capabilities` '
        '(resolved here), not both — capabilities take precedence, so the '
        'providers list would be silently dropped (issue #242)',
      );
    }
    final resolved = capabilities == null
        ? (providers ?? CapabilityProvider.values)
        : CapabilityFactory.resolve(capabilities);
    return _emitProviders(coreVersion: coreVersion, providers: resolved);
  }

  /// The external pub packages each provider imports, keyed by provider.
  ///
  /// [_imports] is where a provider declares its imports; this map is the
  /// pub-name projection the emitted `pubspec.yaml` is rendered from, so a
  /// facade that omits `crypto_hash` / `random_id` declares neither `crypto`
  /// nor `uuid` — a declared-but-unimported dependency is exactly what the
  /// dependency gate forbids (`test/self_host/zuraffa_dependency_gate_test.dart`,
  /// issue #242). A provider absent from this map imports only
  /// `package:zuraffa_core`.
  static const Map<CapabilityProvider, List<String>> _kDependencies =
      <CapabilityProvider, List<String>>{
        CapabilityProvider.uuidRandomId: <String>['uuid'],
        CapabilityProvider.sha256CryptoHash: <String>['crypto'],
      };

  /// The external pub packages [providers] import, sorted.
  ///
  /// The set the emitted `pubspec.yaml` may declare from — the capability
  /// factory owns it, never the emitter's literal.
  static Set<String> dependenciesOf(Iterable<CapabilityProvider> providers) {
    final dependencies = <String>{};
    for (final provider in providers) {
      dependencies.addAll(_kDependencies[provider] ?? const <String>[]);
    }
    // Sorted for the doc above and for deterministic iteration: the insertion
    // order is provider order, which is not name order (uuid precedes crypto).
    return Set<String>.of(dependencies.toList()..sort());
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
  };

  /// Emits one `final class <ClassName> implements <Service>` with real bodies.
  String _emitProvider(String coreVersion, CapabilityProvider provider) {
    final className = _className(provider);
    final service = _serviceInterface(provider);
    final spec = Library((lib) {
      lib.directives.addAll(_imports(provider));
      lib.body.add(
        Class((b) {
          b
            ..name = className
            ..modifier = ClassModifier.final$
            ..implements.add(refer(service, _zuraffaCoreUrl))
            ..docs.add(
              '/// Layer 3 `$className` capability provider (ZCG-011).'
              '${provider == CapabilityProvider.mapI18n ? "\n"
                        "///\n"
                        "/// [t] accepts [params] for interface parity but does not\n"
                        "/// interpolate it; this minimal map double returns the raw\n"
                        "/// template (or [key] when unmapped)." : ""}'
              '${provider == CapabilityProvider.persistedSession ? "\n"
                        "///\n"
                        "/// [tokens] is held by reference as the persisted backing\n"
                        "/// store: external mutations are visible and writes leak out." : ""}',
            );
          _configureMembers(b, provider);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// The import directives [provider] needs — only what it uses, so the emitted
  /// output carries no `unused_import`.
  List<Directive> _imports(CapabilityProvider provider) => [
    if (provider == CapabilityProvider.systemClock ||
        provider == CapabilityProvider.virtualClock)
      Directive.import('dart:async'),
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
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'tokens'
                      ..type = refer('Map<String, Object?>'),
                  ),
                )
                ..initializers.add(
                  refer('_tokens').assign(refer('tokens')).code,
                ),
            ),
          )
          ..methods.addAll(_sessionMethods());
    }
  }

  /// The three `SessionService` methods shared by the session providers.
  List<Method> _sessionMethods() => [
    _method(
      'read',
      'return _tokens[key];',
      returnType: 'Object?',
      params: [(name: 'key', type: 'String')],
    ),
    _method(
      'write',
      '_tokens[key] = value;',
      returnType: 'void',
      params: [(name: 'key', type: 'String'), (name: 'value', type: 'Object?')],
    ),
    _method('clear', '_tokens.clear();', returnType: 'void'),
  ];

  /// A single `@override` method (or getter) with a code body.
  Method _method(
    String name,
    String body, {
    required String returnType,
    List<({String name, String type})> params = const [],
    List<({String name, String type})> optionalParams = const [],
    bool getter = false,
  }) => Method((m) {
    m
      ..name = name
      ..returns = refer(returnType)
      ..annotations.add(refer('override'))
      ..body = Code(body);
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
