import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_graphql_emitters.dart';

/// Pairing test for [SyncGraphqlEmitters] (AGENTS.md rule 11): the extension is the
/// GraphQL module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.graphqlPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('graphqlLibrary is exactly the emitted GraphQL module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.graphqlLibrary()));
  });

  test('the GraphQL module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.graphqlLibrary());
    expect(body, contains('GraphQLSyncTransport'));
    expect(factory.graphqlClass().name, 'GraphQLSyncTransport');
    expect(body, contains("message: 'syncPull answered a non-list entries',"));
  });

  test('the GraphQL module rejects a duplicate pull key', () {
    final body = CodeBuilderFactory.emit(factory.graphqlLibrary());
    expect(body, contains('if (patches.containsKey(key)) {'));
    expect(body, contains("code: 'sync.graphql.duplicate',"));
  });

  test('the GraphQL module catches the push patch encoder', () {
    final body = CodeBuilderFactory.emit(factory.graphqlLibrary());
    expect(body, contains('final Object? encodedPatch;'));
    expect(body, contains('encodedPatch = _encodePatch(entry.value);'));
    expect(body, contains("code: 'sync.graphql.patch',"));
  });
}
