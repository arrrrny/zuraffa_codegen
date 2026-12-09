import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Consumer-side compiles-clean gate for the `package:zuraffa` facade barrel.
///
/// `zuraffa_package_compiles_clean_test` proves the emitted package compiles
/// against the kernel it was read from. This gate proves the other half of the
/// contract: an APPLICATION that imports only `package:zuraffa/zuraffa.dart` —
/// never `zuraffa_core` directly — can name every type in the emitted
/// `ZuraffaBootstrap`'s public surface. The barrel is a curated `show`
/// allowlist, so a type the bootstrap exposes but the allowlist omits is
/// invisible to consumers: the package analyzes clean on its own while the app
/// handed the bootstrap cannot name `ZfaTaskRunner` to call `resumeAll`, or
/// `ZfaPersistenceDescriptor` to select a backend.
///
/// The gate emits the real facade, writes a consumer library against it, and
/// runs the real analyzer with `--fatal-infos`.
///
/// The same consumer also names the facade's **route contract** — `ZfaRoute`,
/// `ZuraffaRouteState`, `ZuraffaRouteGuard` and `RouteParams` (issue #239).
/// `RoutePlugin` emits code that references all four, so an app must be able to
/// name them through the barrel too, exactly as it names the bootstrap's
/// surface: `ZfaRoute` is the kernel decorator the allowlist re-exports, and
/// the other three are the facade's own `lib/src/route/route_runtime.dart`.
void main() {
  test('an app importing only package:zuraffa can use the bootstrap', () async {
    final coreRoot = _zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa_core dependency',
      );
      return;
    }

    final manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();

    final temp = await Directory.systemTemp.createTemp('zcg_facade_consumer_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final facade = Directory('${temp.path}/zuraffa')..createSync();
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${facade.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    _overrideCore(facade, coreRoot);

    final consumer = Directory('${temp.path}/app')..createSync();
    File('${consumer.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_facade_consumer_fixture\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${facade.path}\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );
    final lib = Directory('${consumer.path}/lib')..createSync();
    File('${lib.path}/app.dart').writeAsStringSync(_consumerLibrary);

    final get = await Process.run(Platform.resolvedExecutable, [
      'pub',
      'get',
    ], workingDirectory: consumer.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: consumer.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the facade barrel hides part of the bootstrap\'s public '
          'surface:\n${analyze.stdout}',
    );
  });
}

/// An application's composition root, naming every type through the curated
/// barrel alone: the `run` entrypoint's parameters, each public runtime field,
/// the crash-recovery result, and an exhaustive `switch` over the sealed
/// persistence family.
const String _consumerLibrary = '''
import 'package:zuraffa/zuraffa.dart';

Future<ZfaTaskRunner> start({
  ZfaPersistenceDescriptor? persistence,
  List<ZorphyEntityDescriptor>? descriptors,
  void Function(ZfaSupervisor supervisor)? registerUseCases,
}) async {
  final bootstrap = await ZuraffaBootstrap.run(
    descriptors ?? const <ZorphyEntityDescriptor>[],
    persistence: persistence ?? ZfaPersistenceDescriptor.inMemory(),
    registerUseCases: registerUseCases,
  );

  final ZfaTaskRegistry registry = bootstrap.taskRegistry;
  final ZfaTaskRunner runner = bootstrap.taskRunner;
  final ZfaIdempotencyStore idempotency = bootstrap.idempotencyStore;
  final ZfaSupervisor supervisor = bootstrap.supervisor;
  final ZfaWalJournal journal = bootstrap.walJournal;
  final ZfaOutboxStorage outbox = bootstrap.outboxStorage;
  final Map<String, Result<Object?, AppFailure>> recovered =
      bootstrap.startupTaskRecoveryResults;

  String describe(ZfaPersistenceDescriptor descriptor) => switch (descriptor) {
    FileWalPersistenceDescriptor(:final directoryPath) => 'file:\$directoryPath',
    SqlitePersistenceDescriptor() => 'sqlite',
    InMemoryPersistenceDescriptor() => 'memory',
    HiveCePersistenceDescriptor(:final boxName) => 'hive:\$boxName',
  };

  final again = await runner.resumeAll(ZfaContext.root());
  if (registry.hashCode ^
          journal.hashCode ^
          outbox.hashCode ^
          idempotency.hashCode ^
          supervisor.hashCode ^
          recovered.length ^
          again.length ^
          describe(persistence ?? ZfaPersistenceDescriptor.inMemory()).length ^
          routeState().matchedLocation.length ^
          productRoute.path.length ^
          const <Type>[ProductRouteParams, SignedInGuard].length <
      0) {
    throw StateError('unreachable');
  }
  return runner;
}

/// The guard an application writes: it extends the facade's base class and
/// receives the facade's state type.
class SignedInGuard extends ZuraffaRouteGuard {
  @override
  Future<bool> canActivate(ZuraffaRouteState state) async => true;

  @override
  String onRejected(ZuraffaRouteState state) => '/';
}

/// The typed params base a generated `<View>RouteParams` extends.
abstract class ProductRouteParams extends RouteParams {
  const ProductRouteParams();
}

/// The kernel decorator the emitted `<View>Route.route` carries.
const ZfaRoute productRoute = ZfaRoute(
  path: '/products/:id',
  name: 'productDetail',
  middleware: <Type>[SignedInGuard],
);

/// The state the emitted router adapter builds for a guard.
ZuraffaRouteState routeState() => const ZuraffaRouteState(
  location: '/products/42',
  path: '/products/:id',
  matchedLocation: '/products/42',
  queryParameters: <String, String>{},
  pathParameters: <String, String>{'id': '42'},
);
''';

/// Appends a `dependency_overrides` block resolving `zuraffa_core` to
/// [coreRoot] in the emitted facade's pubspec, so the consumer measures the
/// emitted code against the kernel it was read from.
void _overrideCore(Directory facade, Directory coreRoot) {
  final pubspec = File('${facade.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n',
  );
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _zuraffaCorePackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is Map && entry['name'] == 'zuraffa_core') {
        final uri = entry['rootUri'] as String?;
        if (uri == null) return null;
        var path = uri;
        if (path.startsWith('file://')) path = path.substring('file://'.length);
        final dir = Directory(path);
        return dir.existsSync() ? dir : null;
      }
    }
  } on FormatException {
    return null;
  }
  return null;
}
