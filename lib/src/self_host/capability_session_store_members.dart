/// Localization and session members of the Layer 3 capability providers
/// (split out of `CapabilityFactory`).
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
            ..type = refer('Map<String, int>')
            ..assignment = Code('<String, int>{}')
            ..docs.addAll([
              '/// Keys with queued writes that have not settled, and how',
              '/// many writes each holds: [clear] tombstones them too,',
              '/// since the snapshot no longer holds them. A key leaves',
              '/// only when its last queued write settles.',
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
        Field(
          (f) => f
            ..name = '_disposal'
            ..type = refer('Future<void>?')
            ..docs.add(
              '/// The one drain [dispose] started; every later call reuses it.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = Code('false')
            ..docs.addAll([
              '/// Whether [dispose] released this provider.',
              '///',
              '/// Set before the drain starts, so a mutation issued while',
              '/// the drain awaits the queue is already refused: [write],',
              '/// [clear] and [hydrate] are no-ops from then on and cannot',
              '/// repopulate the snapshot or extend the drained queue.',
            ]),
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
          'failedTombstones',
          'return Set<String>.unmodifiable(_failedTombstones);',
          returnType: 'Set<String>',
          getter: true,
          override: false,
          docs: [
            '/// The keys whose tombstones the store rejected, still',
            '/// pending retry.',
            '///',
            '/// A read-only snapshot: the next [clear] retries them and',
            '/// drops each key from this view once its tombstone lands.',
            '/// [dispose] empties it with the rest of the retained state.',
          ],
        ),
        capabilityMethod(
          'dispose',
          '_disposed = true;\n'
              'return _disposal ??= _drain();',
          returnType: 'Future<void>',
          override: false,
          docs: [
            '/// Drains the store queue and releases the provider state.',
            '///',
            '/// Idempotent: the first call starts the drain and every',
            '/// later call returns the same future. The drain waits for',
            '/// every mutation queued so far to settle, then clears the',
            '/// snapshot, the pending writes, the retained tombstones and',
            '/// the recorded failure.',
            '///',
            '/// Terminal: [write], [clear] and [hydrate] become no-ops',
            '/// once it is called, so a late mutation can neither',
            '/// repopulate the released snapshot nor append work the',
            '/// cached drain will never await.',
          ],
        ),
        capabilityMethod(
          '_drain',
          'await _queue;\n'
              '_tokens.clear();\n'
              '_pendingWrites.clear();\n'
              '_failedTombstones.clear();\n'
              '_failure = null;',
          returnType: 'Future<void>',
          override: false,
          modifier: MethodModifier.async,
          docs: [
            '/// The one drain [dispose] runs: settle the queue, then drop',
            '/// the state the provider no longer serves.',
          ],
        ),
        capabilityMethod(
          'hydrate',
          'if (_disposed) {\n'
              '  return Future<void>.value();\n'
              '}\n'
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
              '  final remaining = (_pendingWrites[key] ?? 1) - 1;\n'
              '  if (remaining <= 0) {\n'
              '    _pendingWrites.remove(key);\n'
              '  } else {\n'
              '    _pendingWrites[key] = remaining;\n'
              '  }\n'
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
            '/// The write releases its pending count either way, and the',
            '/// key stays tracked while a later write for it is queued.',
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
            '/// snapshot that produced it, so the next [clear] on this',
            '/// provider retries it; the failure is recorded for',
            '/// [takeFailure].',
          ],
        ),
      ]);
  }
}
