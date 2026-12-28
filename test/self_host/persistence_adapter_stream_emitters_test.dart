import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterStreamEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('each stream member names its kernel port method', () {
    expect(factory.queryMethod('8.0.0-dev.67').name, 'query');
    expect(factory.snapshotMethod('8.0.0-dev.67').name, '_snapshot');
    expect(factory.watchMethod('8.0.0-dev.67').name, 'watch');
    expect(
      factory.watchQueryMethod(PersistenceMechanism.fileWal).name,
      'watchQuery',
    );
    expect(factory.loadMethod(PersistenceMechanism.fileWal).name, 'load');
    expect(factory.decodeMethod().name, 'decode');
    expect(factory.decodeAllMethod().name, '_decodeAll');
    expect(
      factory.persistMethod(PersistenceMechanism.fileWal).name,
      '_persist',
    );
  });

  test('load decodes through the strict boundary, never a raw cast', () {
    final source = factory
        .loadMethod(PersistenceMechanism.sqlite)
        .body
        .toString();
    expect(source, contains('decodeAll'));
  });

  test('a never-listened watchQuery registers no controller (issue #1197)', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.watchQueryMethod(mechanism).body.toString();
      expect(
        RegExp(r'_watches\[controller\] =').allMatches(source).length,
        1,
        reason:
            '$mechanism must register the controller only from onListen: a '
            'registration before anyone listens retains it until dispose',
      );
      expect(
        source,
        isNot(contains('_watches[controller] = null')),
        reason: '$mechanism must not register the controller before onListen',
      );
    }
  });

  test('a debounced watchQuery does not emit a mid-burst window', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.watchQueryMethod(mechanism).body.toString();
      final guarded = source.contains(
        'if (debounce > Duration.zero && _mutations.isNotEmpty) {',
      );
      expect(
        guarded,
        mechanism != PersistenceMechanism.inMemory,
        reason:
            '$mechanism: a durable write suspends, so the debounce must wait '
            'for the chain to drain; the in-memory adapter has no chain',
      );
    }
  });

  test('the initial window bypasses the in-flight gate', () {
    final source = factory
        .watchQueryMethod(PersistenceMechanism.fileWal)
        .body
        .toString();
    // onListen emits the first snapshot directly: a blocked write for an
    // unrelated key must never suppress it forever (zuraffa#2540 finding 6).
    expect(source, contains('void emitNow() {'));
    expect(
      source,
      contains('_watches[controller] = detach;\n    emitNow();'),
      reason: 'onListen emits the first snapshot without the mutation gate',
    );
  });

  test('watchQuery on a disposed adapter closes instead of attaching', () {
    final persistent = factory
        .watchQueryMethod(PersistenceMechanism.sqlite)
        .body
        .toString();
    expect(
      persistent,
      contains('if (_disposed || _changes.isClosed) {'),
      reason: 'a durable adapter is disposed from _disposed onward',
    );
    final inMemory = factory
        .watchQueryMethod(PersistenceMechanism.inMemory)
        .body
        .toString();
    expect(
      inMemory,
      contains('if (_disposed || _changes.isClosed) {'),
      reason:
          'the in-memory adapter marks disposal before its first await, so a '
          'stream obtained before dispose must not attach after it',
    );
  });
}
