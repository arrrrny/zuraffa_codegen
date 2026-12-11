import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';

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

  test('the emitted app analyzes clean and its smoke test passes', () {
    const manifest = AppManifest(
      name: 'zcg_app_compiles',
      persistence: StorePersistence.inMemory,
      capabilities: ['session'],
      syncTransport: 'none',
      cachePolicy: 'none',
      tasks: [],
      routes: [AppRouteSpec(name: 'Home', path: '/')],
      plugins: [],
    );

    for (final operation
        in const AppCompositionFactory().emit(manifest).operations) {
      final target = File(p.join(project.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content!);
    }

    // Resolve the emitted `zuraffa` / `zuraffa_core` constraints against the
    // line this generator resolved, never the registry: a release commit bumps
    // the package version before the line is hosted, and this gate must still
    // measure the emitted code (issue #405).
    final roots = resolvedLayerLineRoots();
    if (roots == null) {
      fail(
        'zuraffa / zuraffa_core not resolvable from package_config.json — the '
        'compiles-clean gate must actually run, not skip',
      );
    }
    overrideLayerLine(
      project,
      zuraffaRoot: roots.zuraffa,
      zuraffaCoreRoot: roots.zuraffaCore,
    );

    _expectClean(project);
  });
}

/// Runs the emitted package's gates in order: resolve, analyze, smoke test.
///
/// The first failure is reported with the command's own output, so a broken
/// emission names the emitted file and line instead of a bare exit code.
void _expectClean(Directory project) {
  final environment = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };

  void expectStep(List<String> step, {required String why}) {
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

  expectStep(['pub', 'get'], why: 'the emitted pubspec does not resolve');
  expectStep([
    'analyze',
    '--fatal-infos',
  ], why: 'the emitted app does not compile against the real v8 packages');
  expectStep([
    'test',
    '-j',
    '2',
    'test/app_smoke_test.dart',
  ], why: 'the emitted app boots but its smoke test does not pass');
}
