import 'dart:async';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

import '../core/builder/factories/locked_zorphy_annotation.dart';
import '../support/compiles_clean_gate.dart';
import '../support/emitted_facade_gate.dart';
import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';
import '../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the pure-Dart v8 emitters (AGENTS.md rule 4).
///
/// The plugin suites assert substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics — which is why five emitted-code compile blockers
/// (super-call ordering, `Result.ok<…>`, nullable `sliceFor`, non-required
/// `RouteParams`, the self-recursive view getter) all passed CI. This gate runs
/// the real analyzer over the emitters' actual output.
///
/// The emitted units reference the feature's own domain types (the entity, its
/// use case/intents, the concrete state classes zorphy generates, the view
/// widgets and the guards), so the fixture supplies minimal stubs for exactly
/// those and resolves every framework symbol from the facade this generator
/// emits ([emitFacade]) over the resolved kernel.
///
/// **Fan-out.** The fixtures go through [PooledCompilesCleanGate], which bounds
/// how many `dart analyze` children run at once (`ZfaPool`, default 4,
/// `ZCG_COMPILES_CLEAN_CONCURRENCY`-tunable), gives each fixture its own
/// timeout (`ZCG_COMPILES_CLEAN_TIMEOUT_SECONDS`), and reports **every**
/// failing fixture — sorted by name, so the report order never follows
/// completion order (zuraffa_codegen#160).
///
/// **Scope.** The router emitter is excluded: a `GoRoute` builder must return a
/// Flutter `Widget`, so its output cannot be analyzed in this pure-Dart package
/// (which has no Flutter SDK dependency). The five emitters covered here are the
/// ones that produced the reported blockers.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_compiles_clean_'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('state, controller and view emit compilable Dart', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
      );
      return;
    }
    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot);

    // The positive control (issue #159): the gate keeps one test that really
    // runs the analyzer over the emitted unit, so the fake below can never
    // become the only path this behaviour is checked on.
    final report = await _gate(
      const LocalZfaProcessManager(),
      temp,
    ).run([_combinedUnit(emitted, coreRoot)]);

    final gate = report.outcomes.single;
    expect(
      gate.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${gate.pubGet?.stderr}',
    );
    expect(
      gate.analyze?.exitCode,
      0,
      reason: 'emitted output does not compile:\n${gate.analyze?.stdout}',
    );
    expect(report.failures, isEmpty, reason: report.describe());
  });

  test(
    'the gate runs end to end on FakeZfaProcessManager, spawning nothing',
    () async {
      final fake = FakeZfaProcessManager.succeeding();

      final report = await _gate(fake, temp).run([
        _combinedUnit((
          facade: Directory(temp.path),
          coreVersion: '0.0.0',
        ), Directory(temp.path)),
      ]);

      // The seam is what makes this suite hermetic: both toolchain steps were
      // issued, in order, in the fixture's own project — and no `dart` was
      // spawned.
      expect(fake.commands, [
        [Platform.resolvedExecutable, 'pub', 'get'],
        [Platform.resolvedExecutable, 'analyze', '--fatal-infos'],
      ]);
      expect(
        fake.invocations.map((i) => i.workingDirectory),
        everyElement(report.outcomes.single.project),
      );
      expect(report.outcomes.single.pubGet?.exitCode, 0);
      expect(report.outcomes.single.analyze?.exitCode, 0);
    },
  );

  test('a failing analyzer answer fails the gate, on the fake too', () async {
    final fake = FakeZfaProcessManager(
      onRun: (executable, arguments, workingDirectory) async =>
          arguments.first == 'analyze'
          ? const ZfaProcessResult(
              exitCode: 1,
              stdout:
                  'lib/fixture.dart:1:1 error - emitted code does not compile',
            )
          : const ZfaProcessResult(exitCode: 0),
    );

    final report = await _gate(fake, temp).run([
      _combinedUnit((
        facade: Directory(temp.path),
        coreVersion: '0.0.0',
      ), Directory(temp.path)),
    ]);

    final gate = report.outcomes.single;
    expect(gate.pubGet?.exitCode, 0);
    expect(gate.analyze?.exitCode, 1);
    expect(gate.analyze?.stdout, contains('does not compile'));
    expect(report.passed, isFalse);
    expect(report.failures.single.name, gate.name);
  });

  group('pooled fan-out', () {
    test('the bound is reached and never exceeded', () async {
      var inFlight = 0;
      var peak = 0;
      final fake = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) async {
          inFlight++;
          if (inFlight > peak) peak = inFlight;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          inFlight--;
          return const ZfaProcessResult(exitCode: 0);
        },
      );

      final report = await _gate(fake, temp, concurrency: 2).run([
        for (var index = 0; index < 6; index++)
          _combinedUnit(_placeholderFacade(temp), temp, name: 'fixture-$index'),
      ]);

      expect(report.outcomes, hasLength(6));
      // Bounded AND actually used: a serial loop answers 1 here, and an
      // unbounded fan-out answers 6.
      expect(peak, 2);
      expect(inFlight, 0);
    });

    test('every failure lands in one report, sorted by name not by completion '
        'order', () async {
      final fake = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) async {
          final fixture = workingDirectory!.split('/').last;
          // Completion order is the reverse of the report order.
          final delay = switch (fixture) {
            'delta' => 5,
            'bravo' => 40,
            _ => 20,
          };
          await Future<void>.delayed(Duration(milliseconds: delay));
          final fails =
              arguments.first == 'analyze' &&
              (fixture == 'bravo' || fixture == 'delta');
          if (!fails) return const ZfaProcessResult(exitCode: 0);
          return ZfaProcessResult(
            exitCode: 1,
            stdout:
                'lib/$fixture.dart:1:1 error - $fixture does not compile\n'
                'lib/$fixture.dart:9:3 error - a second diagnostic',
          );
        },
      );

      final report = await _gate(fake, temp, concurrency: 4).run([
        for (final name in ['alpha', 'bravo', 'charlie', 'delta'])
          _combinedUnit(_placeholderFacade(temp), temp, name: name),
      ]);

      expect(report.outcomes.map((outcome) => outcome.name), [
        'alpha',
        'bravo',
        'charlie',
        'delta',
      ]);
      expect(report.failures.map((outcome) => outcome.name), [
        'bravo',
        'delta',
      ]);
      expect(report.failures.map((outcome) => outcome.firstDiagnostic), [
        'lib/bravo.dart:1:1 error - bravo does not compile',
        'lib/delta.dart:1:1 error - delta does not compile',
      ]);
      final reportLines = report
          .describe()
          .split('\n')
          .where((line) => line.contains(' error - '))
          .toList();
      expect(reportLines, hasLength(2));
      expect(reportLines.first, contains('bravo'));
      expect(reportLines.last, contains('delta'));
    });

    test('a hanging fixture times out by name, the rest still run', () async {
      final hanging = Completer<ZfaProcessResult>();
      final fake = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) {
          final hangingAnalyze =
              workingDirectory!.endsWith('/hang') &&
              arguments.first == 'analyze';
          return hangingAnalyze
              ? hanging.future
              : Future<ZfaProcessResult>.value(
                  const ZfaProcessResult(exitCode: 0),
                );
        },
      );

      final report =
          await _gate(
            fake,
            temp,
            concurrency: 2,
            fixtureTimeout: const Duration(milliseconds: 100),
          ).run([
            _combinedUnit(_placeholderFacade(temp), temp, name: 'hang'),
            _combinedUnit(_placeholderFacade(temp), temp, name: 'healthy'),
          ]);

      expect(report.outcomes.map((outcome) => outcome.name), [
        'hang',
        'healthy',
      ]);
      expect(report.failures.map((outcome) => outcome.name), ['hang']);
      expect(report.failures.single.timeout, const Duration(milliseconds: 100));
      expect(report.failures.single.firstDiagnostic, contains('timed out'));
      expect(report.outcomes.last.passed, isTrue);
    }, timeout: const Timeout(Duration(seconds: 20)));

    test('a fixture that cannot spawn is reported, not thrown past the '
        'others', () async {
      final fake = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) {
          if (workingDirectory!.endsWith('/unstartable')) {
            throw const ProcessException('dart', <String>[
              'analyze',
            ], 'No such file or directory');
          }
          return const ZfaProcessResult(exitCode: 0);
        },
      );

      final report = await _gate(fake, temp, concurrency: 2).run([
        _combinedUnit(_placeholderFacade(temp), temp, name: 'unstartable'),
        _combinedUnit(_placeholderFacade(temp), temp, name: 'runnable'),
      ]);

      expect(report.outcomes.map((outcome) => outcome.name), [
        'runnable',
        'unstartable',
      ]);
      expect(report.failures.map((outcome) => outcome.name), ['unstartable']);
      expect(report.failures.single.error, contains('No such file'));
      expect(report.passed, isFalse);
    });

    test('concurrency and fixture timeout are env-tunable, with the documented '
        'defaults', () {
      expect(PooledCompilesCleanGate.concurrencyFrom(const {}), 4);
      expect(
        PooledCompilesCleanGate.concurrencyFrom(const {
          PooledCompilesCleanGate.concurrencyVariable: '7',
        }),
        7,
      );
      expect(
        PooledCompilesCleanGate.concurrencyFrom(const {
          PooledCompilesCleanGate.concurrencyVariable: '0',
        }),
        4,
        reason:
            'a non-positive bound is not a bound — fall back to the default',
      );
      expect(
        PooledCompilesCleanGate.concurrencyFrom(const {
          PooledCompilesCleanGate.concurrencyVariable: 'many',
        }),
        4,
      );
      expect(
        PooledCompilesCleanGate.timeoutFrom(const {}),
        const Duration(seconds: 120),
      );
      expect(
        PooledCompilesCleanGate.timeoutFrom(const {
          PooledCompilesCleanGate.timeoutVariable: '30',
        }),
        const Duration(seconds: 30),
      );
      expect(
        PooledCompilesCleanGate.timeoutFrom(const {
          PooledCompilesCleanGate.timeoutVariable: '-1',
        }),
        const Duration(seconds: 120),
      );
    });

    test('the constructor wires the env tunables onto the fields', () {
      final gate = PooledCompilesCleanGate(
        processes: FakeZfaProcessManager.succeeding(),
        workspace: temp,
        environment: const {
          PooledCompilesCleanGate.concurrencyVariable: '2',
          PooledCompilesCleanGate.timeoutVariable: '7',
        },
      );

      // The readers are asserted above; this is the wiring they feed. A swapped
      // pair of calls, or a bare default in the initializer, keeps the reader
      // test green while a CI job's `ZCG_COMPILES_CLEAN_CONCURRENCY` silently
      // stops applying.
      expect(gate.concurrency, 2);
      expect(gate.fixtureTimeout, const Duration(seconds: 7));
    });

    test('an explicit non-positive concurrency falls back to the default, not '
        'to a kernel failure inside run()', () {
      final gate = PooledCompilesCleanGate(
        processes: FakeZfaProcessManager.succeeding(),
        workspace: temp,
        concurrency: 0,
      );

      expect(gate.concurrency, PooledCompilesCleanGate.defaultConcurrency);
    });

    test('a deliberately broken fixture still fails the gate, named with its '
        'first diagnostic (negative control)', () async {
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved kernel dependency',
        );
        return;
      }
      final emitted = emitFacade(workspace: temp, coreRoot: coreRoot);

      final report =
          await _gate(const LocalZfaProcessManager(), temp, concurrency: 2).run(
            [
              _combinedUnit(emitted, coreRoot),
              CompilesCleanFixture(
                name: 'broken',
                files: {
                  'pubspec.yaml': facadeConsumerPubspec(
                    name: 'zcg_compiles_clean',
                    emitted: emitted,
                    coreRoot: coreRoot,
                  ),
                  'lib/broken.dart': "int broken = 'not an int';\n",
                },
              ),
            ],
          );

      expect(report.outcomes.map((outcome) => outcome.name), [
        'broken',
        'combined',
      ]);
      expect(report.passed, isFalse);
      expect(report.failures.map((outcome) => outcome.name), ['broken']);
      expect(report.failures.single.firstDiagnostic, contains('broken.dart'));
      expect(report.describe(), contains('broken'));
    });
  });

  group('fixture directories', () {
    test('a dot-only fixture name is not a directory name, so it cannot write '
        'beside the workspace', () async {
      final workspace = Directory('${temp.path}/ws')..createSync();
      final report = await _gate(FakeZfaProcessManager.succeeding(), workspace)
          .run([
            CompilesCleanFixture(
              name: '..',
              files: {'pubspec.yaml': 'name: a'},
            ),
          ]);

      final outcome = report.outcomes.single;
      expect(
        outcome.project,
        '${workspace.path}/${PooledCompilesCleanGate.fallbackDirectory}',
      );
      // `..` resolves to the workspace's parent: a fixture written there leaves
      // the gate's own scratch space, which is what the name guard promises it
      // cannot do.
      expect(File('${temp.path}/pubspec.yaml'), isNot(isFile));
      expect(File('${outcome.project}/pubspec.yaml'), isFile);
    });

    test('a fixture file key that escapes its project is refused, before any '
        'toolchain step runs', () async {
      final fake = FakeZfaProcessManager.succeeding();
      final report = await _gate(fake, temp).run([
        CompilesCleanFixture(
          name: 'escape',
          files: {'lib/../../evil.dart': 'void main() {}'},
        ),
      ]);

      expect(report.passed, isFalse);
      expect(report.failures.single.error, contains('escapes'));
      expect(File('${temp.path}/evil.dart'), isNot(isFile));
      expect(
        fake.commands,
        isEmpty,
        reason: 'the fixture never reached pub get',
      );
    });

    test('duplicate fixture names fail fast instead of sharing one project '
        'the pool then runs children in concurrently', () async {
      final fake = FakeZfaProcessManager.succeeding();

      await expectLater(
        _gate(fake, temp).run([
          _combinedUnit(_placeholderFacade(temp), temp, name: 'dup'),
          _combinedUnit(_placeholderFacade(temp), temp, name: 'dup'),
        ]),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('unique'),
          ),
        ),
      );
      expect(fake.commands, isEmpty);
      expect(Directory('${temp.path}/dup'), isNot(isDirectory));
    });

    test('two distinct names that sanitize onto one directory are a collision '
        'too', () async {
      // A name-only check passes this pair and still puts both fixtures in
      // `<ws>/a-b`; the guard reads the derived directory for that reason.
      await expectLater(
        _gate(FakeZfaProcessManager.succeeding(), temp).run([
          _combinedUnit(_placeholderFacade(temp), temp, name: 'a b'),
          _combinedUnit(_placeholderFacade(temp), temp, name: 'a-b'),
        ]),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

/// The gate over [workspace], with the pooled defaults unless a test pins them.
PooledCompilesCleanGate _gate(
  ZfaProcessManager processes,
  Directory workspace, {
  int? concurrency,
  Duration? fixtureTimeout,
}) => PooledCompilesCleanGate(
  processes: processes,
  workspace: workspace,
  concurrency: concurrency,
  fixtureTimeout: fixtureTimeout,
);

/// A facade value for the tests that only exercise fixture bookkeeping and
/// never run a toolchain step, so no facade is ever emitted.
EmittedFacade _placeholderFacade(Directory workspace) =>
    (facade: workspace, coreVersion: '0.0.0');

/// The combined compilation unit — every pure-Dart emitter's real output plus
/// the feature-specific stubs the generator does not emit — as one fixture.
CompilesCleanFixture _combinedUnit(
  EmittedFacade emitted,
  Directory coreRoot, {
  String? name,
}) => CompilesCleanFixture(
  name: name ?? 'combined',
  files: {
    'pubspec.yaml': facadeConsumerPubspec(
      name: 'zcg_compiles_clean',
      emitted: emitted,
      coreRoot: coreRoot,
      // The state and controller parts import the zorphy annotations
      // directly (the kernel barrel does not re-export them), so the merged
      // unit's consumer declares it (zuraffa_codegen#775).
      extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()},
    ),
    // The state parts are colocated under the feature directory, and their
    // entity import is relative to it (arrrrny/zuraffa_codegen#509): analyzing
    // the merged unit anywhere else resolves that import from the wrong base.
    'lib/src/features/product/fixture.dart': _fixtureSource(
      emitted.coreVersion,
    ),
    'lib/src/domain/entities/product/product.dart': _entitySource,
  },
);

const _feature = VpcFeature(
  entity: 'Product',
  feature: 'product',
  intents: [
    VpcIntent(
      name: 'LoadProduct',
      usecase: 'GetProductUseCase',
      resultType: 'Product',
      slice: 'activeSlice',
    ),
  ],
);

/// The combined compilation unit: every pure-Dart emitter's real output plus
/// the feature-specific stubs the generator does not emit.
String _fixtureSource(String coreVersion) {
  final parts = <String>[
    StatePlugin().emitDomainState(_feature, coreVersion: coreVersion),
    StatePlugin().emitUiState(_feature, coreVersion: coreVersion),
    ControllerPlugin().emitController(_feature, coreVersion: coreVersion),
    ViewPlugin().emitView(_feature),
  ];

  final imports = <String>{};
  final body = <String>[];
  for (final part in parts) {
    for (final line in part.split('\n')) {
      if (line.startsWith('import ')) {
        if (_isUnmaterializedSiblingImport(line)) continue;
        imports.add(line);
      } else if (!line.startsWith('part ')) {
        // A merged unit is not the spec library: its `part` directive would
        // point at a generated sibling that does not exist here (issue #546).
        body.add(line);
      }
    }
    body.add('');
  }

  // The same reason the `part` lines are dropped, one hop further out: an
  // emitted part that *imports* a generated sibling (`*.zfa.dart`,
  // `*.zorphy.dart`) or the use-case library this unit replaces with the
  // `GetProductUseCase` stub below names a file the merged unit cannot have.
  // Leaving those imports in made the fixture fail to analyze for a reason
  // that was the fixture's, not the emitter's — the failure that landed with
  // #614 and read as two red compiles-clean tests.
  //
  // Only these two documented shapes are dropped: any OTHER unresolved import
  // still fails the gate, so a genuinely broken emission cannot hide here.
  bool mergedAway(String line) =>
      line.contains('.zfa.dart') ||
      line.contains('.zorphy.dart') ||
      line.contains('domain/usecases/get_product_use_case.dart');
  imports.removeWhere(mergedAway);

  // One file, several parts: when the set carries the Layer-3 umbrella (the
  // view part's import), the narrower Layer-1 imports it re-exports read as
  // `unnecessary_import` under `--fatal-infos` even though each part's own
  // library needs exactly its own list. The merged unit cannot prove a
  // per-part import list anyway; each part's compiles-clean gate
  // (`test/plugins/<plugin>/<plugin>_compiles_clean_test.dart`) proves that
  // (zuraffa_codegen#775).
  const umbrella = "import 'package:zuraffa/zuraffa.dart';";
  if (imports.contains(umbrella)) {
    imports.removeWhere(
      (line) =>
          line == "import 'package:zuraffa_core/zuraffa_core.dart';" ||
          line == "import 'package:zorphy_annotation/zorphy_annotation.dart';",
    );
  }

  return [...imports, '', ...body, _stubs].join('\n');
}

/// Whether [importLine] points at a generated sibling this merged unit does
/// not materialize: the controller and view reference their colocated
/// `<feature>_ui_state.zfa.dart` part and the feature's use-case library, and
/// [_stubs] declares those symbols inline instead. Same reasoning as the
/// dropped `part` directives in [_fixtureSource] (issue #546).
bool _isUnmaterializedSiblingImport(String importLine) {
  final uri = RegExp(r"^import '([^']+)';").firstMatch(importLine)?.group(1);
  if (uri == null) return false;
  return uri.endsWith('_ui_state.zfa.dart') ||
      uri.contains('/domain/usecases/');
}

/// The entity library the state parts import, materialized at the path
/// `lib/src/features/product/../../domain/entities/product/product.dart`
/// resolves to.
const _entitySource = '''
import 'package:zuraffa/zuraffa.dart';

class Product implements ZorphyEntityBase<Object> {
  const Product();

  // `zorphy_annotation` 3.7.0 requires the wire encoder on the base, with the
  // recursion policy across a generic hop. The stub carries no fields.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};
}
''';

/// Minimal stand-ins for the symbols the generator expects the host app (or a
/// sibling generator) to provide. They carry no behaviour — just the shapes the
/// emitted code touches — so the analyzer can type-check the output.
const _stubs = r'''
// ===== Feature-specific stubs (not emitted by these plugins) =====
class ProductUiState {
  ProductUiState copyWith({AsyncSlice<Product>? activeSlice}) => this;
  AsyncSlice<Product> get activeSlice =>
      AsyncSlice<Product>.ready(data: const Product(), isRefreshing: false);
  AsyncSlice<void> get submitSlice => AsyncSlice<void>.idle();
  ZorphyPatch<Product>? get editDraft => null;
}

class GetProductUseCase {
  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) async => Result<Product, AppFailure>.ok(const Product());
}

class LoadProductIntent implements ZorphyIntentBase {
  const LoadProductIntent();

  // 3.7.0 requires both members on an intent. A stand-in has no payload, so it
  // encodes an empty map and reports a fixed digest — stable, which is the only
  // property the interface actually promises.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};

  String intentDigest() => 'LoadProductIntent';
}
''';
