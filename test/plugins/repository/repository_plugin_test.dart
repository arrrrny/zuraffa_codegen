import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = RepositoryPlugin(entities: ['User']);

  test('provides the repository capability and depends on entity', () {
    expect(plugin.id, 'repository');
    expect(plugin.provides, {Capability.repository});
    expect(plugin.dependsOn, {Capability.entity});
  });

  test('emits an abstract interface repository contract', () async {
    final op = (await plugin.plan(context())).operations.single;
    expect(op.path, 'lib/src/domain/repositories/user_repository.dart');
    expect(op.content, contains('abstract interface class UserRepository'));
    // The contract imports its entity by a relative path built from the same
    // snake-cased stem twice: a corrupted separator points the import at a
    // directory that does not exist, and the emitted file stops compiling.
    expect(op.content, contains("import '../entities/user/user.dart';"));
  });

  test('an empty entity list plans no operations', () async {
    final plan = await RepositoryPlugin(entities: const []).plan(context());
    expect(plan.operations, isEmpty);
  });

  group('store axes (zuraffa_codegen#231)', () {
    test(
      'a bare repository step emits the contract and nothing else',
      () async {
        final plan = await plugin.plan(context());
        expect(plan.operations, hasLength(1));
      },
    );

    test(
      '--store adds the store-bound data source beside the contract',
      () async {
        final plan = await RepositoryPlugin(
          entities: ['User'],
          store: true,
        ).plan(context());

        expect(plan.operations.map((op) => op.path), [
          'lib/src/domain/repositories/user_repository.dart',
          'lib/src/data/datasources/store_user_data_source.dart',
        ]);
        final source = plan.operations.last.content!;
        expect(source, contains('final class StoreUserDataSource'));
        expect(source, contains("import 'dart:async';"));
        expect(
          source,
          contains("import '../../domain/repositories/user_repository.dart';"),
        );
      },
    );

    test('--persistence emits the registration that binds the descriptor', () async {
      final plan = await RepositoryPlugin(
        entities: ['User'],
        persistence: StorePersistence.sqlite,
      ).plan(context());

      expect(
        plan.operations.map((op) => op.path),
        contains('lib/src/di/user_registration.dart'),
      );
      final source = plan.operations.last.content!;
      expect(source, contains('container.registry.register(User.descriptor)'));
      expect(source, contains('SqliteStoreDataSource<User>'));
      // `package:zuraffa` also re-exports `Result`, `AppFailure` and the store
      // types, so the registration must narrow that import to the symbols it
      // reaches — an unprefixed import would make each of those ambiguous.
      expect(
        source,
        contains(
          "import 'package:zuraffa/zuraffa.dart'\n"
          '    show\n'
          '        ZfaContainer,\n'
          '        SqliteStoreDataSource,\n'
          '        PersistentStoreRows,\n'
          '        Result,\n'
          '        AppFailure;',
        ),
      );
    });

    test(
      '--sync threads the outbox through the data source and the registration',
      () async {
        final plan = await RepositoryPlugin(
          entities: ['User'],
          store: true,
          persistence: StorePersistence.inMemory,
          sync: true,
        ).plan(context());

        final dataSource = plan.operations
            .firstWhere((op) => op.path.contains('datasources'))
            .content!;
        expect(dataSource, contains('ZfaSyncOutbox<User, String>'));

        final registration = plan.operations
            .firstWhere((op) => op.path.contains('di/'))
            .content!;
        expect(registration, contains('ZfaSyncOutbox<User, String>? outbox'));
        expect(
          registration,
          contains(
            'container.registerSyncOutbox(User.descriptor, syncOutbox);',
          ),
        );
        expect(
          registration,
          contains('ZfaContainer, InMemoryStoreDataSource, ZfaSyncOutbox;'),
        );
        expect(
          plan.operations.map((op) => op.path),
          contains('lib/src/sync/user_outbox_codec.dart'),
        );
      },
    );
  });
}
