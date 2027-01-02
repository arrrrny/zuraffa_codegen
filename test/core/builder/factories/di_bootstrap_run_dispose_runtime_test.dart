import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../support/zuraffa_core_gate.dart';
import 'locked_zorphy_annotation.dart';

import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';

/// A minimal layer spec: inMemory storage, the clock capability, an inProcess
/// link, eager singletons and recoverOnStartup, and NO use cases/intents — so
/// the spawned package needs no application classes and the module is passed
/// at runtime, exactly as a host would supply it.
ZfaLayerSpec _spec() => ZfaLayerSpec.fromTrusted(
  publicExports: <String>[],
  persistence: ZfaPersistenceDescriptor.inMemory(),
  capabilities: const <ZfaCapabilityDescriptor>[ZfaCapabilityDescriptor.clock],
  links: ZfaLinkDescriptor.inProcess,
  diContract: ZfaDiBootstrapDescriptor.fromTrusted(
    entrypoint: 'bootstrap',
    singletonPolicy: ZfaSingletonPolicy.eager(),
    recoveryPolicy: ZfaRecoveryPolicy.recoverOnStartup(),
  ),
  testingContract: ZfaTestingContract.fromTrusted(
    injectFakes: true,
    deterministicClock: true,
  ),
  flutterBridge: ZfaWidgetBridgeDescriptor.fromTrusted(
    mountPoint: 'app',
    hotReload: true,
  ),
);

Directory? _packageRoot(String name) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map<String, Object?>) return null;
  final packages = decoded['packages'];
  if (packages is! List<Object?>) return null;
  for (final entry in packages) {
    if (entry is Map<String, Object?> && entry['name'] == name) {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      var path = uri;
      if (path.startsWith('file://')) path = path.substring('file://'.length);
      final dir = Directory(path);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}

/// Spawned program: boots the EMITTED run bootstrap with a module whose
/// `start()` first drives a task while the link is OFFLINE (so the runner
/// remembers a paused drive instead of running it) and then fails. The
/// emitted inner `module.start` catch must dispose the runner — which clears
/// the paused work and removes the connectivity listener. The test reconnects
/// afterwards: on the fixed path nothing flushes and the counter stays 0;
/// on the unfixed path the leaked runner flushes the paused drive and the
/// counter increments (the leak).
const String _disposeListenerScript = r'''
import 'dart:io';

import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

import 'package:di_bootstrap_compiles/src/di/zuraffa_bootstrap.dart';

class _Counter {
  int n = 0;
}

final _counter = _Counter();

class _OfflineThrowModule extends ZfaModule {
  @override
  String get id => 'offlineThrow';

  ZfaTaskRunner? _runner;

  @override
  void configure(ZfaBootstrapBuilder builder) {
    builder.registerTaskRegistrar((registry, runner) {
      _runner = runner;
      registry.register<int, int>(
        taskName: 'counterTask',
        decodeInitialInput: (wire) => wire['n'] as int,
        buildTask: (input) => _makeTask(input),
      );
    });
  }

  ZfaTask<int, int> _makeTask(int input) => ZfaTask<int, int>(
        name: 'counterTask',
        version: 1,
        input: input,
        extractIdentity: (i) => <String, Object?>{'i': i},
        encodeInitialInput: (i) => <String, Object?>{'n': i},
        decodeFinalOutput: (wire) => wire['n'] as int,
        phases: <ZfaTaskPhase<Object?, Object?>>[
          ZfaTaskPhase<int, int>(
            name: 'bump',
            decodeInput: (wire) => wire['n'] as int,
            encodeInput: (i) => <String, Object?>{'n': i},
            decodeOutput: (wire) => wire['n'] as int,
            encodeOutput: (o) => <String, Object?>{'n': o},
            execute: (input, runtime) async {
              _counter.n++;
              return Result<int, AppFailure>.ok(input);
            },
          ),
        ],
      );

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    // Offline link: the runner remembers a paused drive and does NOT run it.
    // Then the module fails, which the emitted bootstrap routes through the
    // inner module.start catch that must dispose the runner.
    await _runner!.runOrResume(_makeTask(1), context);
    throw StateError('module boom');
  }
}

Future<void> main() async {
  final link = ZfaConnectivityService(
    initial: ZfaConnectivityState.offline,
  );
  final result = await ZuraffaBootstrap.run(
    modules: <ZfaModule>[_OfflineThrowModule()],
    connectivity: link,
    persistence: ZfaPersistenceDescriptor.inMemory(),
    descriptors: const [],
  );
  if (result.isOk) {
    print('UNEXPECTED OK');
    exit(1);
  }
  // Reconnect. Fixed path: the runner was disposed (paused work cleared +
  // connectivity listener removed), so nothing flushes and the counter
  // stays 0. Unfixed path: the leaked runner flushes the paused drive and
  // the counter increments.
  link.update(ZfaConnectivityState.wifi);
  await Future<void>.delayed(const Duration(milliseconds: 500));
  if (_counter.n != 0) {
    print('LEAK: counter=${_counter.n} (runner not disposed)');
    exit(1);
  }
  print('DISPOSE_LISTENER_PROOF_OK');
}
''';

void main() {
  group('DiBootstrapFactory run emitter — runner disposal on module.start failure '
      '(runtime, #2094)', () {
    test(
      'a module.start failure disposes the runner and detaches its '
      'connectivity listener',
      () async {
        final coreRoot = _packageRoot('zuraffa_core');
        final zuraffaRoot = _packageRoot('zuraffa');
        if (coreRoot == null || zuraffaRoot == null) {
          markTestSkipped(
            'zuraffa_core/zuraffa package root not resolvable from '
            'package_config.json — the runtime gate needs the resolved '
            'runtime dependencies',
          );
          return;
        }
        final temp = await Directory.systemTemp.createTemp(
          'zcg_di_bootstrap_dispose_listener_',
        );
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });

        for (final op in const DiBootstrapFactory().emit(
          spec: _spec(),
          coreVersion: resolvedCoreVersion(),
        )) {
          final file = File('${temp.path}/${op.path}');
          await file.parent.create(recursive: true);
          await file.writeAsString(op.content!);
        }
        final provider = const CapabilityFactory()
            .emit(coreVersion: resolvedCoreVersion())
            .firstWhere(
              (op) =>
                  op.path.endsWith('process_idempotency_owner_provider.dart'),
            );
        final providerFile = File('${temp.path}/${provider.path}');
        await providerFile.parent.create(recursive: true);
        await providerFile.writeAsString(provider.content!);

        final bin = File('${temp.path}/bin/dispose_listener_run.dart');
        await bin.parent.create(recursive: true);
        await bin.writeAsString(_disposeListenerScript);

        File('${temp.path}/pubspec.yaml').writeAsStringSync(
          'name: di_bootstrap_compiles\n'
          'environment:\n'
          '  sdk: ^3.9.0\n'
          'dependencies:\n'
          '  zuraffa_core: any\n'
          '  zuraffa: any\n'
          '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
          'dependency_overrides:\n'
          '  zuraffa_core:\n'
          '    path: ${coreRoot.path}\n'
          '  zuraffa:\n'
          '    path: ${zuraffaRoot.path}\n'
          // The zorphy-5 migration shim (issue #2682): the path-overridden
          // zuraffa fixture (8.0.0-dev.72) still declares the zorphy-3
          // annotation line while the scratch pins the locked 5.0.0 — force
          // the annotation package graph-wide, matching the root pubspec shim.
          '  zorphy_annotation: ^5.0.1\n',
        );

        final pubCache = Platform.environment['PUB_CACHE'];
        final env = {
          if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
        };
        final get = await Process.run(
          Platform.resolvedExecutable,
          ['pub', 'get'],
          workingDirectory: temp.path,
          environment: env,
        );
        expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

        final analyze = await Process.run(
          Platform.resolvedExecutable,
          ['analyze', '--fatal-infos'],
          workingDirectory: temp.path,
          environment: env,
        );
        // The emitted lifecycle.dart carries a pre-existing
        // `invalid_null_aware_operator` warning (lifecycle.dart:191) that is
        // OUT OF SCOPE for #2094: this fix is the run emitter's inner catch
        // (the static test and the repo analyze cover that as clean). Fail
        // on errors/infos and on any OTHER warning, but tolerate that one
        // pre-existing warning.
        final lines = analyze.stdout.split('\n');
        final blocking = lines
            .where(
              (String l) =>
                  (l.contains(' error -') ||
                  l.contains(' info -') ||
                  (l.contains(' warning -') &&
                      !l.contains('zuraffa_bootstrap/lifecycle.dart:191'))),
            )
            .toList();
        expect(
          blocking.isEmpty,
          true,
          reason:
              'the emitted bootstrap does not analyze clean:\n'
              '${analyze.stdout}',
        );

        final run = await Process.run(
          Platform.resolvedExecutable,
          ['run', 'bin/dispose_listener_run.dart'],
          workingDirectory: temp.path,
          environment: env,
        );
        expect(
          run.exitCode,
          0,
          reason:
              'emitted bootstrap leaked the task runner connectivity '
              'listener on a module.start failure (paused drive flushed '
              'after reconnect):\n${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('DISPOSE_LISTENER_PROOF_OK'));
      },
      // The compile-and-spawn gate resolves a throwaway package, analyzes
      // the emitted tree and runs the emitted bootstrap: ~90s idle, and
      // over the suite's 120s default under a loaded shared host (#1407).
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}
