import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';

import '../core/builder/factories/locked_zorphy_annotation.dart';

/// Compiles-clean gate for the four decorator DDA emitters (AGENTS.md rule 4 /
/// rule 15, zuraffa_codegen#738).
///
/// The unit suites assert what each emitter *says*; this gate writes the
/// pipeline's REAL output beside an annotated fixture into a temp package that
/// depends on the resolved `zuraffa` / `zuraffa_core`, resolves it, and runs the
/// real analyzer with `--fatal-infos`. It also probes every emitted binding by
/// its name and argument shape, so a re-export cannot hide a signature change:
/// the DI binding takes `ZfaContainer`, the middleware classes take their
/// kernel layer's arguments, and the route/cache descriptors read as their
/// kernel types.
void main() {
  /// The annotated source the DDA pipeline scans.
  ///
  /// The decorators are declared here because they are the consumer's
  /// vocabulary, not a package type. `ZfaRoute` is declared as a local
  /// annotation on purpose: the generated route library imports the kernel's
  /// `ZfaRoute`, and the two must not collide in one library.
  const fixture = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';

class Repository {
  const Repository();
}

class Datasource {
  const Datasource();
}

class Service {
  const Service();
}

class Provider {
  const Provider();
}

class ZfaRoute {
  const ZfaRoute({this.path = '/'});

  final String path;
}

class Cacheable {
  const Cacheable({this.ttl = 0});

  final int ttl;
}

class CacheInvalidate {
  const CacheInvalidate();
}

class Auth {
  const Auth();
}

class Retry {
  const Retry();
}

class TrackEvent {
  const TrackEvent();
}

@Repository()
class UserRepository {
  UserRepository(this.descriptor);

  final ZorphyEntityDescriptor descriptor;
}

@Datasource()
class ApiDatasource {
  ApiDatasource(this.descriptor);

  final ZorphyEntityDescriptor descriptor;
}

@ZfaRoute(path: '/orders')
class OrdersController {
  const OrdersController();
}

@Cacheable(ttl: 60)
class CachedUserService {
  const CachedUserService();
}

@CacheInvalidate()
class InvalidateUserService {
  const InvalidateUserService();
}

@Auth()
class SecuredHandler {
  const SecuredHandler();
}

@Retry()
class FlakyHandler {
  const FlakyHandler();
}

@TrackEvent()
class MeasuredHandler {
  const MeasuredHandler();
}
''';

  /// Probes every emitted binding by name and argument shape.
  const probe = r'''
import 'package:zuraffa/zuraffa.dart';

import 'app.dart' show UserRepository;
import 'zfa_cache.zfa.dart';
import 'zfa_di.zfa.dart';
import 'zfa_middleware.zfa.dart';
import 'zfa_routes.zfa.dart';

/// The DI binding takes the kernel container and returns the bound instance.
UserRepository? Function(ZfaContainer, UserRepository) probeDi() =>
    UserRepositoryDiBinding.register;

/// The route descriptor is a kernel `ZfaRoute`.
ZfaRoute probeRoute() => OrdersControllerRoute.route;

/// The cache descriptor exposes its ttl, its invalidation flag and a policy.
CachePolicy probeCache() => CachedUserServiceCache.policy;

int probeCacheTtl() => CachedUserServiceCache.ttl;

bool probeCacheInvalidates() => InvalidateUserServiceCache.invalidates;

/// Every middleware binding is constructible with its kernel layer's
/// arguments and yields the kernel's middleware list.
List<ZfaMiddleware<int, int>> probeMiddleware() => <ZfaMiddleware<int, int>>[
  ...SecuredHandlerAuthMiddleware<int, int>(
    decide: (intent, context) => null,
  ).stages(),
  ...FlakyHandlerRetryMiddleware<int, int>().stages(),
  ...MeasuredHandlerTrackEventMiddleware<int, int>().stages(),
];
''';

  Future<Directory> analyzeEmitted(File config) async {
    final zuraffaRoot = _packageRoot(config, 'zuraffa');
    final coreRoot = _packageRoot(config, 'zuraffa_core');
    if (zuraffaRoot == null || coreRoot == null) {
      fail(
        'zuraffa / zuraffa_core is a direct dependency but its package root is '
        'not resolvable from package_config.json: the gate cannot run',
      );
    }
    final fs = InMemoryFileSystem()..seed('lib/src/app.dart', fixture);
    final plan = await BuildPipeline().plan(
      GenerationContext(
        fileSystem: fs,
        store: ContextStore(),
        options: const GenerationOptions(outputDir: 'lib/src'),
      ),
    );
    expect(
      plan.outputs.keys,
      containsAll(<String>[
        'zfa_di.zfa.dart',
        'zfa_routes.zfa.dart',
        'zfa_cache.zfa.dart',
        'zfa_middleware.zfa.dart',
      ]),
    );
    // The analyzer can only prove what the fixture actually emits.
    expect(plan.outputs['zfa_di.zfa.dart'], contains("import 'app.dart';"));
    expect(
      plan.outputs['zfa_middleware.zfa.dart'],
      contains('package:zuraffa/zuraffa.dart'),
    );

    final temp = await Directory.systemTemp.createTemp('zcg_dda_plugins_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_plugins_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa: any\n'
      '  zuraffa_core: any\n'
      // Overrides, not path dependencies: `zuraffa` itself depends on
      // `zuraffa_core` from hosted, and pub refuses two sources for one
      // package unless the override forces the source for every dependent.
      'dependency_overrides:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot.path}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      // The zorphy-5 migration shim (issue #2682): the path-overridden
      // zuraffa fixture (8.0.0-dev.72) still declares the zorphy-3 annotation
      // line while the scratch pins the locked 5.0.0 — force the annotation
      // package graph-wide, matching the root pubspec shim.
      '  zorphy_annotation: ^5.0.0\n',
    );
    for (final entry in <String, String>{
      'lib/src/app.dart': fixture,
      ...{
        for (final output in plan.outputs.entries)
          'lib/src/${output.key}': output.value,
      },
      'lib/src/probe.dart': probe,
    }.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted DDA output does not analyze clean:\n'
          '${analyze.stdout}\n'
          '${analyze.stderr}\n'
          '--- emitted ---\n${plan.outputs.entries.map((e) => '${e.key}:\n${e.value}').join('\n')}',
    );
    return temp;
  }

  test('the four DDA emitters analyze clean against the kernel', () async {
    final config = File('.dart_tool/package_config.json');
    if (!config.existsSync()) {
      markTestSkipped(
        'package_config.json not found (run `dart pub get`): the '
        'compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }
    await analyzeEmitted(config);
  });
}

/// Resolves [name]'s package root from [config], or `null` when absent.
///
/// `rootUri` is commonly relative, resolved against the config file's
/// directory, so it is joined to [config]'s parent before probing.
Directory? _packageRoot(File config, String name) {
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == name) {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      final resolved = uri.startsWith('file://')
          ? uri.substring('file://'.length)
          : p.normalize(p.join(config.parent.path, uri));
      final dir = Directory(resolved);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}
