import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:test/test.dart';
import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the store-binding emitter (AGENTS.md rules 4 and 15,
/// zuraffa_codegen#231).
///
/// The unit and golden suites assert what the emitter *says*. That is how
/// `RoutePlugin` shipped an uncompilable `ZfaRoute(...)` and stayed green — a
/// `contains(...)` suite is syntax, never semantics. This gate writes the
/// emitter's real output into a throwaway package that resolves the **real**
/// `zuraffa` facade and `zuraffa_core`, then runs `dart analyze --fatal-infos`
/// over it.
///
/// The facade is the one THIS repository emits, not a published release: the
/// registration calls container methods (`registerStoreAdapter`,
/// `registerSyncOutbox`, `storeAdapter`) that only exist once the facade carries
/// this generator's `ZfaContainer` (zuraffa_codegen#393). A pub-resolved facade
/// lags the emitter by a release, and the gate would be red for a correct
/// emission.
///
/// It also probes the adapter surface the binding consumes **by name with the
/// exact argument shapes the emitter passes**, so a re-export cannot hide a
/// mismatch:
///
///   * `ZfaStoreAdapter<T>` — `read(Object)`, `readAll()`, `upsert(T)`,
///     `patch(Object, ZorphyPatch<T>)`, `delete(Object)`;
///   * the generated adapter the `--persistence=sqlite` registration resolves —
///     `SqliteStoreDataSource<T>`, whose `query({where})`, `watch({where})` and
///     `load()` are the extras beyond the interface.
///
/// The entity is not hand-written: `test/plugins/repository/fixtures/
/// store_product/entity/` holds the 3-field `Product` the **zorphy CLI**
/// produced, checked in verbatim (AGENTS.md rule 12). The composite
/// `store_listing/entity/` fixture is the same CLI's `Listing`, declared
/// `principalKey: [#sellerId, #sku]` (zuraffa_codegen#400).
void main() {
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('zcg_store_compiles_');
  });

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  test(
    'the emitted store binding compiles against the real zuraffa facade',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved zuraffa_core '
          'dependency',
        );
        return;
      }

      // The facade this repository emits, built beside the app.
      final facade = Directory('${project.path}/zuraffa')..createSync();
      final manifest = ManifestReader(
        coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
      ).read();
      for (final op in ZuraffaPackageEmitter().emit(manifest)) {
        final file = File('${facade.path}/${op.path}');
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(op.content!);
      }
      overrideCore(facade, coreRoot);

      final app = Directory('${project.path}/app')..createSync();
      // The fixture entity is generated at the zorphy line THIS checkout
      // resolves, so the gate resolves the same roots: caret constraints let a
      // newer zorphy release in (3.4.0 added the abstract `indexes` getter) and
      // turned the gate red for a fixture regeneration nobody did.
      final zorphyRoot = resolvedPackageRoot('zorphy');
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      final overrides = <String>[
        'dependency_overrides:\n',
        '  zuraffa_core:\n',
        '    path: ${coreRoot.path}\n',
        if (zorphyRoot != null) '  zorphy:\n    path: ${zorphyRoot.path}\n',
        if (annotationRoot != null)
          '  zorphy_annotation:\n    path: ${annotationRoot.path}\n',
      ].join();
      File('${app.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_store_compiles\n'
        'publish_to: none\n'
        'environment:\n'
        '  sdk: $emittedSdkConstraint\n'
        'dependencies:\n'
        // `zuraffa` is the facade this repo emits: the registration resolves
        // its store adapter, `ZfaContainer` and `PersistentStoreRows` from it;
        // `zuraffa_core` is the kernel the data source names
        // `ZfaStoreAdapter` / `Result` / `ZfaQuery` from.
        '  zorphy: ^3.3.0\n'
        '  zorphy_annotation: ^3.3.1\n'
        '  zuraffa:\n'
        '    path: ../zuraffa\n'
        '  zuraffa_core: ^8.0.0-dev.14\n'
        '$overrides',
      );
      final lib = Directory('${app.path}/lib');
      for (final name in <String>['product.dart', 'product.zorphy.dart']) {
        _copyFixture(
          'entity/$name',
          '${lib.path}/src/domain/entities/product/$name',
        );
      }
      for (final name in <String>['listing.dart', 'listing.zorphy.dart']) {
        _copyFixture(
          'entity/$name',
          '${lib.path}/src/domain/entities/listing/$name',
          from: _listingFixtures,
        );
      }
      for (final MapEntry<String, String> emitted in _emittedFiles.entries) {
        _copyFixture(emitted.value, '${lib.path}/${emitted.key}');
      }
      // The composite Listing repository interface (sync-independent — the
      // interface does not change with --sync; the generator writes the data
      // source / outbox codec / registration).
      _copyFixture(
        'src_domain_repositories_listing_repository.dart.golden',
        '${lib.path}/src/domain/repositories/listing_repository.dart',
        from: _listingFixtures,
      );
      // The composite Listing is emitted SYNCED here (not copied from the
      // non-sync golden) so the runtime check drives the fixed composite
      // save/patch outbox path through the real facade.
      await _emitSyncedListing(app);
      File('${lib.path}/adapter_probe.dart').writeAsStringSync(_probe);

      // Analyzed with the rest, then run: the gate proves the bytes compile,
      // the behavior check proves the semantics the factory suite pins as
      // strings actually hold against the real kernel types.
      File('${app.path}/behavior_check.dart')
          .writeAsStringSync(_behaviorFor(resolvedCoreVersion()));

      // A consumer gates on `dart analyze --fatal-infos` with its own lint
      // set, and the analyzer enables no lint by default. The
      // `prefer_initializing_formals` lint is the one zuraffa_codegen#566 was
      // reported against, so the gate enables it rather than passing on a
      // lint-free analysis.
      File('${app.path}/analysis_options.yaml').writeAsStringSync(
        'linter:\n'
        '  rules:\n'
        '    - prefer_initializing_formals\n',
      );

      _expectAnalyzesClean(app);
      _expectPartialKeyRejected(app);
      _expectBehaviorPasses(app);
    },
  );

  test('the probe names every adapter operation the emitter relies on', () {
    // A gate that quietly stopped probing is the failure mode the inventory
    // exists for: assert the probe body itself, so deleting an operation from it
    // is a red test, not a silent weakening.
    for (final operation in <String>[
      'adapter.read(key)',
      'adapter.readAll()',
      'adapter.upsert(entity)',
      'adapter.patch(key, ProductPatch.diff(entity, entity))',
      'adapter.compareAndSet(',
      'adapter.delete(key)',
      'adapter.query(where: where)',
      'adapter.watch(where: where)',
      'adapter.load()',
      // The outbox codec's four members, probed through the interface so a
      // renamed kernel member is a red gate, not a silent emission.
      'codec.encodeKey(',
      'codec.encodePatch(',
      'codec.decodeKey(',
      'codec.decodePatch(',
    ]) {
      expect(_probe, contains(operation));
    }
  });
}

/// The three files the `--store --persistence=sqlite --sync` emission produces,
/// keyed by their path inside the throwaway package.
///
/// They are copied from the checked-in goldens, so the gate and the golden pin
/// one set of bytes: the golden proves the bytes did not drift, the gate proves
/// those bytes compile.
const Map<String, String> _emittedFiles = <String, String>{
  'src/domain/repositories/product_repository.dart':
      'src_domain_repositories_product_repository.dart.golden',
  'src/data/datasources/store_product_data_source.dart':
      'src_data_datasources_store_product_data_source.dart.golden',
  'src/di/product_registration.dart': 'src_di_product_registration.dart.golden',
  'src/sync/product_outbox_codec.dart':
      'src_sync_product_outbox_codec.dart.golden',
};

/// The composite principal key the runtime check drives (issue #2146).
final EntityKey _runtimeListingKey = EntityKey(
  type: 'ListingKey',
  components: <String>['sellerId', 'sku'],
);

/// Writes the synced composite Listing through the factories directly —
/// data source (fixed composite save/patch + abort guard), outbox codec
/// (descriptor-based encodeKey), and registration — with the import sets the
/// checked-in goldens use, into [app].
///
/// The make CLI's `--sync` guard (`_requireWireExactKey`) rejects a record
/// principal key before emission, but the emitters themselves handle composite
/// keys; the runtime check drives those same emitters directly to prove the
/// fixed bytes compile and behave against the real facade.
Future<void> _emitSyncedListing(Directory app) async {
  void write(String path, String content) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  write(
    '${app.path}/lib/src/data/datasources/store_listing_data_source.dart',
    CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import('dart:async'),
            Directive.import('package:zuraffa_core/zuraffa_core.dart'),
            Directive.import('../../domain/entities/listing/listing.dart'),
            Directive.import(
              '../../domain/repositories/listing_repository.dart',
            ),
          ])
          ..body.add(
            StoreBindingFactory().dataSource(
              'Listing',
              sync: true,
              key: _runtimeListingKey,
            ),
          ),
      ),
      coreVersion: resolvedCoreVersion(),
    ),
  );

  write(
    '${app.path}/lib/src/sync/listing_outbox_codec.dart',
    CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import('package:zuraffa_core/zuraffa_core.dart'),
            Directive.import('../domain/entities/listing/listing.dart'),
          ])
          ..body.add(
            StoreBindingFactory().outboxCodec('Listing', _runtimeListingKey),
          ),
      ),
      coreVersion: resolvedCoreVersion(),
    ),
  );

  write(
    '${app.path}/lib/src/di/listing_registration.dart',
    CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import(
              'package:zuraffa/zuraffa.dart',
              show: [
                'ZfaContainer',
                'SqliteStoreDataSource',
                'PersistentStoreRows',
                'Result',
                'AppFailure',
                'ZfaSyncOutbox',
              ],
            ),
            Directive.import('../domain/entities/listing/listing.dart'),
            Directive.import('../sync/listing_outbox_codec.dart'),
          ])
          ..body.add(
            StoreBindingFactory().registration(
              'Listing',
              StorePersistence.sqlite,
              sync: true,
              key: _runtimeListingKey,
            ),
          ),
      ),
      coreVersion: resolvedCoreVersion(),
    ),
  );
}

const String _fixtures = 'test/plugins/repository/fixtures/store_product';
const String _listingFixtures =
    'test/plugins/repository/fixtures/store_listing';

/// The probe: the adapter surface, by name, with the emitter's argument shapes.
///
/// `package:zuraffa` is imported unprefixed (it is what a consumer app has) and
/// `package:zuraffa_core` is prefixed, because the facade's allowlist does not
/// re-export every kernel symbol — the prefix is what keeps the two unambiguous.
const String _probe = '''
import 'package:zorphy_annotation/zorphy_annotation.dart' show ZorphyLessThan;
import 'package:zuraffa/zuraffa.dart';
import 'package:zuraffa_core/zuraffa_core.dart' as core;

import 'src/data/datasources/store_listing_data_source.dart';
import 'src/data/datasources/store_product_data_source.dart';
import 'src/di/listing_registration.dart';
import 'src/di/product_registration.dart';
import 'src/domain/entities/listing/listing.dart';
import 'src/domain/entities/product/product.dart';
import 'src/sync/product_outbox_codec.dart';

/// The six adapter operations the binding consumes, by name, with the exact
/// argument shapes the emitter passes.
Future<void> probeAdapter(
  core.ZfaStoreAdapter<Product> adapter,
  Product entity,
) async {
  final key = Product.descriptor.zfaPrincipalKeyOf(entity);
  await adapter.read(key);
  await adapter.readAll();
  await adapter.upsert(entity);
  await adapter.patch(key, ProductPatch.diff(entity, entity));
  await adapter.compareAndSet(key, (current) => true, (current) => entity);
  await adapter.delete(key);
}

/// The composite-key surface (zuraffa_codegen#400): the point read takes the
/// whole key record, and patch / delete take the same type.
Future<void> probeCompositeKey(
  StoreListingDataSource repository,
  ZfaContext ctx,
) async {
  const key = (sellerId: 'acme', sku: 'A1');
  const before = Listing.fromTrusted(sellerId: 'acme', sku: 'A1', title: 'a');
  const after = Listing.fromTrusted(sellerId: 'acme', sku: 'A1', title: 'b');
  await repository.getByKey(key, ctx);
  await repository.patch(key, ListingPatch.diff(before, after), ctx);
  await repository.compareAndSet(key, (current) => true, (current) => after, ctx);
  await repository.delete(key, ctx);
}

/// The generated adapter the registration resolves: its interface operations
/// plus the `query` / `watch` / `load` extras the facade exports.
Future<void> probeGeneratedAdapter(
  core.ZfaStore store,
  PersistentStoreRows rows,
  Product entity,
) async {
  final adapter = SqliteStoreDataSource<Product>(
    store,
    Product.descriptor,
    rows: rows,
  );
  await probeAdapter(adapter, entity);
  final where = ZorphyLessThan<Product, int>(ProductFields.price, 10);
  adapter.query(where: where).all();
  await adapter.watch(where: where).first;
  await adapter.load();
  final repository = StoreProductDataSource(adapter);
  await repository.compareAndSet(
    entity.id,
    (current) => current == null,
    (current) => entity,
    ZfaContext.root(traceId: 'probe'),
  );
  await repository.dispose();
}

/// The registration unit itself, called with the shape the emitter emits: it
/// keeps the adapter (and outbox) on the container and folds a failed
/// hydration through [Result] (zuraffa_codegen#393, #375).
Future<Result<void, AppFailure>> probeRegistration(
  ZfaContainer container,
  PersistentStoreRows rows,
  ZfaSyncOutbox<Product, String>? outbox,
) => registerProduct(container, rows: rows, outbox: outbox);

/// The composite entity's registration: no outbox axis, same returned shape.
Future<Result<void, AppFailure>> probeCompositeRegistration(
  ZfaContainer container,
  PersistentStoreRows rows,
) => registerListing(container, rows: rows);

/// The generated outbox codec: every [core.ZfaOutboxCodec] member with the
/// exact argument shapes the emitter emits.
void probeOutboxCodec(Product entity) {
  core.ZfaOutboxCodec<Product, String> codec = const ProductOutboxCodec();
  final keyWire = codec.encodeKey('id');
  codec.encodePatch(ProductPatch.diff(entity, entity));
  codec.decodeKey(keyWire);
  codec.decodePatch(<String, Object?>{});
}

/// The container surface the registration calls, by name.
ZfaStoreAdapter<Product>? probeResolve(ZfaContainer container) =>
    container.storeAdapter<Product>(Product.descriptor);
''';

/// The behavioral check: drives the emitted data source against the real
/// kernel types with a real store and a real outbox.
///
/// The factory suite pins the emitted text; this proves the text's semantics
/// at runtime, which is what a `contains(...)` assertion can never do: a
/// no-op write enqueues nothing, a failed enqueue leaves the local row as it
/// was (create deleted, patch reverted), and a rollback that itself fails is
/// surfaced as a [CompositeAbortFailure] instead of a clean `Err`.
///
/// The behavioural check, with the kernel imports its target needs.
///
/// It drives `FaultInjectingStoreAdapter`, which `zuraffa_core` 8.0.0-dev.34
/// moved out of `durable.dart` into the test-only `testing.dart` (kernel
/// #294/#302). Below that line the class is still reachable through the runtime
/// barrel, where importing `testing.dart` would be an unused import — so the
/// import set and the reference both follow the kernel being compiled against.
String _behaviorFor(String coreVersion) {
  var source = _behaviorSource;
  if (!proofMachineryLivesInTesting(coreVersion)) return source;
  source = source.replaceFirst(
    "import 'package:zuraffa_core/zuraffa_core.dart' as core;",
    "import 'package:zuraffa_core/testing.dart' as coreTesting;\n"
        "import 'package:zuraffa_core/zuraffa_core.dart' as core;",
  );
  return source.replaceFirst(
    'core.FaultInjectingStoreAdapter<Product>',
    'coreTesting.FaultInjectingStoreAdapter<Product>',
  );
}

/// The outbox is real (`ZfaSyncOutbox` over an in-memory or a throwing
/// storage), and the adapter is the kernel's `FaultInjectingStoreAdapter`, so
/// the rollback can be made to fail only on the compensating write.
const String _behaviorSource = r'''
import 'package:zuraffa/zuraffa.dart';
import 'package:zuraffa_core/zuraffa_core.dart' as core;

import 'package:zcg_store_compiles/src/data/datasources/store_listing_data_source.dart';
import 'package:zcg_store_compiles/src/data/datasources/store_product_data_source.dart';
import 'package:zcg_store_compiles/src/domain/entities/listing/listing.dart';
import 'package:zcg_store_compiles/src/domain/entities/product/product.dart';
import 'package:zcg_store_compiles/src/sync/product_outbox_codec.dart';
import 'package:zcg_store_compiles/src/sync/listing_outbox_codec.dart';

Future<void> main() async {
  final ctx = ZfaContext.root(traceId: 'behavior');
  const original = Product.fromTrusted(id: 'p1', name: 'Pen', price: 3);
  final updated = original.copyWith(price: 7);

  final store = core.ZfaStore(
    registry: core.ZfaTypeRegistry(
      <ZorphyEntityDescriptor>[Product.descriptor, Listing.descriptor],
    ),
  );
  final adapter = InMemoryStoreDataSource<Product>(
    store,
    Product.descriptor,
  );
  final outbox = ZfaSyncOutbox<Product, String>(
    storage: core.InMemoryOutboxStorage(),
    codec: const ProductOutboxCodec(),
  );
  final repository = StoreProductDataSource(adapter, outbox: outbox);

  _require((await repository.save(original, ctx)).isOk, 'the create save');
  final afterCreate = await outbox.pendingCount;
  _require(afterCreate == 1, 'a create enqueues one patch');
  _require((await repository.save(original, ctx)).isOk, 'the no-op save');
  _require(
    await outbox.pendingCount == afterCreate,
    'a no-op save enqueues nothing',
  );

  final failingOutbox = ZfaSyncOutbox<Product, String>(
    storage: _FailingOutboxStorage(),
    codec: const ProductOutboxCodec(),
  );
  final guarded = StoreProductDataSource(adapter, outbox: failingOutbox);
  final created = await guarded.save(
    const Product.fromTrusted(id: 'p2', name: 'Pencil', price: 1),
    ctx,
  );
  _require(created.isErr, 'a failed enqueue answers Err');
  _require(
    (await adapter.read('p2')).valueOrNull == null,
    'a failed create save deletes the row',
  );

  final patched = await guarded.patch(
    'p1',
    ProductPatch.diff(original, updated),
    ctx,
  );
  _require(patched.isErr, 'a failed patch enqueue answers Err');
  _require(
    (await adapter.read('p1')).valueOrNull?.price == 3,
    'a failed patch enqueue reverts the delta',
  );

  // The claim mutation is ONE atomic conditional write: the predicate sees the
  // stored row, the builder replaces it, and a refused predicate writes
  // nothing and answers Ok(null).
  final claim = await repository.compareAndSet(
    'p1',
    (current) => current?.price == 3,
    (current) => current!.copyWith(price: 5),
    ctx,
  );
  _require(claim.isOk, 'a claim CAS is Ok');
  _require(claim.valueOrNull?.price == 5, 'a claim CAS returns the replacement');
  _require(
    (await adapter.read('p1')).valueOrNull?.price == 5,
    'a claim CAS wrote the replacement',
  );
  final refused = await repository.compareAndSet(
    'p1',
    (current) => current == null,
    (current) => original,
    ctx,
  );
  _require(refused.isOk, 'a refused CAS is Ok');
  _require(refused.valueOrNull == null, 'a refused CAS carries null');
  _require(
    (await adapter.read('p1')).valueOrNull?.price == 5,
    'a refused CAS wrote nothing',
  );

  final faulty = core.FaultInjectingStoreAdapter<Product>(adapter);
  final composited = StoreProductDataSource(faulty, outbox: failingOutbox);
  faulty.inject(
    core.ZfaStoreOp.delete,
    AppFailure.storage(message: 'rollback died'),
  );
  final failed = await composited.save(
    const Product.fromTrusted(id: 'p3', name: 'Eraser', price: 2),
    ctx,
  );
  final failure = failed.errorOrNull;
  _require(
    failure is core.CompositeAbortFailure,
    'a failed rollback answers a CompositeAbortFailure',
  );
  _require(
    (failure as core.CompositeAbortFailure).failures.length == 2,
    'the composite carries the enqueue and the rollback failure',
  );

  // The composite point read: the record the repository takes addresses the
  // same row the descriptor wrote (zuraffa_codegen#400). A repository that
  // passed the record straight to the store would answer NotFound for a row
  // that is there.
  const listing = Listing.fromTrusted(
    sellerId: 'acme',
    sku: 'A1',
    title: 'Widget',
  );
  final listingAdapter = InMemoryStoreDataSource<Listing>(
    store,
    Listing.descriptor,
  );
  _require(
    (await listingAdapter.upsert(listing)).isOk,
    'the composite listing write',
  );
  final listingRepository = StoreListingDataSource(listingAdapter);
  final found = await listingRepository.getByKey(
    (sellerId: 'acme', sku: 'A1'),
    ctx,
  );
  _require(found.isOk, 'a read with the complete key returns the entity');
  _require(
    found.valueOrNull?.title == 'Widget',
    'the composite read returns the stored row',
  );
  final absent = await listingRepository.getByKey(
    (sellerId: 'acme', sku: 'B2'),
    ctx,
  );
  _require(absent.isErr, 'an absent composite key answers Err');

  // The composite row is addressed by its components map, so the conditional
  // write reaches the same row a written composite key addresses.
  final listingClaim = await listingRepository.compareAndSet(
    (sellerId: 'acme', sku: 'A1'),
    (current) => current?.title == 'Widget',
    (current) => current!.copyWith(title: 'Claimed'),
    ctx,
  );
  _require(listingClaim.isOk, 'a composite CAS is Ok');
  _require(
    listingClaim.valueOrNull?.title == 'Claimed',
    'a composite CAS wrote the replacement',
  );

  // The synced composite save/patch (issue #2146): the outbox takes the typed
  // record, and a cancelled ctx short-circuits before any adapter write.
  //
  // Proof shape: with the pre-fix emitter a synced composite save threw a
  // TypeError casting the components Map to the key record, so it answered Err
  // and wrote nothing; now it succeeds and enqueues. A cancelled ctx must
  // answer Err and leave the row untouched — without the abort guard the write
  // would have gone through.
  final syncedListingAdapter = InMemoryStoreDataSource<Listing>(
    store,
    Listing.descriptor,
  );
  final syncedOutbox = ZfaSyncOutbox<Listing, ListingKey>(
    storage: core.InMemoryOutboxStorage(),
    codec: const ListingOutboxCodec(),
  );
  final syncedListing =
      StoreListingDataSource(syncedListingAdapter, outbox: syncedOutbox);
  final listingSeed = Listing.fromTrusted(
    sellerId: 'acme',
    sku: 'A1',
    title: 'Seed',
  );
  final syncedSave = await syncedListing.save(listingSeed, ctx);
  _require(syncedSave.isOk, 'a synced composite save succeeds');
  _require(
    await syncedOutbox.pendingCount == 1,
    'a synced composite save enqueues one patch',
  );
  final savedRow =
      await syncedListing.getByKey((sellerId: 'acme', sku: 'A1'), ctx);
  _require(
    savedRow.isOk && savedRow.valueOrNull?.title == 'Seed',
    'the synced composite save wrote the row under the record key',
  );

  // A failed enqueue rolls the composite row back (delete under the record
  // key); a failed patch reverts via the inverted delta (components map).
  final failingListingOutbox = ZfaSyncOutbox<Listing, ListingKey>(
    storage: _FailingOutboxStorage(),
    codec: const ListingOutboxCodec(),
  );
  final guardedListing =
      StoreListingDataSource(syncedListingAdapter, outbox: failingListingOutbox);
  final failedCreate = await guardedListing.save(
    const Listing.fromTrusted(sellerId: 'acme', sku: 'B2', title: 'Nope'),
    ctx,
  );
  _require(failedCreate.isErr, 'a failed synced composite save answers Err');
  final b2 = await syncedListing.getByKey((sellerId: 'acme', sku: 'B2'), ctx);
  _require(b2.isErr, 'a failed synced composite save deletes the row');
  final failedPatch = await guardedListing.patch(
    (sellerId: 'acme', sku: 'A1'),
    ListingPatch.diff(listingSeed, listingSeed.copyWith(title: 'Changed')),
    ctx,
  );
  _require(failedPatch.isErr, 'a failed synced composite patch answers Err');
  final reverted =
      await syncedListing.getByKey((sellerId: 'acme', sku: 'A1'), ctx);
  _require(
    reverted.valueOrNull?.title == 'Seed',
    'a failed synced composite patch reverts the delta',
  );

  // A cancelled ctx short-circuits save and patch before any adapter write:
  // both answer Err and leave the rows untouched (without the guard they would
  // have written).
  final cancelledCtx = ZfaContext.root(
    cancellation: core.CancellationToken()..cancel(),
  );
  final cancelledSave = await syncedListing.save(
    const Listing.fromTrusted(sellerId: 'acme', sku: 'C3', title: 'Nope'),
    cancelledCtx,
  );
  _require(cancelledSave.isErr, 'a cancelled save answers Err');
  final c3 = await syncedListing.getByKey((sellerId: 'acme', sku: 'C3'), ctx);
  _require(c3.isErr, 'a cancelled save wrote no row');
  final cancelledPatch = await syncedListing.patch(
    (sellerId: 'acme', sku: 'A1'),
    ListingPatch.diff(listingSeed, listingSeed.copyWith(title: 'Nope')),
    cancelledCtx,
  );
  _require(cancelledPatch.isErr, 'a cancelled patch answers Err');
  final a1cancelled =
      await syncedListing.getByKey((sellerId: 'acme', sku: 'A1'), ctx);
  _require(
    a1cancelled.valueOrNull?.title == 'Seed',
    'a cancelled patch wrote no row',
  );
}

void _require(bool condition, String what) {
  if (!condition) throw StateError('behavior check failed: $what');
}

/// An outbox storage whose every write throws: the enqueue failure under test.
final class _FailingOutboxStorage implements core.ZfaOutboxStorage {
  @override
  Future<void> enqueue(core.ZfaOutboxEntry entry) async =>
      throw StateError('outbox unavailable');

  @override
  Future<void> upsert(core.ZfaOutboxEntry entry) async =>
      throw StateError('outbox unavailable');

  @override
  Future<core.ZfaOutboxEntry?> findByKey(
    String entityType,
    Map<String, Object?> entityKeyWire,
  ) async => null;

  @override
  Future<List<core.ZfaOutboxEntry>> readPending() async =>
      <core.ZfaOutboxEntry>[];

  @override
  Future<List<core.ZfaOutboxEntry>> readDue(
    int nowMillis, {
    int? limit,
  }) async => <core.ZfaOutboxEntry>[];

  @override
  Future<void> markDelivered(String entryId) async {}

  @override
  Future<void> stampAttempt(
    Iterable<String> entryIds, {
    required int attemptDelta,
    required int nextRetryAtMillis,
    required String lastError,
  }) async {}

  @override
  Future<void> compactDelivered() async {}

  // zuraffa_core's `ZfaOutboxStorage` carries the pull cursor as well: a double
  // that omits the three members does not compile against the resolved kernel,
  // so the gate would fail before the enqueue failure under test ran. The
  // cursor is the outbox's own write surface here — every write throws, and the
  // read that seeds a full pull answers `null`.
  @override
  Future<String?> loadCursor() async => null;

  @override
  Future<void> saveCursor(String cursor) async =>
      throw StateError('outbox unavailable');

  @override
  Future<void> clearCursor() async =>
      throw StateError('outbox unavailable');
}
''';

/// Copies [relative] out of the fixture tree into [destination].
void _copyFixture(
  String relative,
  String destination, {
  String from = _fixtures,
}) {
  final source = File('$from/$relative');
  expect(source.existsSync(), isTrue, reason: 'missing fixture ${source.path}');
  final target = File(destination)..parent.createSync(recursive: true);
  target.writeAsStringSync(source.readAsStringSync());
}

/// The environment every subprocess in the throwaway package runs with.
Map<String, String> get _pubEnvironment => <String, String>{
  if (Platform.environment['PUB_CACHE'] case final String cache)
    if (cache.isNotEmpty) 'PUB_CACHE': cache,
};

/// `dart pub get` then `dart analyze --fatal-infos` in [project], asserting both
/// succeed and quoting the analyzer's own diagnostic on failure.
void _expectAnalyzesClean(Directory project) {
  final environment = _pubEnvironment;
  final pubGet = Process.runSync(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    pubGet.exitCode,
    0,
    reason:
        'dart pub get failed in ${project.path}\n'
        '${pubGet.stdout}\n${pubGet.stderr}',
  );

  final analyze = Process.runSync(
    Platform.resolvedExecutable,
    <String>['analyze', '--fatal-infos'],
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    analyze.exitCode,
    0,
    reason:
        'the emitted store binding does not compile against the real '
        'facade:\n${analyze.stdout}\n${analyze.stderr}',
  );
}

/// Writes a PARTIAL composite key and proves the analyzer rejects it.
///
/// The point read takes the whole `ListingKey` record, so `(sellerId: …)`
/// without `sku` is a type error at the call site, not a request that compiles
/// and answers `NotFound` for every id (the defect zuraffa_codegen#400 closes).
/// The probe is written after the clean analyze and removed before the
/// behavior check runs, so it can never mask a real gate failure.
void _expectPartialKeyRejected(Directory project) {
  final probe = File('${project.path}/lib/partial_key_probe.dart');
  probe.writeAsStringSync('''
import 'package:zuraffa/zuraffa.dart';

import 'src/data/datasources/store_listing_data_source.dart';

void probePartialKey(StoreListingDataSource repository, ZfaContext ctx) {
  repository.getByKey((sellerId: 'acme'), ctx);
}
''');
  final analyze = Process.runSync(
    Platform.resolvedExecutable,
    <String>['analyze', 'lib/partial_key_probe.dart'],
    workingDirectory: project.path,
    environment: _pubEnvironment,
    runInShell: false,
  );
  probe.deleteSync();
  final output = '${analyze.stdout}\n${analyze.stderr}';
  expect(
    analyze.exitCode,
    isNot(0),
    reason: 'a partial composite key must not compile:\n$output',
  );
  expect(
    output,
    contains('argument_type_not_assignable'),
    reason:
        'the analyzer must reject the partial key by TYPE, not by a runtime '
        'path:\n$output',
  );
  expect(
    output,
    contains('Expected 2 named arguments'),
    reason: 'the error must name the missing key component count:\n$output',
  );
}

/// Runs the behavioral check in [project] (already resolved by
/// [_expectAnalyzesClean]) and asserts it exits 0, quoting its own output.
void _expectBehaviorPasses(Directory project) {
  final run = Process.runSync(
    Platform.resolvedExecutable,
    <String>['run', 'behavior_check.dart'],
    workingDirectory: project.path,
    environment: _pubEnvironment,
    runInShell: false,
  );
  expect(
    run.exitCode,
    0,
    reason:
        'the emitted store binding does not behave against the real kernel:'
        '\n${run.stdout}\n${run.stderr}',
  );
}
