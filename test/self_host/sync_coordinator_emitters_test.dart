import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_coordinator_emitters.dart';

/// Pairing test for [SyncCoordinatorEmitters] (AGENTS.md rule 11): the extension is the
/// coordinator module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.coordinatorPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('coordinatorLibrary is exactly the emitted coordinator module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.coordinatorLibrary()));
  });

  test('the coordinator module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
    expect(body, contains('ZfaSyncRegistration'));
    expect(factory.registrationClass().name, 'ZfaSyncRegistration');
    expect(factory.coordinatorClass().name, 'ZfaSyncCoordinator');
  });

  /// Issue #1159: a conflicted fold must carry the tick's conflicts through
  /// to the report instead of keeping only their count.
  test('a conflicted fold carries the tick\'s conflict details', () {
    final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
    expect(body, contains('if (value.conflicts.isNotEmpty) {'));
    expect(body, contains('conflicts: value.conflicts,'));
  });
}
