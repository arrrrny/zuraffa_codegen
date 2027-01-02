import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/emitted_facade_gate.dart';
import '../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the application composition emitter (AGENTS.md
/// rules 4 and 15, zuraffa_codegen#234 W5).
///
/// The unit suite asserts what the emitter *says*; this gate writes the real
/// composition into a throwaway package, resolves the real `zuraffa` /
/// `zuraffa_core` from pub, runs `dart analyze --fatal-infos` over it, and then
/// runs the emitted smoke test itself. An app composition that does not boot
/// is not a composition, so the gate executes what it emits instead of only
/// parsing it.
void main() {
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('zcg_app_compiles_');
  });

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  test('the emitted app analyzes clean and its smoke test passes', () async {
    // Every wiring the barrel owns is exercised here at once: a durable
    // persistence mechanism, a sync transport kind, a cache policy, two
    // routes and two plugins. The smoke test boots with in-memory
    // persistence, so the sqlite descriptor is only constructed, never
    // opened.
    const manifest = AppManifest(
      name: 'zcg_app_compiles',
      persistence: StorePersistence.sqlite,
      capabilities: ['session', 'cache'],
      syncTransport: 'http',
      cachePolicy: 'lru',
      tasks: [],
      routes: [
        AppRouteSpec(name: 'Home', path: '/'),
        AppRouteSpec(name: 'Item', path: '/items'),
      ],
      plugins: ['sync', 'cache'],
    );

    final composition = const AppCompositionFactory().emit(
      manifest,
      coreVersion: resolvedCoreVersion(),
    );
    for (final operation in composition.operations) {
      final target = File(p.join(project.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content!);
    }
    await _writeDiComposition(project);
    final proof = File(
      p.join(project.path, 'test/di/app_composition_test.dart'),
    )..parent.createSync(recursive: true);
    proof.writeAsStringSync(_compositionProof);

    _expectClean(
      project,
      testPaths: const [
        'test/app_smoke_test.dart',
        'test/xray/zfa_xray_test.dart',
        'test/di/app_composition_test.dart',
      ],
    );
  });

  test('the emitted app analyzes clean against the dev.34 kernel surface', () async {
    // The hosted line this generator emits pins `zuraffa`, whose own pubspec
    // pins `zuraffa_core` to an exact version, so a plain resolve of the
    // emitted pubspec never reaches the kernel that moved the proof machinery
    // (8.0.0-dev.34, kernel #294/#302). Force it, then prove the emitted tree
    // still analyzes: this is the gate that catches an emitted file naming a
    // harness symbol (`ZfaVirtualClock` and friends) while importing only the
    // runtime barrels.
    const manifest = AppManifest(
      name: 'zcg_app_kernel_surface',
      persistence: StorePersistence.inMemory,
      capabilities: [],
      syncTransport: 'none',
      cachePolicy: 'none',
      tasks: [],
      routes: [AppRouteSpec(name: 'Home', path: '/')],
      plugins: [],
    );

    // Target the kernel this checkout resolves once it carries the split, else
    // the first release that does: the gate has to stay meaningful on both
    // sides of a release bump instead of pinning one line forever.
    final resolved = resolvedCoreVersion();
    final target = proofMachineryLivesInTesting(resolved)
        ? resolved
        : '8.0.0-dev.34';
    for (final operation
        in const AppCompositionFactory()
            .emit(manifest, coreVersion: target)
            .operations) {
      final target = File(p.join(project.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content!);
    }
    await _writeDiComposition(project);

    // The emitted pubspec pins `zuraffa`, whose own pubspec pins
    // `zuraffa_core` to an exact version, so reaching the dev.34 kernel needs
    // an override even though the emission targets it.
    final pubspec = File(p.join(project.path, 'pubspec.yaml'));
    pubspec.writeAsStringSync(
      '${pubspec.readAsStringSync()}'
      'dependency_overrides:\n'
      '  zuraffa_core: $target\n',
    );

    // The kernel must compile before its surface can be measured, and a bare
    // caret would pair the newest annotation with it.
    final zorphy = resolvedZorphyRoots();
    if (zorphy == null) {
      fail(
        'zorphy / zorphy_annotation not resolvable from package_config.json — '
        'the compiles-clean gate must actually run, not skip',
      );
    }
    overrideZorphyPair(
      project,
      zorphyRoot: zorphy.zorphy,
      zorphyAnnotationRoot: zorphy.zorphyAnnotation,
    );

    // The emitted app pins the `zuraffa` facade, which is not published on the
    // 5.0.0 line (#2696 — the facade is generated, not pinned). Emit it from
    // the resolved kernel and override zuraffa to it; the dev.34
    // `zuraffa_core` override above is preserved (an existing override is
    // left alone), so the app still compiles against the dev.34 kernel surface.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail('zuraffa_core is not resolvable from package_config.json');
    }
    final facadeWorkspace = Directory.systemTemp.createTempSync('zcg_app_facade_');
    addTearDown(() {
      if (facadeWorkspace.existsSync()) {
        facadeWorkspace.deleteSync(recursive: true);
      }
    });
    final emitted = emitFacade(workspace: facadeWorkspace, coreRoot: coreRoot);
    overrideLayerLine(
      project,
      zuraffaRoot: emitted.facade,
      zuraffaCoreRoot: coreRoot,
    );

    final environment = <String, String>{
      if (Platform.environment['PUB_CACHE'] case final String cache)
        if (cache.isNotEmpty) 'PUB_CACHE': cache,
    };
    for (final step in <List<String>>[
      <String>['pub', 'get'],
      <String>['analyze', '--fatal-infos'],
    ]) {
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
            '`dart ${step.join(' ')}` failed on the emitted app resolved '
            'against zuraffa_core 8.0.0-dev.34:\n'
            '${result.stdout}\n${result.stderr}',
      );
    }
  });

  test('a declared reaction compiles and its chain is bounded at runtime', () async {
    const manifest = AppManifest(
      name: 'zcg_app_reaction',
      persistence: StorePersistence.inMemory,
      capabilities: [],
      syncTransport: 'none',
      cachePolicy: 'none',
      tasks: [],
      routes: [],
      plugins: [],
      reactions: [
        AppReactionSpec(
          on: 'PingEvent',
          output: 'PingOutcome',
          reactionId: 'ping_again',
          intent: 'PingEvent',
          importUri: 'package:zcg_app_reaction/reactions.dart',
          arguments: {'attempt': 'outcome.attempt + 1'},
          maxDepth: 3,
          retryKey: ['outcome.attempt'],
        ),
        AppReactionSpec(
          on: 'EchoEvent',
          output: 'EchoOutcome',
          reactionId: 'echo_again',
          intent: 'EchoEvent',
          importUri: 'package:zcg_app_reaction/reactions.dart',
          maxDepth: 5,
        ),
      ],
    );

    // Stamp the kernel this checkout resolved, not the layer line: the emitted
    // imports (runtime barrel vs testing barrel) follow the stamp, so a stamp
    // that lags the resolved kernel emits code for a surface that is gone.
    for (final operation
        in const AppCompositionFactory()
            .emit(manifest, coreVersion: resolvedCoreVersion())
            .operations) {
      final target = File(p.join(project.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content!);
    }
    await _writeDiComposition(project);
    File(p.join(project.path, 'lib', 'reactions.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_reactionFixture);
    File(p.join(project.path, 'test', 'reaction_proof_test.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_reactionProofFor(resolvedCoreVersion()));

    _expectClean(
      project,
      testPaths: const [
        'test/app_smoke_test.dart',
        'test/reaction_proof_test.dart',
      ],
    );
  });

  test('a generated registration taking the kernel ZfaContainer accepts '
      'bootstrap.container (arrrrny/zuraffa#2437)', () async {
    const manifest = AppManifest(
      name: 'zcg_app_registration',
      persistence: StorePersistence.inMemory,
      capabilities: [],
      syncTransport: 'none',
      cachePolicy: 'none',
      tasks: [],
      routes: [],
      plugins: [],
    );

    // Same rule as the reaction gate: the stamp and the kernel the tree is
    // compiled against must be the one kernel, or the imports describe a
    // surface the resolver never sees.
    for (final operation
        in const AppCompositionFactory()
            .emit(manifest, coreVersion: resolvedCoreVersion())
            .operations) {
      final target = File(p.join(project.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content!);
    }
    await _writeDiComposition(project);
    File(
        p.join(
          project.path,
          'lib',
          'src',
          'infrastructure',
          'registration.dart',
        ),
      )
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_registrationFixture);
    File(p.join(project.path, 'test', 'registration_proof_test.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_registrationProof);

    _expectClean(
      project,
      testPaths: const ['test/registration_proof_test.dart'],
    );
  });

  test(
    'a zuraffa_flutter consumer resolves the kernel aggregate transitively',
    () async {
      // The consumer declares the Flutter facade, which re-exports the pure
      // aggregate. The kernel files import `package:zuraffa` directly
      // (zuraffa_codegen#1341), while the composed pubspec deliberately
      // declares no `zuraffa:` line: the ecosystem manifest check bans the
      // aggregate from production dependencies (zuraffa_codegen#1236).
      //
      // This gate pins that transitive contract end to end: the app resolves,
      // the imports are satisfied through the facade's re-export, and the only
      // analyzer finding is `depend_on_referenced_packages` on the generated
      // files that import it. Any other finding fails here, and so does
      // silence: the pinned lint disappearing means the contract changed and
      // this gate must be revisited.
      const manifest = AppManifest(
        name: 'zcg_app_facade',
        persistence: StorePersistence.inMemory,
        capabilities: [],
        syncTransport: 'none',
        cachePolicy: 'none',
        tasks: [],
        routes: [],
        plugins: [],
      );
      for (final operation
          in const AppCompositionFactory()
              .emit(
                manifest,
                coreVersion: resolvedCoreVersion(),
                declaredDependencies: const {'zuraffa_flutter'},
              )
              .operations) {
        final target = File(p.join(project.path, operation.path));
        target.parent.createSync(recursive: true);
        target.writeAsStringSync(operation.content!);
      }
      await _writeDiComposition(project);

      final environment = _prepareGate(project);

      // The facade entry lives in the consumer's own pubspec; the composition
      // preserves it and appends no `zuraffa:` line. The stub reproduces the
      // one edge the kernel relies on: the facade re-exports the aggregate.
      // It is pure Dart on purpose, so this gate needs no Flutter toolchain.
      final facade = Directory(p.join(project.path, 'consumer_facade'))
        ..createSync();
      File(p.join(facade.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zuraffa_flutter\n'
        'environment:\n'
        '  sdk: $emittedSdkConstraint\n'
        'dependencies:\n'
        '  zuraffa: ^$layerLine\n',
      );
      File(p.join(facade.path, 'lib', 'zuraffa_flutter.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync("export 'package:zuraffa/zuraffa.dart';\n");
      final pubspec = File(p.join(project.path, 'pubspec.yaml'));
      final composed = pubspec.readAsStringSync();
      expect(
        composed,
        isNot(contains('\n  zuraffa: ')),
        reason:
            'a zuraffa_flutter consumer must not be composed a direct '
            'zuraffa dependency: the ecosystem manifest check bans it',
      );
      pubspec.writeAsStringSync(
        composed.replaceFirst(
          'dependencies:\n',
          'dependencies:\n  zuraffa_flutter:\n    path: ${facade.path}\n',
        ),
      );

      _expectStep(project, environment, [
        'pub',
        'get',
      ], why: 'the composed app does not resolve through the facade');

      final analyze = Process.runSync(
        Platform.resolvedExecutable,
        ['analyze'],
        workingDirectory: project.path,
        environment: environment,
        runInShell: false,
      );
      final findings = '${analyze.stdout}${analyze.stderr}'
          .split('\n')
          .where(
            (line) => RegExp(r'^\s+(info|warning|error) - ').hasMatch(line),
          )
          .toList();
      expect(
        findings,
        isNotEmpty,
        reason:
            'the undeclared aggregate import must be pinned, not silently '
            'clean: revisit this contract if the lint no longer fires',
      );
      for (final finding in findings) {
        expect(
          finding,
          contains('depend_on_referenced_packages'),
          reason: finding,
        );
        expect(finding, contains("'zuraffa'"), reason: finding);
      }

      _expectStep(project, environment, [
        'test',
        '-j',
        '2',
        'test/app_smoke_test.dart',
      ], why: 'the app does not boot through the facade');
    },
  );
}

/// The event, outcome and intent types the reaction manifest names.
///
/// The emitted bootstrap imports this library, so the proof runs the real
/// generated registration instead of a hand-built bus.
const String _reactionFixture = '''
class PingEvent {
  const PingEvent({required this.attempt});

  final int attempt;
}

class PingOutcome {
  const PingOutcome(this.attempt);

  final int attempt;
}

class EchoEvent {
  // Deliberately non-const: the emitted intent expression is `EchoEvent()`,
  // and the generator cannot know whether a consumer's constructor is const,
  // so the fixture must not make `prefer_const_constructors` fire on emitted
  // code the generator does not own.
  EchoEvent();

  @override
  bool operator ==(Object other) => other is EchoEvent;

  @override
  int get hashCode => 0;
}

class EchoOutcome {
  const EchoOutcome();
}
''';

/// The reaction fixture, with the kernel imports its target needs.
///
/// It drives `ZfaVirtualClock`, which lives only in the kernel's testing barrel
/// from dev.34 through dev.52 and in the runtime barrel before and after that
/// interval (kernels #294/#302 and #421).
String _reactionProofFor(String coreVersion) {
  final barrels =
      kernelBarrelsFor(
            coreVersion: coreVersion,
            proofReference: KernelProofReference.virtualClock,
          )
          .map(
            (url) => url == 'package:zuraffa_core/zuraffa_core.dart'
                ? "import '$url' hide ZuraffaBootstrap;"
                : "import '$url';",
          )
          .join('\n');
  return _reactionProofSource.replaceFirst(
    "import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap;",
    barrels,
  );
}

/// The proof harness: a retry-keyed chain fires to its declared depth, and a
/// value-equal chain without a retry key is halted as a cycle.
const String _reactionProofSource = '''
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap;
import 'package:zcg_app_reaction/reactions.dart';
import 'package:zcg_app_reaction/src/app/zcg_app_reaction_bootstrap.dart';

Future<ZuraffaBootstrap> _boot() async {
  final clock = ZfaVirtualClock(0);
  final booted = await ZuraffaBootstrap.run(
    descriptors: const [],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
    context: () => ZfaContext.root(clock: clock),
  );
  final failure = booted.errorOrNull;
  expect(failure, isNull, reason: '\$failure');
  final app = booted.valueOrNull!;
  addTearDown(app.dispose);
  return app;
}

void main() {
  test('a retry-keyed reaction fires to its declared depth', () async {
    final app = await _boot();
    final clock = ZfaVirtualClock(0);
    var hops = 0;
    final result = await app.container.reactionBus.run(
      const PingEvent(attempt: 0),
      ZfaContext.root(clock: clock),
      handler: (intent, context) async {
        hops++;
        return Result<Object?, AppFailure>.ok(
          PingOutcome((intent! as PingEvent).attempt),
        );
      },
    );

    // maxDepth 3: the first dispatch plus three fired hops.
    expect(hops, 4);
    // `ZfaReactionBus.run` answers `Ok` whenever it produced a report, even for
    // a failed chain — the halt code lives on `ZfaReactionRun.failure`
    // (`hasFailure`), not on the outer result's error channel.
    expect(result.valueOrNull?.failure?.code, 'reaction.cycleDepth');
  });

  test('a repeating chain without a retry key is halted as a cycle', () async {
    final app = await _boot();
    final clock = ZfaVirtualClock(0);
    var hops = 0;
    final result = await app.container.reactionBus.run(
      EchoEvent(),
      ZfaContext.root(clock: clock),
      handler: (intent, context) async {
        hops++;
        return const Result<Object?, AppFailure>.ok(EchoOutcome());
      },
    );

    // The second value-equal intent re-enters a state already occupied.
    expect(hops, 2);
    // Read the halt through the report, like the depth case above.
    expect(result.valueOrNull?.failure?.code, 'reaction.cycle');
  });
}
''';

/// A generated DI registration: it takes the kernel `ZfaContainer`, exactly
/// as `zfa make repository:<Entity> --store --persistence sqlite` emits it.
const String _registrationFixture = '''
import 'package:zuraffa/zuraffa.dart';

/// Registers a pool-backed task on [container].
int registerPoolTask(ZfaContainer container) =>
    container.registry.typeNames.length;
''';

/// The proof: `bootstrap.container` IS the kernel type the registration
/// takes. Before the fix the bootstrap declared a second local `ZfaContainer`
/// and this call did not compile.
const String _registrationProof = '''
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap;
import 'package:zcg_app_registration/src/app/zcg_app_registration.dart';
import 'package:zcg_app_registration/src/infrastructure/registration.dart';

void main() {
  test('a kernel-typed registration consumes bootstrap.container', () async {
    final booted = await ZuraffaBootstrap.run(
      descriptors: const [],
      persistence: const ZfaPersistenceDescriptor.inMemory(),
    );
    final failure = booted.errorOrNull;
    expect(failure, isNull, reason: '\$failure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);
    expect(registerPoolTask(app.container), 0);
  });
}
''';

/// Writes the DI composition `zfa make` plans beside the app.
///
/// The X-Ray seam is installed over `AppComposition`, so the `zfa app` output
/// alone is an intermediate tree: the composition root is the DI plugin's
/// artifact and only exists once the app is fully generated. The gate
/// materializes it exactly as the plugin emits it instead of hand-writing a
/// stand-in.
///
/// The context is rooted at [project] so the plugin sees the app files already
/// written there: `zfa app` declares the application's own `ZuraffaBootstrap`,
/// and the composition must name that declaration (zuraffa_codegen#1314).
Future<void> _writeDiComposition(Directory project) async {
  final context = GenerationContext.create(root: project.path);
  final plan = await DiPlugin(entities: []).plan(context);
  for (final operation in plan.operations) {
    final target = File(p.join(project.path, operation.path));
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(operation.content!);
  }
}

/// The proof: the application's boot value IS what `AppComposition.compose`
/// takes.
///
/// `zfa app` declares an app-local `ZuraffaBootstrap`; the DI composition used
/// to name the kernel's unrelated `final` class, so this call did not compile
/// (zuraffa_codegen#1314).
const String _compositionProof = r'''
import 'package:test/test.dart';
import 'package:zuraffa/zuraffa.dart';
import 'package:zcg_app_compiles/src/app/zcg_app_compiles.dart';
import 'package:zcg_app_compiles/src/di/app_composition.dart';

void main() {
  test('the app boot satisfies AppComposition.compose', () async {
    final booted = await boot(
      persistence: const ZfaPersistenceDescriptor.inMemory(),
    );
    final bootFailure = booted.errorOrNull;
    expect(bootFailure, isNull, reason: '$bootFailure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);

    final composition = AppComposition.compose(bootstrap: app);
    expect(identical(composition.bootstrap, app), isTrue);
  });
}
''';

/// Writes the gate's shared setup into [project] and returns the environment
/// its dart steps run with.
///
/// The setup is what makes a compiles-clean gate measure the generator: the
/// facade is emitted from this checkout (not the last hosted release), the
/// zorphy pair is pinned to the one resolved here, and the analysis options
/// apply the consumer-grade lint set.
Map<String, String> _prepareGate(Directory project) {
  final environment = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };

  // Resolve the emitted constraints against the line this generator resolved,
  // never the registry: `zuraffa_core` is a prerelease caret, so a fresh
  // resolve floats to the newest hosted prerelease while the emission above is
  // stamped for the kernel in this checkout. Two kernels, one emitted tree, and
  // the analyzer reports the difference as undefined types (issue #405).
  //
  // The facade is emitted from THIS checkout rather than taken from pub: the
  // hosted facade may trail the kernel line it is resolved beside (a held
  // facade, zuraffa#2468), and a compiles-clean gate measures the generator,
  // not the last release (AGENTS.md rule 15).
  // zuraffa_core is the only root needed here: the facade itself is emitted
  // from it and overridden in below, so a generated-not-pinned facade need not
  // be resolvable from pub (#2696). Emitting from the resolved kernel (not the
  // registry) is what keeps the gate measuring the generator, not the last
  // release.
  final zuraffaCore = zuraffaCorePackageRoot();
  if (zuraffaCore == null) {
    fail(
      'zuraffa_core is not resolvable from package_config.json — the '
      'compiles-clean gate must actually run, not skip',
    );
  }
  final facadeWorkspace = Directory.systemTemp.createTempSync(
    'zcg_app_facade_',
  );
  addTearDown(() {
    if (facadeWorkspace.existsSync()) {
      facadeWorkspace.deleteSync(recursive: true);
    }
  });
  final emitted = emitFacade(
    workspace: facadeWorkspace,
    coreRoot: zuraffaCore,
  );
  overrideLayerLine(
    project,
    zuraffaRoot: emitted.facade,
    zuraffaCoreRoot: zuraffaCore,
  );

  // Both zorphy constraints are carets, so a fresh resolve can pair the newer
  // annotation with the older generator. Pin the pair this checkout resolved.
  final zorphy = resolvedZorphyRoots();
  if (zorphy == null) {
    fail(
      'zorphy / zorphy_annotation not resolvable from package_config.json — '
      'the compiles-clean gate must actually run, not skip',
    );
  }
  overrideZorphyPair(
    project,
    zorphyRoot: zorphy.zorphy,
    zorphyAnnotationRoot: zorphy.zorphyAnnotation,
  );

  // `dart analyze` without an options file enables no lints, so a composition
  // full of `prefer_const`, `annotate_overrides` and missing return types
  // still reads clean (zuraffa_codegen#776). Analyze the emitted app under the
  // same gate a consumer applies: the fleet's recommended set, the consumer
  // fixtures' strict modes, and the extra rules the reported app enabled.
  File(p.join(project.path, 'analysis_options.yaml')).writeAsStringSync('''
include: package:lints/recommended.yaml
analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
linter:
  rules:
    - avoid_redundant_argument_values
    - always_declare_return_types
    - prefer_const_constructors
    - prefer_const_declarations
    - unnecessary_lambdas
''');

  return environment;
}

/// Runs one dart step of the gate, reporting the command's own output on
/// failure so a broken emission names the emitted file and line instead of a
/// bare exit code.
void _expectStep(
  Directory project,
  Map<String, String> environment,
  List<String> step, {
  required String why,
}) {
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

/// Runs the emitted package's gates in order: resolve, analyze, smoke test.
void _expectClean(
  Directory project, {
  List<String> testPaths = const ['test/app_smoke_test.dart'],
}) {
  final environment = _prepareGate(project);
  _expectStep(project, environment, [
    'pub',
    'get',
  ], why: 'the emitted pubspec does not resolve');
  _expectStep(project, environment, [
    'analyze',
    '--fatal-infos',
  ], why: 'the emitted app does not compile against the real v8 packages');
  _expectStep(project, environment, [
    'test',
    '-j',
    '2',
    ...testPaths,
  ], why: 'the emitted app boots but its test does not pass');
}
