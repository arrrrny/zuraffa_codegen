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
      expect(source, contains('final Map<String, int> _pendingWrites'));
      expect(source, contains('..._pendingWrites.keys,'));
      expect(source, contains('..._failedTombstones,'));
      expect(source, contains('AppFailure? takeFailure()'));
      expect(source, contains('Future<void> get settled'));
      // Lifecycle + diagnostics: the queue can be drained once, and the
      // retained tombstones are inspectable without being mutable.
      expect(source, contains('Future<void>? _disposal'));
      expect(source, contains('bool _disposed = false;'));
      expect(source, contains('_disposed = true;'));
      expect(source, contains('if (_disposed) {'));
      expect(source, contains('Set<String> get failedTombstones'));
      expect(
        source,
        contains('return Set<String>.unmodifiable(_failedTombstones);'),
      );
      expect(source, contains('Future<void> dispose()'));
      expect(source, contains('return _disposal ??= _drain();'));
      expect(source, contains('Future<void> _drain() async'));
      expect(source, contains('await _queue;'));
    });
  });
}
