import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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

  group('entity hosted by a dependency package (zuraffa_codegen#944)', () {
    late Directory app;
    late Directory commerce;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_repo_app_');
      commerce = Directory.systemTemp.createTempSync('zfa_repo_commerce_');
      _write(app, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        app,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
            {
              'name': 'commerce',
              'rootUri': p.toUri(commerce.path).toString(),
              'packageUri': 'lib/',
            },
          ],
        }),
      );
      _write(
        commerce,
        'lib/src/domain/entities/store_product/store_product.dart',
        'final class StoreProduct {}\n'
            'final class StoreProductPatch {}\n',
      );
      _write(
        commerce,
        'lib/src/domain/models/zfa_money.dart',
        'final class ZfaMoney {}\n',
      );
    });

    tearDown(() {
      if (app.existsSync()) app.deleteSync(recursive: true);
      if (commerce.existsSync()) commerce.deleteSync(recursive: true);
    });

    test('the emitted slice imports the owning package, not a local path', () async {
      final step = MakeStep(
        plugin: 'repository',
        target: 'StoreProduct',
        spec: const <String, Object?>{
          'fields': <String, Object?>{'id': 'ZfaMoney'},
          'store': true,
        },
      );

      final plan = await pluginFromStep(
        step,
        root: app.path,
      ).plan(GenerationContext.create(root: app.path));

      const entityUri =
          "import 'package:commerce/src/domain/entities/store_product/"
          "store_product.dart';";
      const moneyUri =
          "import 'package:commerce/src/domain/models/zfa_money.dart';";
      final contract = plan.operations
          .firstWhere((op) => op.path.contains('repositories'))
          .content!;
      expect(contract, contains(entityUri));
      expect(contract, contains(moneyUri));
      expect(
        contract,
        isNot(
          contains("import '../entities/store_product/store_product.dart';"),
        ),
      );

      final dataSource = plan.operations
          .firstWhere((op) => op.path.contains('datasources'))
          .content!;
      expect(dataSource, contains(entityUri));
      expect(dataSource, contains(moneyUri));
      expect(
        dataSource,
        isNot(
          contains(
            "import '../../domain/entities/store_product/store_product.dart';",
          ),
        ),
      );
    });

    test('an app the pubspec cannot name still imports the resolved URI', () async {
      // `rootPackage` is read from the root pubspec while the entity URI comes
      // from the package graph: with no pubspec name the resolved dependency
      // URI is the only import that can resolve (zuraffa_codegen#944 review).
      File('${app.path}/pubspec.yaml').deleteSync();
      final step = MakeStep(
        plugin: 'repository',
        target: 'StoreProduct',
        spec: const <String, Object?>{
          'fields': <String, Object?>{'id': 'ZfaMoney'},
        },
      );

      final plan = await pluginFromStep(
        step,
        root: app.path,
      ).plan(GenerationContext.create(root: app.path));

      final contract = plan.operations.first.content!;
      expect(
        contract,
        contains(
          "import 'package:commerce/src/domain/entities/store_product/"
          "store_product.dart';",
        ),
      );
      expect(
        contract,
        isNot(
          contains("import '../entities/store_product/store_product.dart';"),
        ),
      );
    });
  });

  group('principal key type identifier filter', () {
    late Directory app;
    late Directory commerce;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_repo_keyid_');
      commerce = Directory.systemTemp.createTempSync(
        'zfa_repo_keyid_commerce_',
      );
      _write(app, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        app,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
            {
              'name': 'commerce',
              'rootUri': p.toUri(commerce.path).toString(),
              'packageUri': 'lib/',
            },
          ],
        }),
      );
      _write(
        commerce,
        'lib/src/domain/entities/store_product/store_product.dart',
        'final class StoreProduct {}\n'
            'final class StoreProductPatch {}\n',
      );
      _write(commerce, 'lib/src/models/animal.dart', 'final class Animal {}\n');
      _write(commerce, 'lib/src/models/zebra.dart', 'final class Zebra {}\n');
      _write(
        commerce,
        'lib/src/models/legacy_id.dart',
        'final class legacyId {}\n',
      );
    });

    tearDown(() {
      if (app.existsSync()) app.deleteSync(recursive: true);
      if (commerce.existsSync()) commerce.deleteSync(recursive: true);
    });

    test(
      'resolves A- and Z-initial key types at the guard boundaries',
      () async {
        final step = MakeStep(
          plugin: 'repository',
          target: 'StoreProduct',
          spec: const <String, Object?>{
            'fields': <String, Object?>{'id': 'Map<Animal, Zebra>'},
            'store': true,
          },
        );
        final plan = await pluginFromStep(
          step,
          root: app.path,
        ).plan(GenerationContext.create(root: app.path));
        final contract = plan.operations
            .firstWhere((op) => op.path.contains('repositories'))
            .content!;
        // `Animal` starts at the guard's lowercase bound and `Zebra` at its
        // uppercase one: flipping either comparison drops one import.
        expect(
          contract,
          contains("import 'package:commerce/src/models/animal.dart';"),
        );
        expect(
          contract,
          contains("import 'package:commerce/src/models/zebra.dart';"),
        );
      },
    );

    test('does not resolve a lowercase identifier in the key type', () async {
      final step = MakeStep(
        plugin: 'repository',
        target: 'StoreProduct',
        spec: const <String, Object?>{
          'fields': <String, Object?>{'id': 'legacyId'},
          'store': true,
        },
      );
      final plan = await pluginFromStep(
        step,
        root: app.path,
      ).plan(GenerationContext.create(root: app.path));
      final contract = plan.operations
          .firstWhere((op) => op.path.contains('repositories'))
          .content!;
      // `legacyId` starts lowercase, so the identifier guard keeps it out of
      // the resolution request: commerce declares it but the contract never
      // imports it. An `&&`-to-`||` flip would resolve and import it.
      expect(
        contract,
        isNot(contains("import 'package:commerce/src/models/legacy_id")),
      );
      expect(
        contract,
        contains(
          "import 'package:commerce/src/domain/entities/store_product/store_product.dart';",
        ),
      );
    });
  });

  group('ambiguous key type fails loudly with the joined library list', () {
    late Directory app;
    late Directory commerce;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_repo_amb_');
      commerce = Directory.systemTemp.createTempSync('zfa_repo_amb_commerce_');
      _write(app, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        app,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
            {
              'name': 'commerce',
              'rootUri': p.toUri(commerce.path).toString(),
              'packageUri': 'lib/',
            },
          ],
        }),
      );
      _write(
        commerce,
        'lib/src/domain/entities/store_product/store_product.dart',
        'final class StoreProduct {}\n'
            'final class StoreProductPatch {}\n',
      );
      _write(commerce, 'lib/src/a/state.dart', 'final class NavState {}\n');
      _write(commerce, 'lib/src/b/state.dart', 'final class NavState {}\n');
    });

    tearDown(() {
      if (app.existsSync()) app.deleteSync(recursive: true);
      if (commerce.existsSync()) commerce.deleteSync(recursive: true);
    });

    test('lists every declaring library joined by a comma-space', () async {
      final step = MakeStep(
        plugin: 'repository',
        target: 'StoreProduct',
        spec: const <String, Object?>{
          'fields': <String, Object?>{'id': 'NavState'},
          'store': true,
        },
      );
      await expectLater(
        pluginFromStep(
          step,
          root: app.path,
        ).plan(GenerationContext.create(root: app.path)),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('package:commerce/src/a/state.dart'),
              contains('package:commerce/src/b/state.dart'),
              // pins the `join(', ')`: a removed call drops both paths and a
              // bare `join(',')` drops the space before the second URI
              contains(', package:commerce'),
            ),
          ),
        ),
      );
    });
  });

  group('app-owned entity imports the local path', () {
    late Directory app;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_repo_local_');
      _write(app, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        app,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          ],
        }),
      );
      _write(
        app,
        'lib/src/domain/entities/store_product/store_product.dart',
        'final class StoreProduct {}\n'
            'final class StoreProductPatch {}\n',
      );
    });

    tearDown(() => app.deleteSync(recursive: true));

    test(
      'imports the app-owned entity relatively, not by package URI',
      () async {
        final step = MakeStep(
          plugin: 'repository',
          target: 'StoreProduct',
          spec: const <String, Object?>{
            'fields': <String, Object?>{'id': 'String'},
            'store': true,
          },
        );
        final plan = await pluginFromStep(
          step,
          root: app.path,
        ).plan(GenerationContext.create(root: app.path));
        final contract = plan.operations
            .firstWhere((op) => op.path.contains('repositories'))
            .content!;
        // The resolved URI is the app's own package, so `entityDirective`
        // returns the local relative path instead of a `package:` URI.
        expect(
          contract,
          contains("import '../entities/store_product/store_product.dart';"),
        );
        expect(
          contract,
          isNot(contains("import 'package:shop_app/src/domain/entities/")),
        );
      },
    );
  });

  group('sync library relative paths', () {
    test(
      'the outbox codec and registration import the entity and codec exactly',
      () async {
        final plan = await RepositoryPlugin(
          entities: ['User'],
          store: true,
          persistence: StorePersistence.inMemory,
          sync: true,
        ).plan(context());
        final outboxCodec = plan.operations
            .firstWhere((op) => op.path.contains('sync/'))
            .content!;
        final registration = plan.operations
            .firstWhere((op) => op.path.contains('di/'))
            .content!;
        // The mutation engine's regex flips the `/` inside these path
        // literals (builtin.arith.div), corrupting the generated import; the
        // exact relative paths pin them and kill that mutant.
        expect(
          outboxCodec,
          contains("import '../domain/entities/user/user.dart';"),
        );
        expect(
          registration,
          contains("import '../domain/entities/user/user.dart';"),
        );
        expect(
          registration,
          contains("import '../sync/user_outbox_codec.dart';"),
        );
      },
    );
  });
  group('a root entity at a custom path keeps its package URI (issue #2164)', () {
    late Directory app;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_repo_custom_');
      addTearDown(() => app.deleteSync(recursive: true));
      _write(app, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        app,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          ],
        }),
      );
      // The entity lives OFF the default
      // src/domain/entities/<snake>/<snake>.dart path, inside the root package.
      _write(
        app,
        'lib/src/domain/models/custom/store_product.dart',
        'final class StoreProduct {}\n'
            'final class StoreProductPatch {}\n',
      );
    });

    test(
      'the repository imports the custom package URI, not a default path',
      () async {
        final step = MakeStep(
          plugin: 'repository',
          target: 'StoreProduct',
          spec: const <String, Object?>{
            'fields': <String, Object?>{'id': 'String'},
            'store': true,
          },
        );
        final plan = await pluginFromStep(
          step,
          root: app.path,
        ).plan(GenerationContext.create(root: app.path));
        final contract = plan.operations
            .firstWhere((op) => op.path.contains('repositories'))
            .content!;
        // The entity is not at the default entity path, so the package-local
        // relative fallback must not be used: the resolved package URI is.
        expect(
          contract,
          contains(
            'package:shop_app/src/domain/models/custom/store_product.dart',
          ),
        );
        expect(
          contract,
          isNot(
            contains("import '../entities/store_product/store_product.dart';"),
          ),
        );
      },
    );
  });
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
