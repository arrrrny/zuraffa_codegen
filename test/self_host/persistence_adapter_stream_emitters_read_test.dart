import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterStreamEmitters] (AGENTS.md rule 11):
/// the `query` / `_snapshot` / `watch` / `watchQuery` arms that live in
/// `persistence_adapter_stream_emitters_read.dart`.
void main() {
  const factory = PersistenceFactory();

  test('the read arms name their kernel port methods', () {
    expect(factory.queryMethod('8.0.0-dev.67').name, 'query');
    expect(factory.snapshotMethod('8.0.0-dev.67').name, '_snapshot');
    expect(factory.watchMethod('8.0.0-dev.67').name, 'watch');
    expect(
      factory.watchQueryMethod(PersistenceMechanism.fileWal).name,
      'watchQuery',
    );
  });

  test('a never-listened watchQuery registers no controller (issue #1197)', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.watchQueryMethod(mechanism).body.toString();
      expect(
        RegExp(r'_watches\[controller\] =').allMatches(source).length,
        1,
        reason: '$mechanism must register the controller only from onListen',
      );
      expect(
        source,
        isNot(contains('_watches[controller] = null')),
        reason: '$mechanism must not register the controller before onListen',
      );
    }
  });

  test('every read arm emits a non-empty body', () {
    expect(factory.queryMethod('8.0.0-dev.67').body, isNotNull);
    expect(factory.snapshotMethod('8.0.0-dev.67').body, isNotNull);
    expect(factory.watchMethod('8.0.0-dev.67').body, isNotNull);
    expect(
      factory.watchQueryMethod(PersistenceMechanism.fileWal).body,
      isNotNull,
    );
  });

  test(
    'watch guards disposal, tracks its controller and guards the initial '
    'snapshot (issue #2219)',
    () {
      final source = factory.watchMethod('8.0.0-dev.67').body.toString();
      // Closes at once when the adapter is disposed or the change stream is
      // closed, instead of emitting a stale initial snapshot first.
      expect(
        source,
        contains('if (_disposed || _changes.isClosed) {'),
        reason: 'watch must refuse to establish on a disposed adapter',
      );
      // Tracked in _watches so dispose closes it like every other watcher.
      expect(source, contains('_watches[controller] = detach;'));
      expect(source, contains('void detach() {'));
      // The initial snapshot is inside a try/catch: a throwing filter or a
      // failing store read surfaces on the watcher stream via addError rather
      // than throwing out of the listen (the notify path already did).
      expect(
        RegExp(r'controller\.add\(_snapshot\(where\)\);')
            .allMatches(source)
            .length,
        2,
        reason: 'watch must snapshot once on listen and once per notification',
      );
      expect(
        RegExp(r'on Object catch').allMatches(source).length,
        2,
        reason: 'both the initial snapshot and the notify path must be guarded',
      );
      expect(source, contains('StreamSubscription<void>? subscription;'));
    },
  );
}
