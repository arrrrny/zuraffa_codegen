import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterStreamEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('each stream member names its kernel port method', () {
    expect(factory.queryMethod().name, 'query');
    expect(factory.snapshotMethod().name, '_snapshot');
    expect(factory.watchMethod().name, 'watch');
    expect(
      factory.watchQueryMethod(PersistenceMechanism.fileWal).name,
      'watchQuery',
    );
    expect(factory.notifyMethod().name, '_notify');
    expect(factory.disposeMethod(PersistenceMechanism.fileWal).name, 'dispose');
    expect(factory.loadMethod(PersistenceMechanism.fileWal).name, 'load');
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
      contains('if (_changes.isClosed) {'),
      reason: 'the in-memory adapter has no _disposed flag',
    );
  });

  test(
    'dispose drains the chain through a configurable timeout (issue #1197)',
    () {
      final source = factory
          .disposeMethod(PersistenceMechanism.fileWal)
          .body
          .toString();
      expect(
        source,
        contains('.timeout(_disposeTimeout)'),
        reason: 'the mutation drain timeout must be configurable',
      );
      expect(
        source,
        contains('on TimeoutException'),
        reason: 'an undrained chain must be reported, never silently dropped',
      );
      expect(source, contains('throw TimeoutException('));
      expect(
        RegExp(r'const Duration\(seconds: 1\)').allMatches(source).length,
        1,
        reason:
            'only the watch-controller close stays bounded at 1s (a paused '
            'subscription defers its done event); the mutation drain no longer '
            'truncates at 1s',
      );
    },
  );

  test('the emitted dispose documents its timeout (issue #1197)', () {
    final durableDocs = factory
        .disposeMethod(PersistenceMechanism.fileWal)
        .docs
        .join('\n');
    expect(
      durableDocs,
      contains('disposeTimeout'),
      reason: 'a caller must learn the drain bound is configurable',
    );
    expect(
      durableDocs,
      contains('TimeoutException'),
      reason: 'a shutdown path must know dispose can throw',
    );
    final inMemoryDocs = factory
        .disposeMethod(PersistenceMechanism.inMemory)
        .docs
        .join('\n');
    expect(
      inMemoryDocs,
      isNot(contains('TimeoutException')),
      reason: 'an in-memory adapter has no mutation chain to drain',
    );
  });
}
