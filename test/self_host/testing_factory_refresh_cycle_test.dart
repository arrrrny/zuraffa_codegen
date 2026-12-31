import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import '../support/zuraffa_core_gate.dart';
import 'testing_factory_support.dart';

void main() {
  group('TestingFactory refresh-cycle part', () {
    test('emits the refresh-cycle proof harness and scenario', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final proof = ops.singleWhere(
        (o) => o.path.endsWith('refresh_cycle_proof.dart'),
      );

      expect(proof.content, contains('class RefreshCycleProof'));
      expect(proof.content, contains('fetchCounts'));
      expect(proof.content, contains('RefreshCycleScenario'));
    });

    test(
      'the emitted runCycle records the fire instant, before onRefresh completes',
      () async {
        final coreRoot = zuraffaCorePackageRoot();
        final annotationRoot = resolvedPackageRoot('zorphy_annotation');
        if (coreRoot == null || annotationRoot == null) {
          markTestSkipped(
            'zuraffa_core/zorphy_annotation not resolvable from '
            'package_config.json — the behavioral gate needs the resolved '
            'kernel pair',
          );
          return;
        }

        final ops = const TestingFactory().emit(
          spec: testingSpec(),
          coreVersion: '8.0.0-dev.34',
        );
        final proof = ops.singleWhere(
          (o) => o.path.endsWith('refresh_cycle_proof.dart'),
        );

        // Execute the emitter's actual output in a throwaway package pinned to
        // the resolved kernel pair, exactly as the compiles-clean gate does.
        final temp = await Directory.systemTemp.createTemp('fg_rc_2188_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });

        File('${temp.path}/pubspec.yaml').writeAsStringSync('''
name: fg_rc_guard
description: Executes the emitted refresh-cycle proof (issue 2188).
environment:
  sdk: ^3.0.0
dependencies:
  zuraffa_core: ^8.0.0-dev.0
  zorphy_annotation: ^2.0.0
dependency_overrides:
  zuraffa_core:
    path: ${coreRoot.path}
  zorphy_annotation:
    path: ${annotationRoot.path}
''');
        File('${temp.path}/lib/src/testing/refresh_cycle_proof.dart')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(proof.content!);
        File('${temp.path}/tool/driver.dart')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(_driverSource);

        final get = await Process.run(Platform.resolvedExecutable, [
          'pub',
          'get',
        ], workingDirectory: temp.path);
        expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

        final run = await Process.run(Platform.resolvedExecutable, [
          'run',
          'tool/driver.dart',
        ], workingDirectory: temp.path);
        expect(
          run.exitCode,
          0,
          reason:
              'the emitted refresh-cycle proof fails its driver — runCycle '
              'must record the instant it fired at, before onRefresh completes:\n'
              '${run.stdout}\n${run.stderr}',
        );
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}

/// Runs the EMITTED `RefreshCycleProof` against the real boundary: when
/// [onRefresh] itself advances the virtual clock (the refresh takes virtual
/// time), the recorded fire instant must be the instant the cycle fired —
/// before [onRefresh] completed — not the completion instant. The negative
/// control proves the unchanged no-op path still fires every interval.
/// Exits non-zero on the first failure so the emitter test goes red on the
/// unfixed tree and green only once `runCycle` captures the fire time.
const _driverSource = r'''
import 'dart:io';

import 'package:fg_rc_guard/src/testing/refresh_cycle_proof.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

int _failures = 0;

void _check(String label, bool ok) {
  if (ok) {
    print('PASS $label');
  } else {
    print('FAIL $label');
    _failures++;
  }
}

Future<void> _main() async {
  // The defect: runCycle records the instant AFTER onRefresh completes. When
  // the refresh itself advances the virtual clock, the recorded fire time is
  // the completion time, not the fire time. The callback receives the clock
  // as the ZfaClock interface; it advances the same virtual instance the
  // proof holds, so the proof's own clock moves with it.
  final virtual = ZfaVirtualClock(0);
  final proof = RefreshCycleProof(
    clock: virtual,
    interval: const Duration(milliseconds: 100),
  );
  final start = virtual.nowMillis;
  await proof.run(3, (ZfaClock c) async {
    await Future<void>.delayed(Duration.zero);
    virtual.advance(const Duration(milliseconds: 50));
  });
  _check(
    'firedAt records the fire instant, not the completion instant',
    proof.firedAtMillis.join(',') ==
        [start + 100, start + 200, start + 300].join(','),
  );

  // Negative control: a no-op refresh leaves the fire instants at the
  // interval boundaries — the unchanged normal path.
  final quietVirtual = ZfaVirtualClock(0);
  final quiet = RefreshCycleProof(
    clock: quietVirtual,
    interval: const Duration(milliseconds: 100),
  );
  final quietStart = quietVirtual.nowMillis;
  await quiet.run(3, (ZfaClock c) async {});
  _check(
    'negative control: no-op onRefresh still fires every interval',
    quiet.firedAtMillis.join(',') ==
        [quietStart + 100, quietStart + 200, quietStart + 300].join(','),
  );

  if (_failures > 0) {
    print('$_failures FAILURE(S)');
    exit(1);
  }
  print('ALL PASS');
}

void main() => _main();
''';