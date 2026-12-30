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
}
