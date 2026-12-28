// zci-manifest-check: ignore-file — app test fixture — names banned symbols / old proof.v2 headers as data
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

import '../support/emitted_facade_gate.dart';
import '../support/zuraffa_core_gate.dart';

/// Consumer acceptance for epic #234 (zuraffa_codegen#376): the v8 spike
/// passes `zfa proof check --app`, and the v7 zik_zak tree fails it.
///
/// * The v8 spike is built through the real make plugins and the real app
///   composition: six entities, the store-bound synced repositories and the
///   composed application. A hand-written class in that tree is what `ZFA015`
///   exists to catch, so a generated-only spike must report nothing.
/// * The v7 positive control is the zik_zak shape census from #230: 380 files
///   touching the GetIt locator, 170 v7 `UseCase`/`StateController`/`Presenter`
///   subclasses, 215 hand-written datasources, 171 hand-written DI usecase
///   files. The real tree is not checked in (it is a private app), so the
///   fixture is derived from those shapes deterministically; the real tree was
///   run out of band and is quoted in the PR evidence.
///
/// The proof is driven through the real `zfa proof check --app --json` CLI, so
/// the test asserts the gate's wire verdict, not a private helper's opinion.
const List<String> spikeEntities = <String>[
  'Seller',
  'Channel',
  'Listing',
  'Offer',
  'PriceObservation',
  'ScrapeRun',
];

/// The zik_zak v7 census from #230.
const int v7GetItFiles = 380;
const int v7Subclasses = 170;
const int v7HandWrittenDataSources = 215;
const int v7HandWrittenDiUsecases = 171;

/// v7 cancellation files, a shape the current tree still carries (258 files
/// reference `CancelToken`); a small representative slice keeps the fixture
/// fast while proving `ZFA017` fires.
const int v7CancelTokenFiles = 20;

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_zik_zak_spike_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group('the v8 spike', () {
    test('zfa proof check --app passes on a generated-only app', () async {
      await buildSpike(root.path);

      final report = await runProof(root.path);

      expect(
        report['status'],
        'PASS',
        reason:
            'the generated spike must carry no hand-written glue:\n'
            '${const JsonEncoder.withIndent('  ').convert(report)}',
      );
      expect(report['byCode'], isEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('the durable spike analyzes clean and its tests pass', () async {
      await buildSpike(root.path);
      writeFile(root.path, 'build.yaml', _zorphyBuildYaml);

      // Both zorphy constraints are carets, so a fresh resolve may pair the
      // newer annotation (the types the generated parts implement) with the
      // older generator (the parts' emitter). Pin the pair this checkout
      // resolved, as the compiles-clean gates pin the layer line.
      final zorphy = resolvedZorphyRoots();
      if (zorphy == null) {
        fail(
          'zorphy / zorphy_annotation not resolvable from '
          'package_config.json — the spike must build against the pair this '
          'generator resolved, not skip',
        );
      }
      overrideZorphyPair(
        root,
        zorphyRoot: zorphy.zorphy,
        zorphyAnnotationRoot: zorphy.zorphyAnnotation,
      );
      // Measure against the layer line this checkout resolved, never the
      // registry (issue #405): a release commit bumps the package version
      // before that line is hosted. The facade is emitted from THIS checkout:
      // the hosted facade may trail the kernel it is resolved beside (a held
      // facade, zuraffa#2468), and the spike is generator output measured
      // against the generator's own facade (AGENTS.md rule 15).
      final layer = resolvedLayerLineRoots();
      if (layer == null) {
        fail(
          'zuraffa / zuraffa_core not resolvable from package_config.json — '
          'the spike must build against the line this generator resolved',
        );
      }
      final facadeWorkspace = Directory.systemTemp.createTempSync(
        'zfa_zik_zak_facade_',
      );
      addTearDown(() {
        if (facadeWorkspace.existsSync()) {
          facadeWorkspace.deleteSync(recursive: true);
        }
      });
      final emitted = emitFacade(
        workspace: facadeWorkspace,
        coreRoot: layer.zuraffaCore,
      );
      overrideLayerLine(
        root,
        zuraffaRoot: emitted.facade,
        zuraffaCoreRoot: layer.zuraffaCore,
      );

      _runInApp(root, [
        'pub',
        'get',
      ], why: 'the spike pubspec does not resolve');
      // The intent archetype is zorphy output, never a hand-typed class: the
      // kernel's ZfaDurableUseCase bounds its input to ZorphyIntentBase.
      _runInApp(root, [
        'run',
        'zorphy:zorphy_cli',
        'create',
        '--archetype',
        'intent',
        '--name',
        'RefreshListingsIntent',
        '--replay-safe',
        '--field',
        'id:String',
      ], why: 'the zorphy CLI did not scaffold the durable intent');
      _runInApp(root, [
        'run',
        'build_runner',
        'build',
      ], why: 'the zorphy parts the spike imports were not generated');
      writeFile(
        root.path,
        'lib/src/domain/services/listing_phase_service.dart',
        _phaseService,
      );
      await runStep(
        root.path,
        const MakeStep(
          plugin: 'usecase',
          target: 'RefreshListings',
          spec: _refreshListingsSpec,
        ),
      );
      _runInApp(root, [
        'analyze',
        '--fatal-infos',
      ], why: 'the spike does not compile against the real v8 packages');
      _runInApp(root, [
        'test',
        '-j',
        '2',
      ], why: 'the spike compiles but its generated tests do not pass');
    }, timeout: const Timeout(Duration(minutes: 10)));
  });

  group('positive control -- the zik_zak v7 shapes', () {
    test('zfa proof check --app fails on the v7 tree', () async {
      buildV7Tree(root.path);

      final report = await runProof(root.path);

      expect(report['status'], 'FAIL');
      expect(report['byCode'], <String, Object?>{
        'ZFA015': v7HandWrittenDataSources + v7HandWrittenDiUsecases,
        'ZFA016': v7GetItFiles + v7Subclasses,
        'ZFA017': v7CancelTokenFiles,
      });
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}

/// Runs the real `zfa proof check --app <root> --json` and returns the report.
Future<Map<String, Object?>> runProof(String app) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = await proofCommand().run([
    'check',
    '--app',
    app,
    '--json',
  ], CliRunContext(stdout: out, stderr: err, cwd: app));
  expect(err.toString(), isEmpty);
  final report = jsonDecode(out.toString()) as Map<String, Object?>;
  expect(report['status'], code == 0 ? 'PASS' : 'FAIL');
  return report;
}

/// Builds the v8 spike the epic's acceptance names: the six entities, their
/// store-bound synced repositories, and the composed application.
Future<void> buildSpike(String root) async {
  for (final entity in spikeEntities) {
    await runStep(root, MakeStep(plugin: 'entity', target: entity));
  }
  for (final entity in spikeEntities) {
    await runStep(
      root,
      MakeStep(
        plugin: 'repository',
        target: entity,
        // The sync outbox is generic over the entity's principal key, and a
        // repository step carries no entity source, so the key type is part of
        // the step's spec. These entities are generated from the `entity`
        // defaults above (`principalKey: id`, one `id: String` field), so the
        // key the repository step names is the key the entity has.
        spec: const <String, Object?>{
          'principalKey': 'id',
          'fields': <String, Object?>{'id': 'String'},
          'store': true,
          'sync': true,
          'persistence': 'sqlite',
        },
      ),
    );
  }
  // The X-Ray seam `zfa app` emits is installed over `AppComposition`, the
  // composition root the DI plugin owns: a spike without it is an app whose
  // seam cannot resolve its own install-site type.
  await runDiStep(root);
  const manifest = AppManifest(
    name: 'zik_zak_spike',
    persistence: StorePersistence.sqlite,
    capabilities: <String>['session'],
    syncTransport: 'http',
    cachePolicy: 'lru',
    tasks: <AppTaskSpec>[],
    routes: <AppRouteSpec>[AppRouteSpec(name: 'Home', path: '/')],
    plugins: <String>['sync'],
  );
  final composition = const AppCompositionFactory().emit(
    manifest,
    coreVersion: resolvedCoreVersion(),
  );
  for (final operation in composition.operations) {
    writeFile(root, operation.path, operation.content!);
  }
}

/// Writes the DI composition root over every spike entity.
///
/// A one-shot `di` step binds one entity per invocation, while a real
/// `zfa make` run hands the plugin every entity it generated: the composition
/// the X-Ray seam installs over must be the whole one.
Future<void> runDiStep(String root) async {
  final plan = await DiPlugin(
    entities: [
      for (final entity in spikeEntities)
        EntityDescriptor(
          name: entity,
          principalKey: 'id',
          fields: const [
            ResolvedField(name: 'id', valueType: 'String', pointer: '/id'),
          ],
        ),
    ],
  ).plan(GenerationContext.create(fileSystem: FileSystem.create(root: root)));
  for (final FileOperation operation in plan.operations) {
    writeFile(root, operation.path, operation.content!);
  }
}

/// Plans one make step through the real plugin and writes its operations.
Future<void> runStep(String root, MakeStep step) async {
  final plugin = pluginFromStep(step, root: root);
  final plan = await plugin.plan(
    GenerationContext.create(
      fileSystem: InMemoryFileSystem()
        ..seed(
          'pubspec.lock',
          'packages:\n'
              '  zuraffa_core:\n'
              '    dependency: "direct main"\n'
              '    version: "${resolvedCoreVersion()}"\n'
              'version: 1\n',
        ),
    ),
  );
  for (final FileOperation operation in plan.operations) {
    writeFile(root, operation.path, operation.content!);
  }
}

/// The v7 zik_zak tree, derived from the #230 census.
void buildV7Tree(String root) {
  for (var i = 0; i < v7GetItFiles; i++) {
    writeFile(root, 'lib/src/di/locator_$i.dart', '''
import 'package:get_it/get_it.dart';

final Object locator$i = GetIt.instance;
''');
  }
  for (var i = 0; i < v7Subclasses; i++) {
    writeFile(root, 'lib/src/domain/usecases/order_$i.dart', '''
class Order${i}State extends ChangeNotifier {
  int get count => 0;
}
''');
  }
  for (var i = 0; i < v7HandWrittenDataSources; i++) {
    writeFile(root, 'lib/src/data/datasources/order_${i}_data_source.dart', '''
class Order${i}DataSource implements Order${i}Repository {
  const Order${i}DataSource();
}
''');
  }
  for (var i = 0; i < v7HandWrittenDiUsecases; i++) {
    writeFile(root, 'lib/src/di/usecase_$i.dart', '''
void registerOrder${i}Dependencies(Object container) {}
''');
  }
  for (var i = 0; i < v7CancelTokenFiles; i++) {
    writeFile(root, 'lib/src/data/order_${i}_client.dart', '''
class Order${i}Client {
  Future<void> fetch(CancelToken cancelToken) async {}
}
''');
  }
}

/// Writes [content] to [path] under [root], creating parents.
void writeFile(String root, String path, String content) {
  final file = File(p.join(root, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

/// The zorphy build seam `zfa init` scaffolds: the colocated `.zorphy.dart`
/// part builder, with `source_gen|combining_builder` disabled so it cannot
/// claim the same outputs.
const String _zorphyBuildYaml = r'''
targets:
  $default:
    builders:
      zorphy:zorphy:
        enabled: true
      source_gen|combining_builder:
        enabled: false
''';

/// The durable usecase spec: a generated phase delegates to the injected
/// engine capability, with the intent and output wire types zorphy owns.
const Map<String, Object?> _refreshListingsSpec = <String, Object?>{
  'intentType': 'RefreshListingsIntent',
  'outputType': 'Listing',
  'identityFields': <String>['id'],
  'dependencies': <String>['ListingPhaseService'],
  'phases': <Object?>[
    <String, Object?>{
      'name': 'fetch',
      'inputType': 'RefreshListingsIntent',
      'outputType': 'Listing',
      'serviceField': '_listingPhaseService',
      'executeMethod': 'fetch',
    },
  ],
};

/// The engine capability the generated durable phases delegate to. A plugin
/// adapter seam (the implementation is the app's engine), not architecture
/// glue: the generated usecase owns the phase graph, identity and checkpointing.
const String _phaseService = '''
import 'package:zuraffa_core/zuraffa_core.dart';

import '../entities/listing/listing.dart';
import '../entities/refresh_listings_intent/refresh_listings_intent.dart';

abstract interface class ListingPhaseService {
  Future<Result<Listing, AppFailure>> fetch(
    RefreshListingsIntent input, {
    required String requestId,
    required ZfaContext context,
  });
}
''';

/// Runs [step] inside the spike package and expects exit 0, reporting the
/// command's own output on failure.
void _runInApp(Directory project, List<String> step, {required String why}) {
  final environment = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };
  final result = Process.runSync(
    Platform.resolvedExecutable,
    step,
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    result.exitCode,
    0,
    reason:
        '$why (`dart ${step.join(' ')}` in ${project.path})\n'
        '${result.stdout}\n${result.stderr}',
  );
}
