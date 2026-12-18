import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_wal_corruption_emitters.dart';

/// Pairing test for [PersistenceWalCorruptionEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the failure is a final exception type', () {
    final corruption = factory.walCorruption();
    expect(corruption.name, 'WalCorruption');
    expect(corruption.implements.map((t) => t.symbol), contains('Exception'));
  });

  test('the failure documents a torn tail as a half-written record', () {
    final corruption = factory.walCorruption();
    expect(
      corruption.docs.join('\n'),
      contains(
        'crash mid-append leaves a half-written record there, which is a '
        'different story from corruption in the middle of the log.',
      ),
    );
  });

  test('the torn-tail note tells a crash apart from mid-log corruption', () {
    expect(
      factory.walCorruption().docs.join('\n'),
      contains(
        'crash mid-append leaves a half-written record there, which is a '
        'different story from corruption in the middle of the log.',
      ),
    );
  });

  test('the failure is part of the emitted rows module', () {
    final content = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content!;

    expect(content, contains('WalCorruption'));
    expect(
      content,
      contains(
        'a crash mid-append leaves a half-written record there, which is a '
        'different story from corruption in the middle of the log.',
      ),
    );
  });
}
