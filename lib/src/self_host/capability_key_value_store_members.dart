/// Key-value-store members of the Layer 3 capability providers (split out of
/// the capability member extensions so each module stays under the size
/// ceiling).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

extension CapabilityKeyValueStoreMembers on ClassBuilder {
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
            ..name = '_tail'
            ..type = refer('Future<void>')
            ..assignment = Code('Future<void>.value()'),
        ),
        Field(
          (f) => f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = Code('false'),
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
              '    _publish(key, value);\n'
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
          'final initiatedAfterDispose = _disposed;\n'
              'final result = _tail.then((_) => _write(key, value, initiatedAfterDispose));\n'
              '_tail = result.then<void>((_) {}, onError: (Object _) {});\n'
              'return result;',
          returnType: 'Future<Result<void, AppFailure>>',
          params: [
            (name: 'key', type: 'String'),
            (name: 'value', type: 'Object?'),
          ],
        ),
        capabilityMethod(
          '_write',
          'if (initiatedAfterDispose && _disposed) {\n'
              '  return Result<void, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              "      message: 'FileKeyValueStoreProvider has been disposed',\n"
              "      code: 'key_value_store.disposed',\n"
              '    ),\n'
              '  );\n'
              '}\n'
              'try {\n'
              '  await put(collection, key, <String, Object?>{\n'
              "    'key': key,\n"
              "    'value': value,\n"
              '  });\n'
              '  _writes[key] = (_writes[key] ?? 0) + 1;\n'
              '  _revision++;\n'
              '  _cacheValue(key, value);\n'
              '  _publish(key, value);\n'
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
            (name: 'initiatedAfterDispose', type: 'bool'),
          ],
          override: false,
          modifier: MethodModifier.async,
        ),
        capabilityMethod(
          '_cacheValue',
          'if (_cache == null) {\n'
              '  return;\n'
              '}\n'
              'if (value == null || value is String || value is num || value is bool) {\n'
              '  _cache![key] = value;\n'
              '} else {\n'
              '  _cache = null;\n'
              '}',
          returnType: 'void',
          params: [
            (name: 'key', type: 'String'),
            (name: 'value', type: 'Object?'),
          ],
          override: false,
          docs: [
            '/// Caches a written value only when it cannot mutate behind the',
            '/// cache: a collection or object drops the hydrated cache so the',
            '/// next read answers the persisted bytes, never the caller\'s',
            '/// reference.',
          ],
        ),
        capabilityMethod(
          'watch',
          'if (_disposed) {\n'
              '  throw const ZfaMisuseError(\n'
              "    'FileKeyValueStoreProvider has been disposed',\n"
              "    fixHint: 'Stop watching after dispose or open a new provider',\n"
              '  );\n'
              '}\n'
              'final existing = _watchers.remove(key);\n'
              'final signal = existing ?? ZfaSignal<Object?>(this, _cache?[key]);\n'
              'while (_watchers.length >= _maxWatchers) {\n'
              '  // Evict the least-recently-watched signal WITHOUT disposing it:\n'
              '  // the dropped signal freezes at its last published value (issue\n'
              '  // #2704) instead of being disposed and fenced.\n'
              '  _watchers.remove(_watchers.keys.first);\n'
              '}\n'
              '_watchers[key] = signal;\n'
              'if (_cache == null || existing != null) {\n'
              '  unawaited(_hydrate(key));\n'
              '}\n'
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
          'dispose',
          '_disposed = true;\n'
              'for (final signal in _watchers.values) {\n'
              '  signal.dispose();\n'
              '}\n'
              '_watchers.clear();',
          returnType: 'void',
          override: false,
          docs: [
            '/// Releases every retained watcher signal and clears the bound.',
            '///',
            '/// Later reads, writes and hydrations never touch a disposed',
            '/// signal, and [watch] on a disposed provider throws a',
            '/// [ZfaMisuseError].',
          ],
        ),
        capabilityMethod(
          '_publish',
          'if (_disposed) {\n'
              '  return;\n'
              '}\n'
              '_watchers[key]?.value = value;',
          returnType: 'void',
          params: [
            (name: 'key', type: 'String'),
            (name: 'value', type: 'Object?'),
          ],
          override: false,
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
