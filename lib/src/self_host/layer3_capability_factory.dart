/// The Layer 3 capability-axis factory (ZCG-011 / issue #110).
///
/// [Layer3CapabilityFactory] emits the eight `Service -> Provider` implementations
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
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and each provider imports only `package:zuraffa_core` plus the single external
/// driver package it needs (`uuid`, `crypto`) — no cross-factory imports (leaf axis).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The eight capability providers Layer 3 emits.
enum Layer3CapabilityProvider {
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
final class Layer3CapabilityFactory {
  /// Creates a capability factory.
  const Layer3CapabilityFactory();

  /// Plans the eight capability provider files in sorted path order.
  List<FileOperation> emit({
    required String coreVersion,
    List<Layer3CapabilityProvider> providers = Layer3CapabilityProvider.values,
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
  String _moduleStem(Layer3CapabilityProvider provider) => switch (provider) {
    Layer3CapabilityProvider.systemClock => 'system_clock_provider',
    Layer3CapabilityProvider.virtualClock => 'virtual_clock_provider',
    Layer3CapabilityProvider.uuidRandomId => 'uuid_random_id_provider',
    Layer3CapabilityProvider.seededRandomId => 'seeded_random_id_provider',
    Layer3CapabilityProvider.sha256CryptoHash => 'sha256_crypto_hash_provider',
    Layer3CapabilityProvider.mapI18n => 'map_i18n_provider',
    Layer3CapabilityProvider.inMemorySession => 'in_memory_session_provider',
    Layer3CapabilityProvider.persistedSession => 'persisted_session_provider',
  };

  /// The class name for [provider].
  String _className(Layer3CapabilityProvider provider) => switch (provider) {
    Layer3CapabilityProvider.systemClock => 'SystemClockProvider',
    Layer3CapabilityProvider.virtualClock => 'VirtualClockProvider',
    Layer3CapabilityProvider.uuidRandomId => 'UuidRandomIdProvider',
    Layer3CapabilityProvider.seededRandomId => 'SeededRandomIdProvider',
    Layer3CapabilityProvider.sha256CryptoHash => 'Sha256CryptoHashProvider',
    Layer3CapabilityProvider.mapI18n => 'MapI18nProvider',
    Layer3CapabilityProvider.inMemorySession => 'InMemorySessionProvider',
    Layer3CapabilityProvider.persistedSession => 'PersistedSessionProvider',
  };

  /// The Layer 1 service interface implemented by [provider].
  String _serviceInterface(Layer3CapabilityProvider provider) =>
      switch (provider) {
        Layer3CapabilityProvider.systemClock ||
        Layer3CapabilityProvider.virtualClock => 'ClockService',
        Layer3CapabilityProvider.uuidRandomId ||
        Layer3CapabilityProvider.seededRandomId => 'RandomIdService',
        Layer3CapabilityProvider.sha256CryptoHash => 'CryptoHashService',
        Layer3CapabilityProvider.mapI18n => 'I18nService',
        Layer3CapabilityProvider.inMemorySession ||
        Layer3CapabilityProvider.persistedSession => 'SessionService',
      };

  /// Emits one `final class <ClassName> implements <Service>` with real bodies.
  String _emitProvider(String coreVersion, Layer3CapabilityProvider provider) {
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
              '${provider == Layer3CapabilityProvider.mapI18n ? "\n"
                        "///\n"
                        "/// [t] accepts [params] for interface parity but does not\n"
                        "/// interpolate it; this minimal map double returns the raw\n"
                        "/// template (or [key] when unmapped)." : ""}'
              '${provider == Layer3CapabilityProvider.persistedSession ? "\n"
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
  List<Directive> _imports(Layer3CapabilityProvider provider) => [
    if (provider == Layer3CapabilityProvider.systemClock ||
        provider == Layer3CapabilityProvider.virtualClock)
      Directive.import('dart:async'),
    if (provider == Layer3CapabilityProvider.seededRandomId)
      Directive.import('dart:math'),
    Directive.import(_zuraffaCoreUrl),
    if (provider == Layer3CapabilityProvider.uuidRandomId)
      Directive.import('package:uuid/uuid.dart'),
    if (provider == Layer3CapabilityProvider.sha256CryptoHash)
      Directive.import('package:crypto/crypto.dart', as: 'crypto'),
  ];

  /// Adds the fields, constructor, and override methods for [provider].
  void _configureMembers(ClassBuilder b, Layer3CapabilityProvider provider) {
    switch (provider) {
      case Layer3CapabilityProvider.systemClock:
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
      case Layer3CapabilityProvider.virtualClock:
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
      case Layer3CapabilityProvider.uuidRandomId:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _method(
              'nextId',
              'return const Uuid().v4();',
              returnType: 'String',
            ),
          );
      case Layer3CapabilityProvider.seededRandomId:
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
                  refer(
                    '_random',
                  ).assign(refer('Random').call([refer('seed')])).code,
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
      case Layer3CapabilityProvider.sha256CryptoHash:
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
      case Layer3CapabilityProvider.mapI18n:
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
      case Layer3CapabilityProvider.inMemorySession:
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
      case Layer3CapabilityProvider.persistedSession:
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
