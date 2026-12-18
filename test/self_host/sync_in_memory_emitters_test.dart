import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_in_memory_emitters.dart';

/// Pairing test for [SyncInMemoryEmitters] (AGENTS.md rule 11): the extension is the
/// in-memory module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.inMemoryPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('inMemoryLibrary is exactly the emitted in-memory module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.inMemoryLibrary()));
  });

  test('the in-memory module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.inMemoryLibrary());
    expect(body, contains('InMemorySyncTransport'));
    expect(factory.inMemoryClass().name, 'InMemorySyncTransport');
    expect(
      body,
      contains(r"message: 'the in-memory remote no longer holds $cursor',"),
    );
  });
}
