/// Pairs with `lib/src/self_host/capability_session_store_members.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_session_store_members.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

void main() {
  group('CapabilitySessionStoreMembers', () {
    test('mapI18n implements the full I18nService contract', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains('final Map<String, String> _messages;'));
      expect(
        source,
        contains(
          'final StreamController<Map<String, String>> _overlayUpdates =',
        ),
      );
      expect(source, contains('Probe(Map<String, String> messages)'));
      expect(source, contains('_messages = <String, String>{...messages}'));
      expect(source, contains('get activeLocale'));
      expect(source, contains('get defaultLocale'));
      expect(source, contains('get fallbackChain'));
      expect(source, contains('get overlayUpdates'));
      expect(source, contains('String t(String key'));
      expect(source, contains('String? resolve(String key)'));
      expect(source, contains('String plural(String key, num count'));
      expect(source, contains('Future<void> applyOverlay('));
    });

    test('inMemorySession starts empty and carries the session methods', () {
      final source = emit((b) => b.configureInMemorySession());
      expect(source, contains('final Map<String, Object?> _tokens;'));
      expect(source, contains('_tokens = {}'));
      expect(source, contains('Object? read(String key)'));
      expect(source, contains('void write(String key, Object? value, )'));
      expect(source, contains('void clear()'));
    });

    test('persistedSession seeds copied tokens behind a durable store', () {
      final source = emit((b) => b.configurePersistedSession());
      expect(source, contains('Probe(Map<String, Object?> tokens'));
      expect(source, contains('KeyValueStore? store'));
      expect(source, contains('_tokens = <String, Object?>{...tokens}'));
      expect(source, contains('_store = store'));
      expect(source, contains('Object? read(String key)'));
      expect(source, contains('Future<void> hydrate() {'));
      expect(source, contains('Future<void> _persist('));
      expect(source, contains('Future<void> _clearStore('));
      // One serialized chain orders write, clear and hydrate; a clear folds
      // in pending writes and retained tombstones; rejections are recorded.
      expect(source, contains('Future<void> _queue = Future<void>.value();'));
      expect(source, contains('Future<void> _enqueue('));
      expect(source, contains('.._pendingWrites,'));
      expect(source, contains('.._failedTombstones,'));
      expect(source, contains('AppFailure? takeFailure()'));
      expect(source, contains('Future<void> get settled'));
    });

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
}
