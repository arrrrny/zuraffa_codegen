import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

import '../support/compiles_clean_gate.dart';
import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

/// Compiles-clean gate for the pure-Dart v8 emitters (AGENTS.md rule 4).
///
/// The plugin suites assert substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics — which is why five emitted-code compile blockers
/// (super-call ordering, `Result.success<…>`, nullable `sliceFor`, non-required
/// `RouteParams`, the self-recursive view getter) all passed CI. This gate runs
/// the real analyzer over the emitters' actual output.
///
/// The emitted units reference the feature's own domain types (the entity, its
/// use case/intents, the concrete state classes zorphy generates, the view
/// widgets and the guards), so the fixture supplies minimal stubs for exactly
/// those and resolves every framework symbol from the real `zuraffa` package.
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

  test(
    'state, controller, view, route-params and route emit compilable Dart',
    () async {
      final zuraffaRoot = _zuraffaPackageRoot();
      if (zuraffaRoot == null) {
        markTestSkipped(
          'zuraffa package root not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved zuraffa dependency',
        );
        return;
      }

      // The positive control (issue #159): the gate keeps one test that really
      // runs the analyzer over the emitted unit, so the fake below can never
      // become the only path this behaviour is checked on.
      final report = await _gate(
        const LocalZfaProcessManager(),
        temp,
      ).run([_combinedUnit(zuraffaRoot)]);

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
    },
  );

  test(
    'the gate runs end to end on FakeZfaProcessManager, spawning nothing',
    () async {
      final fake = FakeZfaProcessManager.succeeding();

      final report = await _gate(
        fake,
        temp,
      ).run([_combinedUnit(Directory(temp.path))]);

      // The seam is what makes this suite hermetic: both toolchain steps were
      // issued, in order, in the fixture's own project — and no `dart` was
      // spawned.
      expect(fake.commands, [
        [Platform.resolvedExecutable, 'pub', 'get'],
        [Platform.resolvedExecutable, 'analyze'],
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

    final report = await _gate(
      fake,
      temp,
    ).run([_combinedUnit(Directory(temp.path))]);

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
          _combinedUnit(Directory(temp.path), name: 'fixture-$index'),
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
          _combinedUnit(Directory(temp.path), name: name),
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
            _combinedUnit(Directory(temp.path), name: 'hang'),
            _combinedUnit(Directory(temp.path), name: 'healthy'),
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
        _combinedUnit(Directory(temp.path), name: 'unstartable'),
        _combinedUnit(Directory(temp.path), name: 'runnable'),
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
      final zuraffaRoot = _zuraffaPackageRoot();
      if (zuraffaRoot == null) {
        markTestSkipped(
          'zuraffa package root not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved zuraffa dependency',
        );
        return;
      }

      final report =
          await _gate(const LocalZfaProcessManager(), temp, concurrency: 2).run(
            [
              _combinedUnit(zuraffaRoot),
              CompilesCleanFixture(
                name: 'broken',
                files: {
                  'pubspec.yaml': _pubspec(zuraffaRoot),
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
          _combinedUnit(Directory(temp.path), name: 'dup'),
          _combinedUnit(Directory(temp.path), name: 'dup'),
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
          _combinedUnit(Directory(temp.path), name: 'a b'),
          _combinedUnit(Directory(temp.path), name: 'a-b'),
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

/// The combined compilation unit — every pure-Dart emitter's real output plus
/// the feature-specific stubs the generator does not emit — as one fixture.
CompilesCleanFixture _combinedUnit(Directory zuraffaRoot, {String? name}) =>
    CompilesCleanFixture(
      name: name ?? 'combined',
      files: {
        'pubspec.yaml': _pubspec(zuraffaRoot),
        'lib/fixture.dart': _fixtureSource(),
      },
    );

/// The fixture package's manifest, resolving `zuraffa` from [zuraffaRoot].
String _pubspec(Directory zuraffaRoot) =>
    'name: zcg_compiles_clean\n'
    'environment:\n'
    '  sdk: ^3.11.0\n'
    'dependencies:\n'
    '  zuraffa:\n'
    '    path: ${zuraffaRoot.path}\n';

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

const _route = RouteSpec(
  className: 'ProductDetailView',
  path: '/products/:id',
  pathParameters: {'id': 'String'},
  queryParameters: {'tab': 'int'},
  guards: ['AuthGuard'],
);

/// The combined compilation unit: every pure-Dart emitter's real output plus
/// the feature-specific stubs the generator does not emit.
String _fixtureSource() {
  final parts = <String>[
    StatePlugin().emitDomainState(_feature),
    StatePlugin().emitUiState(_feature),
    ControllerPlugin().emitController(_feature),
    ViewPlugin().emitView(_feature),
    RoutePlugin().emitRouteParams(_route),
    RoutePlugin().emitRoute(_route),
  ];

  final imports = <String>{};
  final body = <String>[];
  for (final part in parts) {
    for (final line in part.split('\n')) {
      if (line.startsWith('import ')) {
        imports.add(line);
      } else {
        body.add(line);
      }
    }
    body.add('');
  }

  return [...imports, '', ...body, _stubs].join('\n');
}

/// Minimal stand-ins for the symbols the generator expects the host app (or a
/// sibling generator) to provide. They carry no behaviour — just the shapes the
/// emitted code touches — so the analyzer can type-check the output.
const _stubs = r'''
// ===== Feature-specific stubs (not emitted by these plugins) =====
class Product {
  const Product();
  static const _Descriptor descriptor = _Descriptor();
}

class _Descriptor {
  const _Descriptor();
  Object principalKeyOf(Product product) => 'id';
}

class ProductDomainState extends ZfaFeatureState implements ZorphyStateBase {}

class ProductUiState implements ZorphyStateBase {
  ProductUiState copyWith({AsyncSlice<Product>? activeSlice}) => this;
  AsyncSlice<Product> get activeSlice =>
      AsyncSlice<Product>.ready(const Product());
  AsyncSlice<void> get submitSlice => AsyncSlice<void>.ready(null);
  ZorphyPatch<Product>? get editDraft => null;
}

class GetProductUseCase {
  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) async => Result<Product, AppFailure>.success(const Product());
}

class LoadProductIntent implements ZorphyIntentBase {
  const LoadProductIntent();
}

class AuthGuard extends ZuraffaRouteGuard {
  @override
  Future<bool> canActivate(ZuraffaRouteState state) async => true;
  @override
  String onRejected(ZuraffaRouteState state) => '/';
}
''';

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// A hosted `zuraffa` dependency resolves straight from its own
/// `package_config.json` entry. In the monorepo git checkout the generator
/// consumes, `zuraffa` is not a direct dependency — it is the parent of the
/// `zuraffa_core` checkout — so that layout is the fallback. When neither
/// resolves, the caller decides: the gate must hold in CI, never silently skip.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;

  String? rootUriFor(String name) {
    for (final entry in packages) {
      if (entry is Map && entry['name'] == name) {
        return entry['rootUri'] as String?;
      }
    }
    return null;
  }

  Directory? asDirectory(String? uri) {
    if (uri == null) return null;
    var path = uri;
    if (path.startsWith('file://')) {
      path = path.substring('file://'.length);
    }
    final dir = Directory(path);
    return dir.existsSync() ? dir : null;
  }

  // A hosted `zuraffa` dependency: its own package_config entry.
  final direct = asDirectory(rootUriFor('zuraffa'));
  if (direct != null && _isZuraffaPackage(direct)) return direct;

  // The monorepo git checkout: `zuraffa` is the parent of `zuraffa_core`. The
  // parent must actually BE the package — a hosted `zuraffa_core` has a parent
  // too (the pub cache directory), which exists but is no package at all, and
  // a `path:` dependency on it fails `dart pub get` with a confusing
  // "No pubspec.yaml found for package zuraffa".
  final coreRoot = asDirectory(rootUriFor('zuraffa_core'));
  if (coreRoot != null && _isZuraffaPackage(coreRoot.parent)) {
    return coreRoot.parent;
  }
  return null;
}

/// Whether [dir] is the `zuraffa` package itself — a `pubspec.yaml` declaring
/// `name: zuraffa`. Existence of the directory is not enough.
bool _isZuraffaPackage(Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  if (!pubspec.existsSync()) return false;
  return pubspec.readAsStringSync().contains(
    RegExp(r'^name:\s*zuraffa\s*$', multiLine: true),
  );
}
