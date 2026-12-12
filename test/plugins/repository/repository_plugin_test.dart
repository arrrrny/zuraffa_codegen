import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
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

  group('composite principal key (zuraffa_codegen#400)', () {
    /// The step `zfa make repository:Listing --store --spec
    /// '{"principalKey":["sellerId","sku"],"fields":{…}}'` produces.
    final composite = MakeStep(
      plugin: 'repository',
      target: 'Listing',
      spec: const <String, Object?>{
        'principalKey': <String>['sellerId', 'sku'],
        'fields': <String, Object?>{
          'sellerId': 'String',
          'sku': 'String',
          'title': 'String',
        },
        'store': true,
      },
    );

    test('the contract keys the point read by the entity key type', () async {
      final plan = await pluginFromStep(composite).plan(context());
      final contract = plan.operations.first.content!;

      // The composite identity is zorphy's generated record typedef, so the
      // accessor is named by role and the parameter IS the whole key.
      expect(
        contract,
        contains('Future<Result<Listing, AppFailure>> getByKey('),
      );
      expect(contract, contains('ListingKey id,'));
      expect(contract, isNot(contains('getById(String id')));
      // patch and delete take the same key type as the read.
      expect(
        contract,
        contains(
          'Future<Result<Listing, AppFailure>> patch(\n'
          '    ListingKey id,',
        ),
      );
      expect(
        contract,
        contains('Future<Result<void, AppFailure>> delete(ListingKey id,'),
      );
    });

    test('the data source destructures the key for the store', () async {
      final plan = await pluginFromStep(composite).plan(context());
      final source = plan.operations
          .firstWhere((op) => op.path.contains('datasources'))
          .content!;

      expect(source, contains('Future<Result<Listing, AppFailure>> getByKey('));
      expect(source, contains('adapter.read(_storeKey(id))'));
      expect(
        source,
        contains('Map<String, Object?> _storeKey(ListingKey key)'),
      );
      expect(source, contains("'sellerId': key.sellerId"));
      expect(source, contains("'sku': key.sku"));
      // patch destructures once and addresses every adapter call with it.
      expect(source, contains('final storeKey = _storeKey(id);'));
      expect(source, contains('adapter.patch(storeKey, delta)'));
      expect(source, contains('adapter.delete(_storeKey(id))'));
    });

    test('--sync is refused while the outbox cannot round-trip the key', () {
      // The outbox is generic over the entity's own key type, and the
      // descriptor's default key decoder cannot rebuild that record yet: a
      // generation that emitted it would fail at drain time, so it is exit 2.
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'repository',
            target: 'Listing',
            spec: {...composite.spec, 'sync': true},
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (error) => error.message,
            'message',
            contains('ListingKey'),
          ),
        ),
      );
    });
  });
}
