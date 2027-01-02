/// Pairs with `lib/src/self_host/capability_key_value_store_members.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_key_value_store_members.dart';
import 'package:zuraffa_codegen/src/self_host/capability_localization_members.dart';
import 'package:zuraffa_codegen/src/self_host/capability_session_store_members.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

void main() {
  group('CapabilityKeyValueStoreMembers', () {
    test('inMemoryKeyValueStore answers Results and exposes signals', () {
      final source = emit((b) => b.configureInMemoryKeyValueStore());
      expect(source, contains('final Map<String, Object?> _values'));
      expect(source, contains('Map<String, ZfaSignal<Object?>> _watchers'));
      expect(
        source,
        contains('Future<Result<Object?, AppFailure>> read(String key)'),
      );
      expect(source, contains('Future<Result<void, AppFailure>> write('));
      expect(source, contains('ZfaSignal<Object?> watch(String key)'));
      expect(source, contains('putIfAbsent('));
    });

    test('fileKeyValueStore is a persisted, watcher-bounded store', () {
      final source = emit((b) => b.configureFileKeyValueStore());
      expect(source, contains('final FileRowsReader rows;'));
      expect(source, contains('final FileRowsWriter put;'));
      expect(source, contains('final String collection;'));
      expect(source, contains('static const int _maxWatchers = 64'));
      expect(source, contains('required this.rows'));
      expect(source, contains('required this.put'));
      expect(source, contains("this.collection = 'key_value_store'"));
      expect(source, contains('Future<Result<Object?, AppFailure>> read('));
      expect(source, contains('Future<void> _hydrate(String key) async'));
      expect(source, contains('unawaited(_hydrate(key))'));
      expect(source, contains('/// Drops the cached rows'));
      // Writes are serialized through one tail chain, so disk order matches
      // the cache and the watcher notifications.
      expect(source, contains('Future<void> _tail = Future<void>.value();'));
      expect(
        source,
        contains(
          '_tail.then((_) => _write(key, value, initiatedAfterDispose))',
        ),
      );
      expect(source, contains('Future<Result<void, AppFailure>> _write('));
      // A write caches only a value that cannot mutate behind the cache: a
      // collection or object drops the hydrated cache so the next read
      // replays the persisted bytes instead of answering the caller's
      // reference (arrrrny/zuraffa#2540 finding 1).
      expect(source, contains('_cacheValue(key, value);'));
      expect(source, contains('void _cacheValue('));
      expect(
        source,
        contains(
          'value == null || value is String || value is num || value is bool',
        ),
      );
      expect(source, contains('_cache![key] = value;'));
      expect(source, contains('_cache = null;'));
      // A warm watch seeds the signal synchronously and skips the hydration;
      // a re-watched key still resyncs its signal from the warm cache.
      expect(source, contains('ZfaSignal<Object?>(this, _cache?[key])'));
      expect(source, contains('final existing = _watchers.remove(key);'));
      expect(source, contains('if (_cache == null || existing != null) {'));
      // The retained watcher signals are releasable.
      expect(source, contains('void dispose()'));
      expect(source, contains('signal.dispose();'));
      expect(source, contains('void _publish('));
    });

    test('every family member adds at least one member', () {
      final configure = <void Function(ClassBuilder)>[
        (b) => b.configureMapI18n(),
        (b) => b.configureInMemorySession(),
        (b) => b.configurePersistedSession(),
        (b) => b.configureInMemoryKeyValueStore(),
        (b) => b.configureFileKeyValueStore(),
      ];
      for (final entry in configure) {
        final builder = ClassBuilder()..name = 'Probe';
        entry(builder);
        final probe = builder.build();
        expect(
          probe.fields.length +
              probe.constructors.length +
              probe.methods.length,
          greaterThan(0),
        );
      }
    });
  });

  group('fileKeyValueStore lifecycle fixes (issue #2128)', () {
    test('evicting a watcher drops the LRU watcher WITHOUT disposing it, '
        'freezing it at its last value (issue #2704)', () {
      final source = emit((b) => b.configureFileKeyValueStore());
      expect(source, contains('_watchers.remove(_watchers.keys.first);'));
      // The eviction must not dispose the dropped signal: the old
      // `?.dispose()` form would fence it. (The provider's own dispose()
      // still releases retained signals — asserted elsewhere.)
      expect(
        source,
        isNot(contains('_watchers.remove(_watchers.keys.first)?.dispose();')),
      );
    });

    test('watch after dispose throws ZfaMisuseError, not StateError', () {
      final source = emit((b) => b.configureFileKeyValueStore());
      expect(source, contains('throw const ZfaMisuseError('));
      expect(
        source,
        contains(
          "fixHint: 'Stop watching after dispose or open a new provider',",
        ),
      );
      expect(
        source,
        isNot(
          contains(
            "throw StateError('FileKeyValueStoreProvider has been disposed');",
          ),
        ),
      );
    });

    test('write after dispose short-circuits with key_value_store.disposed before put', () {
      final source = emit((b) => b.configureFileKeyValueStore());
      final guard = source.indexOf("code: 'key_value_store.disposed'");
      expect(
        guard,
        greaterThan(-1),
        reason: 'the disposed write guard is missing',
      );
      final put = source.indexOf(
        'await put(collection, key, <String, Object?>{',
      );
      expect(
        guard,
        lessThan(put),
        reason: 'the disposed guard must precede put()',
      );
      expect(
        source,
        contains("message: 'FileKeyValueStoreProvider has been disposed'"),
      );
    });

    test('write fences on post-dispose initiation, not mere execution (issue #2739)', () {
      final source = emit((b) => b.configureFileKeyValueStore());
      // The fence must be conditioned on the write being INITIATED after
      // dispose: a queued pre-dispose write must not be retroactively fenced
      // when it executes later (issue #2739), while the post-dispose fence
      // itself still precedes put().
      expect(source, contains('initiatedAfterDispose'));
      expect(source, contains('initiatedAfterDispose && _disposed'));
      final guard = source.indexOf("code: 'key_value_store.disposed'");
      final put = source.indexOf(
        'await put(collection, key, <String, Object?>{',
      );
      expect(guard, greaterThan(-1));
      expect(guard, lessThan(put));
    });
  });
}
