import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../support/zuraffa_core_gate.dart';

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
/// The same consumer also names the whole kernel route surface an application
/// implements against: the `ZfaRoute` decorator it writes on its own views,
/// and the `ZfaRouteParams` / `ZfaRouteGuard` / `ZfaRouteState` base types the
/// emitted `<View>RouteParams` and `<View>Guard` extend (issues #551, #598).
/// The facade barrel re-exports `package:zuraffa_core/runtime.dart`, so all
/// four must resolve from `package:zuraffa/zuraffa.dart` alone.
void main() {
  test('an app importing only package:zuraffa can use the bootstrap', () async {
    final coreRoot = zuraffaCorePackageRoot();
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
    overrideCore(facade, coreRoot);

    final consumer = Directory('${temp.path}/app')..createSync();
    File('${consumer.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_facade_consumer_fixture\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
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
  String? ownerId,
}) async {
  final boot = await ZuraffaBootstrap.run(
    descriptors: descriptors ?? const <ZorphyEntityDescriptor>[],
    persistence: persistence ?? ZfaPersistenceDescriptor.inMemory(),
    ownerId: ownerId,
    registerUseCases: registerUseCases,
  );
  final bootstrap = boot.valueOrNull;
  if (bootstrap == null) {
    throw boot.errorOrNull!;
  }

  final ZfaTaskRegistry registry = bootstrap.taskRegistry;
  final ZfaTaskRunner runner = bootstrap.taskRunner;
  final ZfaIdempotencyStore idempotency = bootstrap.idempotencyStore;
  final ZfaSupervisor supervisor = bootstrap.supervisor;
  final ZfaWalJournal journal = bootstrap.walJournal;
  final ZfaOutboxStorage outbox = bootstrap.outboxStorage;
  final List<ZfaTaskResumeOutcome> recovered =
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
          productRoute.path.length <
      0) {
    throw StateError('unreachable');
  }
  return runner;
}

/// The container registration surface (zuraffa_codegen#393): an adapter is
/// registered once and resolvable for its entity afterwards, so a later
/// `register<Entity>` unit reuses it instead of opening a second handle.
void wireStore<T extends ZorphyEntityBase>(
  ZfaContainer container,
  ZfaStoreAdapter<T> adapter,
) {
  container.registerStoreAdapter<T>(adapter);
  final ZfaStoreAdapter<T>? resolved = container.storeAdapter<T>(
    adapter.descriptor,
  );
  if (resolved == null) {
    throw StateError('the container dropped the adapter it registered');
  }
}

/// The kernel decorator the emitted `<View>Route.route` carries.
const ZfaRoute productRoute = ZfaRoute(
  path: '/products/:id',
  name: 'productDetail',
  middleware: <Type>[],
);

/// The route contract the emitted `<View>RouteParams` extends: an application
/// names the base through the facade barrel alone.
class ProductRouteParams extends ZfaRouteParams {
  const ProductRouteParams({required this.id});

  final String id;
}

/// The route contract the emitted `<View>Guard` extends: both members receive
/// the caller's [ZfaContext] alongside the router [ZfaRouteState].
class SignedInGuard extends ZfaRouteGuard {
  const SignedInGuard();

  @override
  Future<bool> canActivate(ZfaRouteState state, ZfaContext context) async =>
      state.pathParameters.containsKey('id');

  @override
  Future<String?> onRejected(ZfaRouteState state, ZfaContext context) async =>
      '/sign-in';
}

''';
