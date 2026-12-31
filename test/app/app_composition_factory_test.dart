// zci-manifest-check: ignore-file — app test fixture — names banned symbols / old proof.v2 headers as data
import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/ci/ci_scaffold.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/version.dart';

AppManifest _manifest() => AppManifest(
  name: 'demo_app',
  persistence: StorePersistence.sqlite,
  capabilities: const ['session'],
  syncTransport: 'http',
  cachePolicy: 'lru',
  tasks: const [
    AppTaskSpec(
      name: 'RefreshListings',
      useCase: 'RefreshListingsUseCase',
      importUri: 'package:demo_app/src/domain/usecases/refresh.dart',
    ),
  ],
  routes: const [AppRouteSpec(name: 'Home', path: '/')],
  plugins: const ['sync'],
);

AppManifest _reactionManifest({
  int? maxDepth = 3,
  List<String> retryKey = const ['outcome.attempt'],
}) => AppManifest(
  name: 'demo_app',
  persistence: StorePersistence.inMemory,
  capabilities: const [],
  syncTransport: 'none',
  cachePolicy: 'none',
  tasks: const [],
  routes: const [],
  plugins: const [],
  reactions: [
    AppReactionSpec(
      on: 'ScrapeRunCompleted',
      output: 'ScrapeRunOutcome',
      reactionId: 'ScheduleNextRefresh',
      intent: 'RefreshListingsIntent',
      importUri: 'package:demo_app/src/reactions.dart',
      arguments: const {
        'sellerId': 'event.sellerId',
        'attempt': 'outcome.attempt',
      },
      maxDepth: maxDepth,
      retryKey: retryKey,
    ),
  ],
);

Map<String, String> _files(AppManifest manifest) => {
  for (final operation
      in const AppCompositionFactory().emit(manifest).operations)
    operation.path: operation.content!,
};

void main() {
  group('AppCompositionFactory', () {
    test('plans the bootstrap, barrel, pubspec and smoke test', () {
      final files = _files(_manifest());

      expect(
        files.keys,
        containsAll(<String>[
          'lib/src/app/demo_app_bootstrap.dart',
          'lib/src/app/demo_app.dart',
          'lib/src/app/jsonl_durable_storage.dart',
          'lib/src/app/sqlite_durable_storage.dart',
          'pubspec.yaml',
          'test/app_smoke_test.dart',
        ]),
      );
    });

    test(
      'the worker entrypoint boots the app headlessly and imports no UI',
      () {
        final worker = _files(_manifest())['lib/src/app/demo_app_worker.dart']!;

        expect(worker, startsWith(AppCompositionFactory.generatedHeader));
        expect(worker, contains('Future<void> main('));
        expect(worker, contains('final booted = await boot();'));
        expect(worker, contains('await app.dispose();'));
        // Pure Dart only: the worker is the background/isolate entrypoint, so
        // no Flutter or widget library may enter its import graph.
        expect(worker, contains("import 'dart:async';"));
        expect(worker, contains("import 'dart:io';"));
        expect(worker, contains("import 'demo_app.dart';"));
        expect(worker, isNot(contains('package:flutter/')));
      },
    );

    test('the bootstrap composes ZuraffaBootstrap and registers the task', () {
      final files = _files(_manifest());
      final root = files['lib/src/app/demo_app_bootstrap.dart']!;
      final facade = files['lib/src/app/demo_app_bootstrap/facade.dart']!;
      final lifecycle = files['lib/src/app/demo_app_bootstrap/lifecycle.dart']!;
      // #2020 facade split: the ZuraffaBootstrap class lives in the facade
      // part; the root carries the header/imports/parts and ZfaStartupReport.
      expect(root, startsWith(AppCompositionFactory.generatedHeader));
      expect(facade, contains('class ZuraffaBootstrap'));
      expect(root, isNot(contains('class ZuraffaBootstrap')));
      // The composition content (use cases, storage wiring) spans the parts.
      final combined = '$root\n$facade\n$lifecycle';
      expect(combined, contains('RefreshListingsUseCase'));
      expect(
        combined,
        contains('package:demo_app/src/domain/usecases/refresh.dart'),
      );
      // The exhaustive persistence switch names both durable backends, so
      // both storage libraries are emitted beside it (the root carries the
      // shared imports).
      expect(root, contains('jsonl_durable_storage.dart'));
      expect(root, contains('sqlite_durable_storage.dart'));
    });

    test('the bootstrap consumes the kernel ZfaContainer instead of declaring '
        'a duplicate (arrrrny/zuraffa#2437)', () {
      final bootstrap = _files(
        _manifest(),
      )['lib/src/app/demo_app_bootstrap.dart']!;

      // One type, one declaration: generated DI registrations take the
      // kernel ZfaContainer, so the bootstrap must hand them the same type
      // `bootstrap.container` is.
      expect(
        bootstrap,
        contains(
          "import 'package:zuraffa/zuraffa.dart'\n"
          '    show ProcessIdempotencyOwnerProvider, ZfaContainer;',
        ),
      );
      expect(bootstrap, isNot(contains('final class ZfaContainer')));
    });

    test(
      'the DI composition names the bootstrap this emitter declares',
      () async {
        final files = _files(_manifest());
        final appRoot = files['lib/src/app/demo_app_bootstrap.dart']!;
        final appFacade = files['lib/src/app/demo_app_bootstrap/facade.dart']!;
        final fs = InMemoryFileSystem();
        for (final entry in files.entries) {
          fs.seed(entry.key, entry.value);
        }

        final plan = await DiPlugin(entities: const [])
            .plan(GenerationContext.create(fileSystem: fs));
        final composition = plan.operations
            .singleWhere((o) => o.path.endsWith('app_composition.dart'))
            .content!;

        // `zfa app` declares the application's own `ZuraffaBootstrap` (#2020
        // facade part); the DI composition must name that declaration, never
        // the kernel's unrelated same-named class (zuraffa_codegen#1314).
        expect(appFacade, contains('final class ZuraffaBootstrap {'));
        expect(appRoot, contains("part 'demo_app_bootstrap/facade.dart';"));
        expect(
          composition,
          contains("import '../app/demo_app_bootstrap.dart';"),
        );
        // No module hook references the kernel, so the kernel import is gone
        // entirely instead of left unused under `--fatal-infos`.
        expect(composition, isNot(contains('package:zuraffa/zuraffa.dart')));
        expect(composition, contains('final ZuraffaBootstrap bootstrap;'));
      },
    );

    test('the barrel carries every manifest fact as a const', () {
      final barrel = _files(_manifest())['lib/src/app/demo_app.dart']!;

      expect(barrel, startsWith(AppCompositionFactory.generatedHeader));
      expect(barrel, contains("export 'demo_app_bootstrap.dart';"));
      expect(barrel, contains("import 'demo_app_bootstrap.dart';"));
      expect(
        barrel,
        contains(
          "import 'package:zuraffa/zuraffa.dart' hide ZuraffaBootstrap;",
        ),
      );
      expect(barrel, contains("const String appName = 'demo_app';"));
      expect(
        barrel,
        contains("const List<String> appCapabilities = ['session'];"),
      );
      expect(
        barrel,
        contains(
          'const List<ZfaRoute> appRoutes = '
          "<ZfaRoute>[ZfaRoute(path: '/', name: 'Home')];",
        ),
      );
      expect(barrel, contains("const List<String> appPlugins = ['sync'];"));
      expect(barrel, contains("const String appSyncTransport = 'http';"));
      expect(
        barrel,
        contains('final ZfaPersistenceDescriptor appPersistence ='),
      );
      expect(barrel, contains('ZfaPersistenceDescriptor.sqlite();'));
      expect(
        barrel,
        contains(
          'const CachePolicy appCachePolicy = CachePolicy.cacheFirst();',
        ),
      );
      expect(
        barrel,
        contains(
          'Future<Result<ZuraffaBootstrap, AppFailure>> '
          'boot(',
        ),
      );
      expect(barrel, contains('persistence: persistence ?? appPersistence,'));
      expect(
        barrel,
        contains("sync: appSyncTransport == 'none' ? null : sync,"),
      );
      expect(barrel, contains('cache: cache ?? appCachePolicy,'));
      expect(barrel, contains('ZfaRoute? routeAt(String path)'));
      expect(barrel, contains('bool pluginEnabled(String plugin)'));
    });

    test('the barrel records the persistence and cache kinds it maps', () {
      final files = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.fileWal,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'ttl',
          tasks: const [],
          routes: const [],
          plugins: const [],
        ),
      );

      expect(
        files['lib/src/app/demo_app.dart'],
        contains(
          'ZfaPersistenceDescriptor.fileWal('
          "directoryPath: 'zuraffa_durable_wal')",
        ),
      );
      expect(
        files['lib/src/app/demo_app.dart'],
        contains('CachePolicy.cacheFirst('),
      );
      expect(
        files['lib/src/app/demo_app.dart'],
        contains('ttl: Duration(minutes: 5),'),
      );
    });

    test('an in-memory app records the in-memory descriptor and no cache', () {
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;

      expect(
        barrel,
        contains('const ZfaPersistenceDescriptor appPersistence ='),
      );
      expect(barrel, contains('ZfaPersistenceDescriptor.inMemory();'));
      expect(
        barrel,
        contains('const CachePolicy appCachePolicy = CachePolicy.noCache();'),
      );
    });

    test('the pubspec keeps zorphy out of the runtime dependencies', () {
      final doc = loadYaml(_files(_manifest())['pubspec.yaml']!) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;
      final devDependencies = doc['dev_dependencies'] as YamlMap;

      expect(
        dependencies.containsKey('zorphy'),
        isFalse,
        reason:
            'zorphy is the dev-time builder; an app that ships it pulls the '
            'compiler graph into its runtime dependencies (issue #733)',
      );
      expect(dependencies['zorphy_annotation'], isNotNull);
      expect(
        dependencies.containsKey('vm_service'),
        isFalse,
        reason:
            'the emitted X-Ray test client is test-only; the transport package '
            'is a dev dependency, not a runtime dependency of the app '
            '(issue #2221)',
      );
      expect(
        devDependencies['vm_service'],
        isNotNull,
        reason:
            'the emitted X-Ray test client speaks the VM service '
            'protocol, so the transport package is a dev dependency of the '
            'app',
      );
      expect(devDependencies['zorphy'], isNotNull);
    });

    test('the pubspec is the hosted v8 set, never 7.x', () {
      final pubspec = _files(_manifest())['pubspec.yaml']!;

      expect(pubspec, contains('name: demo_app'));
      expect(pubspec, contains('zuraffa: ^8.'));
      expect(pubspec, contains('zuraffa_core: ^8.'));
      expect(pubspec, contains('zorphy_annotation:'));
      expect(pubspec, isNot(contains('^7.')));
      expect(pubspec, isNot(contains('zuraffa: ^7')));
    });

    test('the default emission pins zuraffa_core to the kernel floor, zuraffa to the facade line', () {
      final doc = loadYaml(_files(_manifest())['pubspec.yaml']!) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;

      expect(
        dependencies['zuraffa_core'],
        packageZuraffaCoreConstraint,
        reason:
            'the emitted zuraffa_core floor is the pubspec-mirrored '
            'kernel floor, never the facade line (issue #2216)',
      );
      expect(
        dependencies['zuraffa'],
        '^$layerLine',
        reason: 'the facade dependency is untouched by the core-floor pin',
      );
    });

    test('an explicit coreVersion still overrides the default floor', () {
      final files = <String, String>{
        for (final operation
            in const AppCompositionFactory()
                .emit(_manifest(), coreVersion: '8.0.0-dev.70')
                .operations)
          operation.path: operation.content!,
      };
      final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;

      expect(
        dependencies['zuraffa_core'],
        '^8.0.0-dev.70',
        reason:
            'an explicit kernel target still wins over the default floor '
            '(negative control)',
      );
    });

    test('the smoke test boots with a virtual clock and runs one task', () {
      final smoke = _files(_manifest())['test/app_smoke_test.dart']!;

      expect(smoke, startsWith(AppCompositionFactory.generatedHeader));
      expect(smoke, contains('ZfaVirtualClock(0)'));
      expect(smoke, contains('ZfaPersistenceDescriptor.inMemory()'));
      expect(smoke, contains('package:demo_app/src/app/demo_app.dart'));
      expect(smoke, contains('ZfaTask<int, int>'));
      expect(smoke, contains('runOrResume'));
      expect(smoke, contains('expect(outcome.valueOrNull, 42);'));
    });

    test('a route path with a dollar sign is escaped in the literal', () {
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [AppRouteSpec(name: 'Item', path: r'/items/$id')],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;

      expect(barrel, contains(r"ZfaRoute(path: '/items/\$id', name: 'Item')"));
    });

    test('a backslash, a quote and a newline are escaped in the literal', () {
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [
            AppRouteSpec(name: "it's", path: r'/a\b'),
            AppRouteSpec(name: 'Multi', path: '/a\nb'),
          ],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;

      expect(barrel, contains(r"ZfaRoute(path: '/a\\b', name: 'it\'s')"));
      expect(barrel, contains(r"path: '/a\nb'"));
    });

    test('two routes are emitted as separate ZfaRoute entries', () {
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [
            AppRouteSpec(name: 'Home', path: '/'),
            AppRouteSpec(name: 'Item', path: '/items'),
          ],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;

      expect(barrel, contains("ZfaRoute(path: '/', name: 'Home'),"));
      expect(barrel, contains("ZfaRoute(path: '/items', name: 'Item'),"));
    });

    test(
      'every generated Dart file separates the header with a blank line',
      () {
        final files = _files(_manifest());

        for (final path in [
          'lib/src/app/demo_app_bootstrap.dart',
          'lib/src/app/demo_app.dart',
          'test/app_smoke_test.dart',
        ]) {
          expect(
            files[path],
            startsWith('${AppCompositionFactory.generatedHeader}\n\n'),
            reason: path,
          );
        }
      },
    );

    test('a declared reaction emits its registration into the bootstrap', () {
      final files = _files(_reactionManifest());
      // The #1866 root+part split puts the bootstrap run body (and the
      // reaction registration) in the part; the root holds the class + imports.
      final bootstrap = files['lib/src/app/demo_app_bootstrap/lifecycle.dart']!;
      final root = files['lib/src/app/demo_app_bootstrap.dart']!;

      // The golden pins the emitted registration byte for byte: the typed bus
      // call, the generated intent, the declared depth and the retry key. The
      // #1866 part nests the run body one level deeper than the pre-split root,
      // so the block sits at 4/6/8/6/6/6/4 here (the old root pinned 2/8/10/8/8/8/6).
      expect(
        bootstrap,
        contains(
          '    reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(\n'
          '      (event, outcome) => RefreshListingsIntent(\n'
          '        sellerId: event.sellerId,\n'
          '        attempt: outcome.attempt,\n'
          '      ),\n'
          "      reactionId: 'ScheduleNextRefresh',\n"
          '      maxDepth: 3,\n'
          '      retryKey: (event, outcome) => outcome.attempt,\n'
          '    );',
        ),
      );
      expect(root, contains("import 'package:demo_app/src/reactions.dart';"));
    });

    test('a multi-field retry key becomes a value-equal record', () {
      final bootstrap = _files(
        _reactionManifest(
          retryKey: const ['outcome.attempt', 'outcome.version'],
        ),
      )['lib/src/app/demo_app_bootstrap/lifecycle.dart']!;

      expect(
        bootstrap,
        contains(
          'retryKey: (event, outcome) => '
          '(outcome.attempt, outcome.version),',
        ),
      );
    });

    test('a reaction without maxDepth or retryKey omits both arguments', () {
      final bootstrap = _files(
        _reactionManifest(maxDepth: null, retryKey: const []),
      )['lib/src/app/demo_app_bootstrap/lifecycle.dart']!;

      expect(bootstrap, contains('reactionBus.onSuccess<'));
      expect(bootstrap, isNot(contains('maxDepth:')));
      expect(bootstrap, isNot(contains('retryKey:')));
    });

    test('a second emission is byte-identical', () {
      final first = _files(_manifest());
      final second = _files(_manifest());

      expect(first, second);
    });

    test('every operation is a create with content', () {
      final operations = const AppCompositionFactory()
          .emit(_manifest())
          .operations;

      for (final FileOperation operation in operations) {
        expect(operation.type, FileOperationType.create);
        expect(operation.content, isNotNull);
        expect(operation.content, isNotEmpty);
      }
    });
  });

  group('Day-1 CI wiring (issue #760)', () {
    test('the composition writes the app-profile caller set', () {
      final files = _files(_manifest());

      for (final path in [
        '.github/workflows/ci.yml',
        '.github/workflows/mutation.yml',
        'scripts/local_ci.sh',
        'scripts/install_hooks.sh',
        'hooks/pre_commit.sh',
        'hooks/pre_push.sh',
      ]) {
        expect(files, contains(path), reason: path);
      }

      final ci = files['.github/workflows/ci.yml']!;
      expect(
        ci,
        contains(
          'arrrrny/zuraffa_ci/.github/workflows/reusable-zuraffa-app.yml@',
        ),
      );
      expect(ci, isNot(contains('manifest-profile')));
      expect(ci, contains('permissions:'));
      expect(ci, isNot(contains('@master')));

      final mutation = files['.github/workflows/mutation.yml']!;
      expect(
        mutation,
        contains(
          'arrrrny/zuraffa_mutation_gate/.github/workflows/'
          'reusable-mutation.yml@',
        ),
      );
      expect(mutation, contains('mode: diff'));
      expect(mutation, contains('auto-workspace: true'));

      final hook = files['hooks/pre_commit.sh']!;
      expect(hook, contains('manifest-check --profile app'));
    });

    test('the pubspec declares the CI and mutation packages', () {
      final doc = loadYaml(_files(_manifest())['pubspec.yaml']!) as YamlMap;
      final devDependencies = doc['dev_dependencies'] as YamlMap;

      expect(devDependencies['zuraffa_ci'], zuraffaCiConstraint);
      expect(
        devDependencies['zuraffa_mutation_gate'],
        zuraffaMutationGateConstraint,
      );
      expect(devDependencies['zuraffa_mutation_test'], mutationTestConstraint);
      expect(devDependencies, isNot(contains('mutation_test')));
    });
  });

  group('the emitted kernel surface (issue #1236)', () {
    Map<String, String> filesFor({
      String? coreVersion,
      Set<String> declaredDependencies = const <String>{},
    }) => {
      for (final operation
          in const AppCompositionFactory()
              .emit(
                _manifest(),
                coreVersion: coreVersion,
                declaredDependencies: declaredDependencies,
              )
              .operations)
        operation.path: operation.content!,
    };

    test('every proof.v2 header names the core version it targets', () {
      final files = filesFor(coreVersion: '8.0.0-dev.52');
      final headers = <String>[
        for (final entry in files.entries)
          for (final line in entry.value.split('\n'))
            if (line.startsWith('// proof.v2 |')) '${entry.key}: $line',
      ];

      expect(headers, isNotEmpty);
      for (final header in headers) {
        expect(header, contains('source:zuraffa_core@8.0.0-dev.52'));
      }
    });

    test('without a target the header keeps the kernel floor', () {
      final files = filesFor();
      final headers = <String>[
        for (final entry in files.entries)
          for (final line in entry.value.split('\n'))
            if (line.startsWith('// proof.v2 |')) line,
      ];

      expect(headers, isNotEmpty);
      for (final header in headers) {
        expect(header, contains('source:zuraffa_core@$emittedCoreVersion'));
      }
    });

    test(
      'kernel files import the pure aggregate, never the Flutter facade',
      () {
        final flutterImport = RegExp(
          r'''^\s*(?:import|export)\s+['"]package:zuraffa_flutter/''',
          multiLine: true,
        );
        for (final declared in const <Set<String>>[
          {'zuraffa_flutter'},
          {'zuraffa', 'zuraffa_flutter'},
        ]) {
          final files = filesFor(declaredDependencies: declared);
          for (final entry in files.entries) {
            // The emitted X-Ray E2E suite (`test/xray/`) imports the kernel
            // barrel too, so the regression scan covers it as well.
            if (!entry.key.startsWith('lib/src/app/') &&
                !entry.key.startsWith('lib/src/xray/') &&
                !entry.key.startsWith('test/xray/')) {
              continue;
            }
            expect(
              flutterImport.hasMatch(entry.value),
              isFalse,
              reason: '${entry.key} imports the Flutter facade with $declared',
            );
          }
          for (final path in const [
            'lib/src/app/demo_app_bootstrap.dart',
            'lib/src/app/demo_app.dart',
            'lib/src/xray/zfa_xray.dart',
            'test/xray/xray_test_client.dart',
            'test/xray/zfa_xray_test.dart',
          ]) {
            expect(
              files[path],
              contains("import 'package:zuraffa/zuraffa.dart'"),
              reason: '$path must import the pure aggregate with $declared',
            );
          }
          final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
          final dependencies = doc['dependencies'] as YamlMap;
          expect(dependencies.containsKey('zuraffa'), isFalse);
          expect(dependencies.containsKey('zuraffa_core'), isTrue);
        }
      },
    );
  });

  group('the composed app is audit-clean (issue #1177)', () {
    test('a minimal manifest composes to zero boundary findings', () {
      // The repro from the issue: the smallest app object, then the same
      // audit `zfa doctor` runs over lib/.
      const manifest = AppManifest(
        name: 'probe_app',
        persistence: StorePersistence.inMemory,
        capabilities: [],
        syncTransport: 'none',
        cachePolicy: 'none',
        tasks: [],
        routes: [],
        plugins: [],
      );
      final project = Directory.systemTemp.createTempSync('zcg_app_audit_');
      addTearDown(() {
        if (project.existsSync()) project.deleteSync(recursive: true);
      });
      for (final operation
          in const AppCompositionFactory().emit(manifest).operations) {
        File('${project.path}/${operation.path}')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(operation.content!);
      }

      final violations = BoundaryHygieneAuditor(root: project.path).audit();

      expect(
        violations.map((v) => '${v.code} ${v.path}: ${v.message}'),
        isEmpty,
      );
    });

    test('escapes a carriage return in a route (issue #2149)', () {
      // The private _dartString (ground truth 414-421) was missing `\r`, so a
      // route path carrying CR emitted a bare CR. The shared helper must
      // escape it; the existing `$`/`\`/`\n` route tests stay as negative
      // controls for the safe subset.
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [AppRouteSpec(name: 'Cr', path: '/a\rb')],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;
      expect(barrel, contains(r"ZfaRoute(path: '/a\rb', name: 'Cr')"));
    });

    test('escapes a dollar sign in the sync transport (issue #2149)', () {
      // literalString(raw: false) on the transport (line 225) left `$`
      // unescaped in the emitted `const String appSyncTransport`.
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport:
              'http'
              r'$x', // http$x
          cachePolicy: 'none',
          tasks: const [],
          routes: const [],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;
      expect(barrel, contains(r"const String appSyncTransport = 'http\$x';"));
    });
  });
}
