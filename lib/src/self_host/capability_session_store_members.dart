/// Localization, session and key-value-store members of the Layer 3
/// capability providers (split out of `CapabilityFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

extension CapabilitySessionStoreMembers on ClassBuilder {
  /// Configures the members of CapabilityProvider.mapI18n.
  void configureMapI18n() {
    final b = this;
    b
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_messages'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, String>'),
        ),
        Field(
          (f) => f
            ..name = '_overlayUpdates'
            ..modifier = FieldModifier.final$
            ..type = refer('StreamController<Map<String, String>>')
            ..assignment = Code(
              'StreamController<Map<String, String>>.broadcast()',
            ),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'messages'
                  ..type = refer('Map<String, String>'),
              ),
            )
            ..initializers.add(
              Code('_messages = <String, String>{...messages}'),
            ),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'activeLocale',
          "return 'en';",
          returnType: 'String',
          getter: true,
        ),
        capabilityMethod(
          'defaultLocale',
          "return 'en';",
          returnType: 'String',
          getter: true,
          override: false,
        ),
        capabilityMethod(
          'fallbackChain',
          // I18nService.fallbackChainFor's derivation, written out: that static
          // landed in zuraffa_core 8.0.0-dev.41, and this source still has to
          // compile on the 8.0.0-dev.40 line the repo locks.
          'final subtags = activeLocale.split(\'-\');\n'
              'final language = subtags.first;\n'
              'String? script;\n'
              'String? region;\n'
              'for (final subtag in subtags.skip(1)) {\n'
              '  if (script == null && subtag.length == 4) {\n'
              '    script = subtag;\n'
              '  } else if (region == null &&\n'
              '      (subtag.length == 2 || subtag.length == 3)) {\n'
              '    region = subtag;\n'
              '  } else {\n'
              '    break;\n'
              '  }\n'
              '}\n'
              'final chain = <String>[];\n'
              'void add(String tag) {\n'
              '  if (tag.isNotEmpty && !chain.contains(tag)) chain.add(tag);\n'
              '}\n'
              'if (script != null && region != null) {\n'
              '  add(\'\$language-\$script-\$region\');\n'
              '  add(\'\$language-\$region\');\n'
              '} else if (script != null) {\n'
              '  add(\'\$language-\$script\');\n'
              '} else if (region != null) {\n'
              '  add(\'\$language-\$region\');\n'
              '}\n'
              'add(language);\n'
              'add(defaultLocale);\n'
              'return chain;',
          returnType: 'List<String>',
          getter: true,
          override: false,
        ),
        capabilityMethod(
          'overlayUpdates',
          r'return _overlayUpdates.stream;',
          returnType: 'Stream<Map<String, String>>',
          getter: true,
        ),
        capabilityMethod(
          't',
          r'return _interpolate(_messages[key] ?? key, params);',
          returnType: 'String',
          params: [(name: 'key', type: 'String')],
          optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
        ),
        capabilityMethod(
          'resolve',
          r'return _messages[key];',
          returnType: 'String?',
          params: [(name: 'key', type: 'String')],
          override: false,
        ),
        capabilityMethod(
          'plural',
          r'''final category = _pluralCategory(count);
final template = _messages['$key.$category'] ??
    _messages['$key.other'] ??
    _messages[key] ??
    key;
return _interpolate(
  template,
  <String, Object?>{...?params, 'count': count},
);''',
          returnType: 'String',
          params: [(name: 'key', type: 'String'), (name: 'count', type: 'num')],
          optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
          override: false,
        ),
        capabilityMethod(
          'applyOverlay',
          r'''_messages.addAll(messages);
_overlayUpdates.add(Map<String, String>.unmodifiable(messages));''',
          returnType: 'Future<void>',
          params: [(name: 'messages', type: 'Map<String, String>')],
          modifier: MethodModifier.async,
          override: false,
        ),
        capabilityMethod(
          '_interpolate',
          r'''var result = template;
for (final entry in (params ?? const <String, Object?>{}).entries) {
  result = result.replaceAll('{${entry.key}}', '${entry.value}');
}
return result;''',
          returnType: 'String',
          params: [
            (name: 'template', type: 'String'),
            (name: 'params', type: 'Map<String, Object?>?'),
          ],
          override: false,
        ),
        capabilityMethod(
          '_pluralCategory',
          r'''if (count == 1) return 'one';
return 'other';''',
          returnType: 'String',
          params: [(name: 'count', type: 'num')],
          override: false,
        ),
      ]);
  }

  /// Configures the members of CapabilityProvider.inMemorySession.
  void configureInMemorySession() {
    final b = this;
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
      ..methods.addAll(capabilitySessionMethods());
  }

  /// Configures the members of CapabilityProvider.persistedSession.
  void configurePersistedSession() {
    final b = this;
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
        Field(
          (f) => f
            ..name = '_queue'
            ..type = refer('Future<void>')
            ..assignment = Code('Future<void>.value()')
            ..docs.addAll([
              '/// The tail of the serialized store chain: [write], [clear]',
              '/// and [hydrate] append to it and settle in call order, so an',
              '/// earlier operation can never publish or tombstone after a',
              '/// later one.',
            ]),
        ),
        Field(
          (f) => f
            ..name = '_pendingWrites'
            ..modifier = FieldModifier.final$
            ..type = refer('Set<String>')
            ..assignment = Code('<String>{}')
            ..docs.addAll([
              '/// Keys with a queued write that has not settled: [clear]',
              '/// tombstones them too, since the snapshot no longer holds',
              '/// them.',
            ]),
        ),
        Field(
          (f) => f
            ..name = '_failedTombstones'
            ..modifier = FieldModifier.final$
            ..type = refer('Set<String>')
            ..assignment = Code('<String>{}')
            ..docs.addAll([
              '/// Tombstones the store rejected, kept independently of the',
              '/// snapshot: the next [clear] retries them and they cannot',
              '/// hydrate back.',
            ]),
        ),
        Field(
          (f) => f
            ..name = '_generation'
            ..type = refer('int')
            ..assignment = Code('0')
            ..docs.addAll([
              '/// Bumped by every [clear]: a write issued before it must',
              '/// not publish into the cleared snapshot when it settles.',
            ]),
        ),
        Field(
          (f) => f
            ..name = '_failure'
            ..type = refer('AppFailure?')
            ..docs.add(
              '/// The first store rejection since it was last taken.',
            ),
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
            ..initializers.add(Code('_tokens = <String, Object?>{...tokens}'))
            ..initializers.add(refer('_store').assign(refer('store')).code),
        ),
      )
      ..methods.addAll([
        ...capabilitySessionMethods(persist: true),
        capabilityMethod(
          'takeFailure',
          'final failure = _failure;\n'
              '_failure = null;\n'
              'return failure;',
          returnType: 'AppFailure?',
          override: false,
          docs: [
            '/// The first store rejection since it was last taken, or',
            '/// `null`.',
            '///',
            '/// [write] and [clear] answer `void` by contract, so a',
            '/// rejected durable mutation has no return channel of its',
            '/// own: it is recorded here instead of being dropped. The',
            '/// queue keeps running past a rejection, so taking one never',
            '/// unblocks the next mutation.',
          ],
        ),
        capabilityMethod(
          'settled',
          'return _queue;',
          returnType: 'Future<void>',
          getter: true,
          override: false,
          docs: [
            '/// Completes when every mutation queued so far has settled.',
            '///',
            '/// The chain never fails: a rejected mutation is recorded',
            '/// for [takeFailure] and the next queued one still runs.',
          ],
        ),
        capabilityMethod(
          'hydrate',
          'final store = _store;\n'
              'if (store == null) {\n'
              '  return Future<void>.value();\n'
              '}\n'
              'return _enqueue(() => _hydrate(store));',
          returnType: 'Future<void>',
          override: false,
          docs: [
            '/// Reloads every key the snapshot knows from [store].',
            '///',
            '/// Queued behind the mutations that preceded it, so a',
            '/// concurrent [clear] cannot be undone by a stale read.',
            '/// [KeyValueStore] cannot list keys, so a persisted key',
            '/// absent from the seed (and never written since) cannot be',
            '/// discovered here. `Ok(null)` is a tombstone, not a value:',
            '/// it removes the key instead of overwriting a seed with',
            '/// `null`.',
          ],
        ),
        capabilityMethod(
          '_hydrate',
          'for (final key in _tokens.keys.toList()) {\n'
              '  final result = await store.read(key);\n'
              '  final failure = result.errorOrNull;\n'
              '  if (failure != null) {\n'
              '    _record(failure, StackTrace.current);\n'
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
          params: [(name: 'store', type: 'KeyValueStore')],
          override: false,
          modifier: MethodModifier.async,
        ),
        capabilityMethod(
          '_enqueue',
          'final next = _queue.then((_) => operation());\n'
              '_queue = next.catchError((Object error, StackTrace stackTrace) {\n'
              '  _record(error, stackTrace);\n'
              '});\n'
              'return next;',
          returnType: 'Future<void>',
          params: [(name: 'operation', type: 'Future<void> Function()')],
          override: false,
          docs: [
            '/// Appends [operation] to the serialized chain.',
            '///',
            "/// The returned future is the operation's own, so [hydrate]",
            '/// can await it; the chain keeps a handled copy, so a',
            '/// rejection is recorded instead of becoming an unhandled',
            '/// async error.',
          ],
        ),
        capabilityMethod(
          '_record',
          '_failure ??= error is AppFailure\n'
              '    ? error\n'
              '    : AppFailure.from(error, stackTrace);',
          returnType: 'void',
          params: [
            (name: 'error', type: 'Object'),
            (name: 'stackTrace', type: 'StackTrace'),
          ],
          override: false,
          docs: [
            '/// Records the first rejection of the chain.',
            '///',
            '/// A raw exception crossing the store seam is normalized',
            '/// through [AppFailure.from], the same as a typed rejection.',
          ],
        ),
        capabilityMethod(
          '_persist',
          'try {\n'
              '  final result = await store.write(key, value);\n'
              '  final failure = result.errorOrNull;\n'
              '  if (failure != null) {\n'
              '    _record(failure, StackTrace.current);\n'
              '  } else if (generation == _generation) {\n'
              '    _tokens[key] = value;\n'
              '  }\n'
              '} finally {\n'
              '  _pendingWrites.remove(key);\n'
              '}',
          returnType: 'Future<void>',
          params: [
            (name: 'store', type: 'KeyValueStore'),
            (name: 'key', type: 'String'),
            (name: 'value', type: 'Object?'),
            (name: 'generation', type: 'int'),
          ],
          override: false,
          modifier: MethodModifier.async,
          docs: [
            '/// Persists [key] first, then publishes it to the snapshot.',
            '///',
            '/// A rejected durable write leaves [read] at the previous',
            '/// value, so a failed persist is never mistaken for a',
            '/// successful one; the rejection is recorded for',
            '/// [takeFailure]. A write a [clear] superseded does not',
            '/// publish, so a cleared value cannot come back in memory.',
            '/// The key leaves [_pendingWrites] either way.',
          ],
        ),
        capabilityMethod(
          '_clearStore',
          'for (final key in keys) {\n'
              '  try {\n'
              '    final result = await store.write(key, null);\n'
              '    final failure = result.errorOrNull;\n'
              '    if (failure == null) {\n'
              '      _failedTombstones.remove(key);\n'
              '    } else {\n'
              '      _failedTombstones.add(key);\n'
              '      _record(failure, StackTrace.current);\n'
              '    }\n'
              '  } on Object catch (error, stackTrace) {\n'
              '    _failedTombstones.add(key);\n'
              '    _record(error, stackTrace);\n'
              '  }\n'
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
            '/// tombstone [hydrate] reads as absent. A rejected tombstone',
            '/// is retained in [_failedTombstones], independently of the',
            '/// snapshot that produced it, so the next [clear] retries it',
            '/// and a new provider cannot hydrate the value back; the',
            '/// failure is recorded for [takeFailure].',
          ],
        ),
      ]);
  }

  /// Configures the members of CapabilityProvider.inMemoryKeyValueStore.
  void configureInMemoryKeyValueStore() {
    final b = this;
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
        capabilityMethod(
          'read',
          'return Result<Object?, AppFailure>.ok(_values[key]);',
          returnType: 'Future<Result<Object?, AppFailure>>',
          params: [(name: 'key', type: 'String')],
          modifier: MethodModifier.async,
        ),
        capabilityMethod(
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
        capabilityMethod(
          'watch',
          'return _watchers.putIfAbsent(\n'
              '  key,\n'
              '  () => ZfaSignal<Object?>(this, _values[key]),\n'
              ');',
          returnType: 'ZfaSignal<Object?>',
          params: [(name: 'key', type: 'String')],
        ),
      ]);
  }

  /// Configures the members of CapabilityProvider.fileKeyValueStore.
  void configureFileKeyValueStore() {
    final b = this;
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
        capabilityMethod(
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
        capabilityMethod(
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
        capabilityMethod(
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
        capabilityMethod(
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
        capabilityMethod(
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
        capabilityMethod(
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
