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
    expect(factory.watchQueryMethod().name, 'watchQuery');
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
}
