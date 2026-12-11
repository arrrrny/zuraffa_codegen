import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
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
/// produced, checked in verbatim (AGENTS.md rule 12).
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
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n',
      );
      final lib = Directory('${app.path}/lib');
      for (final name in <String>['product.dart', 'product.zorphy.dart']) {
        _copyFixture(
          'entity/$name',
          '${lib.path}/src/domain/entities/product/$name',
        );
      }
      for (final MapEntry<String, String> emitted in _emittedFiles.entries) {
        _copyFixture(emitted.value, '${lib.path}/${emitted.key}');
      }
      File('${lib.path}/adapter_probe.dart').writeAsStringSync(_probe);

      _expectAnalyzesClean(app);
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

const String _fixtures = 'test/plugins/repository/fixtures/store_product';

/// The probe: the adapter surface, by name, with the emitter's argument shapes.
///
/// `package:zuraffa` is imported unprefixed (it is what a consumer app has) and
/// `package:zuraffa_core` is prefixed, because the facade's allowlist does not
/// re-export every kernel symbol — the prefix is what keeps the two unambiguous.
const String _probe = '''
import 'package:zorphy_annotation/zorphy_annotation.dart' show ZorphyLessThan;
import 'package:zuraffa/zuraffa.dart';
import 'package:zuraffa_core/zuraffa_core.dart' as core;

import 'src/data/datasources/store_product_data_source.dart';
import 'src/di/product_registration.dart';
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
  await adapter.delete(key);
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
  await StoreProductDataSource(adapter).dispose();
}

/// The registration unit itself, called with the shape the emitter emits: it
/// keeps the adapter (and outbox) on the container and folds a failed
/// hydration through [Result] (zuraffa_codegen#393, #375).
Future<Result<void, AppFailure>> probeRegistration(
  ZfaContainer container,
  PersistentStoreRows rows,
  ZfaSyncOutbox<Product, String>? outbox,
) => registerProduct(container, rows: rows, outbox: outbox);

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

/// Copies [relative] out of the fixture tree into [destination].
void _copyFixture(String relative, String destination) {
  final source = File('$_fixtures/$relative');
  expect(source.existsSync(), isTrue, reason: 'missing fixture ${source.path}');
  final target = File(destination)..parent.createSync(recursive: true);
  target.writeAsStringSync(source.readAsStringSync());
}

/// `dart pub get` then `dart analyze --fatal-infos` in [project], asserting both
/// succeed and quoting the analyzer's own diagnostic on failure.
void _expectAnalyzesClean(Directory project) {
  final environment = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };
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
