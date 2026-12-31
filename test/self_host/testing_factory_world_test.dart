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
        final temp = await Directory.systemTemp.createTemp('fg_world_2188_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });

        File('${temp.path}/pubspec.yaml').writeAsStringSync('''
name: fg_world_guard
description: Executes the emitted world differential gate (issue 2188).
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
              'the emitted gate fails its behavioral driver — it must carry '
              'the three live v8 worlds, reject a Hive key, preserve '
              'ZfaDiffOutcome.passed in isParity, and compare checkpoints '
              'and outbox cursors in runDurable:\n'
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
/// not either. Beyond that, `run` must preserve the whole `ZfaDiffOutcome`
/// (so a uniform crash or a throw-vs-return pair is not parity) and
/// `runDurable` must compare checkpoints and outbox cursors, and refuse
/// asymmetric world keys. Exits non-zero on the first class of failure so
/// the emitter test goes red on the unfixed tree and green only once the
/// outcome preservation and the durable comparison land.
const _driverSource = r'''
import 'dart:io';

import 'package:fg_world_guard/src/testing/world_differential_gate.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/testing.dart';

int _failures = 0;

void _check(String label, bool ok) {
  if (ok) {
    print('PASS $label');
  } else {
    print('FAIL $label');
    _failures++;
  }
}

/// The object every world throws when it must fail uniformly, so a uniform
/// crash and a throw-vs-return pair are distinguishable from a payload
/// mismatch by identity.
final Object _sentinel = StateError('uniform crash');

ZfaTaskRecord _task() => ZfaTaskRecord(
      taskId: 't1',
      taskName: 'n',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const <String, Object?>{},
      ownerId: 'owner',
      leaseExpiresAtMillis: 4102444800000,
    );

ZfaTaskCheckpoint _checkpoint() => ZfaTaskCheckpoint(
      taskId: 't1',
      taskName: 'n',
      taskVersion: 1,
      phaseName: 'p',
      phaseIndex: 0,
      status: ZfaCheckpointStatus.committed,
      wireInput: const <String, Object?>{},
    );

/// Two worlds carrying the same incomplete task; optional divergences the
/// gate must NOT ignore: an extra checkpoint on A, a different cursor on A,
/// or an outbox binding for a world the task map does not carry.
Future<({Map<String, ZfaTaskStorage> tasks, Map<String, ZfaOutboxStorage> outboxes})>
    _pair({
      bool checkpointOnA = false,
      String? cursorOnA,
      Set<String> extraOutbox = const <String>{},
    }) async {
  final tasks = <String, ZfaTaskStorage>{
    'InMemory': InMemoryTaskStorage(),
    'SQLite': InMemoryTaskStorage(),
  };
  final outboxes = <String, ZfaOutboxStorage>{
    'InMemory': InMemoryOutboxStorage(),
    'SQLite': InMemoryOutboxStorage(),
  };
  for (final storage in tasks.values) {
    await storage.upsertTask(_task());
  }
  if (checkpointOnA) {
    await tasks['InMemory']!.saveCheckpoint(_checkpoint(), ownerId: 'owner');
  }
  if (cursorOnA != null) {
    await outboxes['InMemory']!.saveCursor(cursorOnA);
  }
  for (final key in extraOutbox) {
    outboxes[key] = InMemoryOutboxStorage();
  }
  return (tasks: tasks, outboxes: outboxes);
}

Future<void> _main() async {
  final gate = const WorldDifferentialGate();

  _check(
    'worlds is exactly the three live v8 backends',
    WorldDifferentialGate.worlds.join(',') == 'InMemory,SQLite,FileWal',
  );
  _check(
    'worlds does not carry the retired Hive world',
    !WorldDifferentialGate.worlds.contains('Hive'),
  );

  // --- run/isParity: the outcome (passed) must survive, not just payload ---
  final uniformThrowing = gate.run(<String, Object? Function()>{
    'InMemory': () => throw _sentinel,
    'SQLite': () => throw _sentinel,
    'FileWal': () => throw _sentinel,
  });
  _check(
    'run preserves the ZfaDiffOutcome, not only its payload',
    uniformThrowing['InMemory'] is ZfaDiffOutcome &&
        (uniformThrowing['InMemory'] as ZfaDiffOutcome).passed == false,
  );
  _check(
    'isParity false when every world throws the same sentinel',
    !gate.isParity(uniformThrowing),
  );

  final throwVsReturn = gate.run(<String, Object? Function()>{
    'InMemory': () => throw _sentinel,
    'SQLite': () => _sentinel,
    'FileWal': () => _sentinel,
  });
  _check(
    'isParity false when a world throws and the others return the same object',
    !gate.isParity(throwVsReturn),
  );

  _check(
    'isParity true for identical successful outcomes',
    gate.isParity(gate.run(<String, Object? Function()>{
      'InMemory': () => <String, Object?>{'a': 1},
      'SQLite': () => <String, Object?>{'a': 1},
      'FileWal': () => <String, Object?>{'a': 1},
    })),
  );

  _check(
    'isParity false for a four-key map carrying Hive',
    !gate.isParity(<String, ZfaDiffOutcome>{
      'InMemory': ZfaDiffOutcome.of(() => <String, Object?>{'a': 1}),
      'SQLite': ZfaDiffOutcome.of(() => <String, Object?>{'a': 1}),
      'FileWal': ZfaDiffOutcome.of(() => <String, Object?>{'a': 1}),
      'Hive': ZfaDiffOutcome.of(() => <String, Object?>{'a': 1}),
    }),
  );

  // --- runDurable: checkpoints, cursors and symmetric world keys ---
  final clean = await _pair();
  _check(
    'runDurable true for identical durable state',
    await gate.runDurable(
      tasks: clean.tasks,
      outboxes: clean.outboxes,
      program: (String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox) async {},
    ),
  );

  final divergedCheckpoint = await _pair(checkpointOnA: true);
  _check(
    'runDurable false when checkpoints differ',
    !await gate.runDurable(
      tasks: divergedCheckpoint.tasks,
      outboxes: divergedCheckpoint.outboxes,
      program: (String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox) async {},
    ),
  );

  final divergedCursor = await _pair(cursorOnA: 'cursor-A');
  _check(
    'runDurable false when outbox cursors differ',
    !await gate.runDurable(
      tasks: divergedCursor.tasks,
      outboxes: divergedCursor.outboxes,
      program: (String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox) async {},
    ),
  );

  final extraOutbox = await _pair(extraOutbox: {'Extra'});
  _check(
    'runDurable false when outboxes carries a world key tasks does not',
    !await gate.runDurable(
      tasks: extraOutbox.tasks,
      outboxes: extraOutbox.outboxes,
      program: (String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox) async {},
    ),
  );

  _check(
    'runDurable false when a world lacks its outbox binding',
    !await gate.runDurable(
      tasks: <String, ZfaTaskStorage>{
        'InMemory': InMemoryTaskStorage(),
        'SQLite': InMemoryTaskStorage(),
      },
      outboxes: <String, ZfaOutboxStorage>{
        'InMemory': InMemoryOutboxStorage(),
      },
      program: (String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox) async {},
    ),
  );

  if (_failures > 0) {
    print('$_failures FAILURE(S)');
    exit(1);
  }
  print('ALL PASS');
}

void main() => _main();
''';
