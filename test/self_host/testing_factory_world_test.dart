import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import '../support/zuraffa_core_gate.dart';
import 'testing_factory_support.dart';

void main() {
  group('TestingFactory world part', () {
    test('emits the world differential gate', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final gate = ops.singleWhere(
        (o) => o.path.endsWith('world_differential_gate.dart'),
      );

      expect(gate.content, contains('class WorldDifferentialGate'));
      expect(gate.content, contains('isParity'));
    });

    test(
      'the emitted gate runs the three live v8 worlds and refuses a Hive key',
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
        final gate = ops.singleWhere(
          (o) => o.path.endsWith('world_differential_gate.dart'),
        );

        // Execute the emitter's actual output — not a copy of its logic — in
        // a throwaway package pinned to the resolved kernel pair, exactly as
        // the compiles-clean gate does (arrrrny/zuraffa_codegen#99).
        final temp = await Directory.systemTemp.createTemp('fg_world_2131_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });

        File('${temp.path}/pubspec.yaml').writeAsStringSync('''
name: fg_world_guard
description: Executes the emitted world differential gate (issue 2131).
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
        File('${temp.path}/lib/src/testing/world_differential_gate.dart')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(gate.content!);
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
              'the emitted gate fails its behavioral driver — it must '
              'carry the three live v8 worlds and reject a Hive key:\n'
              '${run.stdout}\n${run.stderr}',
        );
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}

/// Runs the EMITTED `WorldDifferentialGate` against the real boundaries:
/// the three live v8 worlds must report parity, a map carrying the retired
/// Hive key must not (length/key-set mismatch), and divergent payloads must
/// not either. Exits non-zero on the first class of failure so the emitter
/// test goes red on the unfixed tree and green only once `worlds` drops Hive.
const _driverSource = r'''
import 'dart:io';

import 'package:fg_world_guard/src/testing/world_differential_gate.dart';

int _failures = 0;

void _check(String label, bool ok) {
  if (ok) {
    print('PASS $label');
  } else {
    print('FAIL $label');
    _failures++;
  }
}

Map<String, Object?> _identicalThree() => {
      'InMemory': <String, Object?>{'a': 1},
      'SQLite': <String, Object?>{'a': 1},
      'FileWal': <String, Object?>{'a': 1},
    };

void main() {
  final gate = const WorldDifferentialGate();

  _check(
    'worlds is exactly the three live v8 backends',
    WorldDifferentialGate.worlds.join(',') == 'InMemory,SQLite,FileWal',
  );
  _check(
    'worlds does not carry the retired Hive world',
    !WorldDifferentialGate.worlds.contains('Hive'),
  );

  _check(
    'isParity true for identical outcomes across the three worlds',
    gate.isParity(_identicalThree()),
  );

  _check(
    'isParity false for a four-key map carrying Hive',
    !gate.isParity({..._identicalThree(), 'Hive': <String, Object?>{'a': 1}}),
  );

  _check(
    'isParity false when the three payloads diverge',
    !gate.isParity({
      'InMemory': <String, Object?>{'a': 1},
      'SQLite': <String, Object?>{'a': 2},
      'FileWal': <String, Object?>{'a': 1},
    }),
  );

  if (_failures > 0) {
    print('$_failures FAILURE(S)');
    exit(1);
  }
  print('ALL PASS');
}
''';
