/// Pairs with `lib/src/self_host/capability_session_store_members.dart`.
library;

import 'dart:async';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_session_store_members.dart';

import '../core/builder/factories/locked_zorphy_annotation.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

/// Builds the real emitted `PersistedSessionProvider` into a throwaway package
/// once, so the behavioral drivers below run the ACTUAL generated code (not a
/// copy of the templates). Mirrors the harness of
/// `capability_persisted_session_proof_test.dart`.
class _EmittedFixture {
  _EmittedFixture(this.dir, this.env);

  final Directory dir;
  final Map<String, String> env;

  /// Runs [script] with an optional first argument (the scenario name) and
  /// returns the process result.
  Future<ProcessResult> runDriver(String script, [String? scenario]) {
    final args = <String>[Platform.resolvedExecutable, 'run', 'bin/$script'];
    if (scenario != null) args.add(scenario);
    return Process.run(
      args[0],
      args.sublist(1),
      workingDirectory: dir.path,
      environment: env,
    );
  }

  static Future<_EmittedFixture> build() async {
    final dir = await Directory.systemTemp.createTemp('zcg_l3_s2145_');
    for (final op in const CapabilityFactory().emit(
      coreVersion: '8.0.0-dev.5',
      providers: const <CapabilityProvider>[
        CapabilityProvider.persistedSession,
      ],
    )) {
      final file = File('${dir.path}/${op.path}');
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }
    File('${dir.path}/pubspec.yaml').writeAsStringSync(
      'name: l3_s2145\n'
      'environment:\n'
      '  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zuraffa_core: ^8.0.0-dev.5\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n',
    );
    await Directory('${dir.path}/bin').create(recursive: true);
    File('${dir.path}/bin/driver.dart').writeAsStringSync(_driver);
    final pubCache = Platform.environment['PUB_CACHE'];
    final env = {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    };
    final get = await Process.run(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: dir.path,
      environment: env,
    );
    if (get.exitCode != 0) {
      await dir.delete(recursive: true);
      fail('dart pub get failed for the emitted fixture:\n${get.stderr}');
    }
    return _EmittedFixture(dir, env);
  }

  Future<void> dispose() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}

/// The driver the behavioral tests run against the EMITTED provider. A
/// `KeyValueStore` whose reads and writes are released by hand makes the
/// orderings that used to race observable. Each scenario prints a marker and
/// throws with the failing reason on the first violation.
const String _driver = r'''
import 'dart:async';
import 'dart:io';

import 'package:l3_s2145/src/data/providers/persisted_session_provider.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

Future<void> _turn() => Future<void>.delayed(Duration.zero);

Never _fail(String message) => throw StateError('DRIVER_FAILED: $message');
void _check(bool condition, String message) {
  if (!condition) _fail(message);
}

final class _Write {
  _Write(this.key, this.value);
  final String key;
  final Object? value;
  final Completer<Result<void, AppFailure>> completer = Completer();
}

/// A store whose writes and reads are released by hand, so a test decides
/// exactly when a durable mutation lands.
final class _ControlledStore implements KeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};
  final List<_Write> writes = <_Write>[];
  bool rejectNextWrite = false;
  int gateReads = 0;
  final List<Completer<Result<Object?, AppFailure>>> readGates = [];

  @override
  Future<Result<void, AppFailure>> write(String key, Object? value) {
    if (rejectNextWrite) {
      rejectNextWrite = false;
      return Future<Result<void, AppFailure>>.value(Result<void, AppFailure>.err(
          AppFailure.storage(message: 'rejected', code: 'driver.rejected')));
    }
    final write = _Write(key, value);
    writes.add(write);
    return write.completer.future;
  }

  void completeWrite(int index) {
    final write = writes[index];
    values[write.key] = write.value;
    write.completer.complete(const Result<void, AppFailure>.ok(null));
  }

  /// Completes the write at [index] with a rejection, the way a store that
  /// refuses the value would — the tombstone path records it as failed.
  void completeWriteAsError(int index) {
    final write = writes[index];
    write.completer.complete(Result<void, AppFailure>.err(
        AppFailure.storage(message: 'rejected', code: 'driver.rejected')));
  }

  /// Completes every pending durable write (in order) with success.
  Future<void> drainWrites() async {
    for (var i = 0; i < writes.length; i++) {
      completeWrite(i);
      await _turn();
    }
  }

  @override
  Future<Result<Object?, AppFailure>> read(String key) {
    if (gateReads > 0) {
      gateReads--;
      final gate = Completer<Result<Object?, AppFailure>>();
      readGates.add(gate);
      return gate.future;
    }
    return Future<Result<Object?, AppFailure>>.value(
        Result<Object?, AppFailure>.ok(values[key]));
  }

  void releaseRead(int index, Object? value) {
    readGates[index].complete(Result<Object?, AppFailure>.ok(value));
  }

  @override
  ZfaSignal<Object?> watch(String key) => ZfaSignal<Object?>(this, values[key]);
}

Set<String> _failedTombstones(PersistedSessionProvider session) =>
    (session as dynamic).failedTombstones as Set<String>;

/// Waits until the provider's serialized queue has drained after every
/// pending write has been released, so no queued mutation is still running.
Future<void> _settle(PersistedSessionProvider session) async {
  for (var i = 0; i < 500; i++) {
    dynamic queue;
    try {
      queue = (session as dynamic).settled;
    } on NoSuchMethodError {
      return;
    }
    if (queue is Future<void>) {
      try {
        await queue;
        return;
      } catch (_) {
        return; // the chain records rejections instead of propagating them
      }
    }
    await _turn();
  }
}

/// Defect 1: a hydrate suspended on a read across a synchronous clear() must
/// not write the stale token back into the snapshot. Pre-fix it does.
Future<void> scenarioResurrection() async {
  final store = _ControlledStore()..values['token'] = 'seed'..gateReads = 1;
  final session =
      PersistedSessionProvider(<String, Object?>{'token': 'seed'}, store: store);
  final hydrating = session.hydrate();
  await _turn(); // _hydrate starts and suspends on the gated read
  _check(store.readGates.length == 1, 'hydrate did not suspend on a read');
  session.clear(); // synchronous: snapshot cleared, generation++ 
  _check(session.read('token') == null,
      'clear() did not empty the snapshot synchronously');
  store.releaseRead(0, 'seed'); // the stale read resolves with the old value
  await hydrating;
  await _turn();
  _check(
    session.read('token') == null,
    'RESURRECTION: clear() was undone by a hydrate suspended across it '
        '(snapshot holds "${session.read('token')}")',
  );
  await store.drainWrites();
  await _settle(session);
  print('RESURRECTION_OK');
}

/// Defect 2: a successful _persist must prune a key's stale failed tombstone.
/// Pre-fix the tombstone survives the successful write.
Future<void> scenarioTombstonePrune() async {
  final store = _ControlledStore()..values['token'] = 'seed';
  final session =
      PersistedSessionProvider(<String, Object?>{'token': 'seed'}, store: store);
  // clear() tombstones every key; make that tombstone fail so the key is
  // retained in _failedTombstones (mirrors the proof test's pending writes).
  session.clear();
  await _turn();
  _check(store.writes.isNotEmpty, 'clear() queued no tombstone');
  store.completeWriteAsError(store.writes.length - 1); // the tombstone is rejected
  await _settle(session);
  _check(_failedTombstones(session).contains('token'),
      'failed tombstone not retained (setup broken)');
  // A subsequent successful write for the same key must prune the tombstone.
  session.write('token', 'fresh');
  await _turn();
  _check(store.writes.isNotEmpty, 'the successful write queued no persist');
  store.completeWrite(store.writes.length - 1); // the fresh write succeeds
  await _settle(session);
  _check(session.read('token') == 'fresh',
      'the successful write did not publish to the snapshot');
  _check(
    !_failedTombstones(session).contains('token'),
    'TOMBSTONE_PRUNE: a successful _persist left the stale tombstone '
        'for token (tombs=${_failedTombstones(session)})',
  );
  print('TOMBSTONE_OK');
}

/// Negative controls: unaffected behavior must be identical after the fix.
Future<void> scenarioNegative() async {
  // (a) a plain hydrate (no clear) still repopulates a seeded key from the store.
  final readStore = _ControlledStore()..values['token'] = 'durable';
  final readSession =
      PersistedSessionProvider(<String, Object?>{'token': 'seed'}, store: readStore);
  await readSession.hydrate();
  _check(readSession.read('token') == 'durable',
      'negative: plain hydrate regressed (no clear)');

  // (b) a write superseded by clear() still does not publish.
  final store = _ControlledStore();
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  session.write('token', 'stale');
  await _turn(); // queued, not settled
  session.clear(); // bumps the generation, tombstones
  _check(session.read('token') == null, 'negative: clear() did not empty snapshot');
  await store.drainWrites();
  await _settle(session);
  _check(session.read('token') == null,
      'negative: supersede GUARD broken — a write superseded by clear() still published');

  // (c) the in-memory provider is unaffected.
  final local = PersistedSessionProvider(<String, Object?>{'k': 'v'});
  local.write('k2', 'v2');
  _check(local.read('k') == 'v' && local.read('k2') == 'v2',
      'negative: in-memory provider regressed');
  await local.dispose();
  print('NEGATIVE_OK');
}

Future<void> main(List<String> args) async {
  final scenario = args.isNotEmpty ? args.first : 'all';
  if (scenario == 'resurrection' || scenario == 'all') {
    await scenarioResurrection();
  }
  if (scenario == 'tombstone' || scenario == 'all') {
    await scenarioTombstonePrune();
  }
  if (scenario == 'negative' || scenario == 'all') {
    await scenarioNegative();
  }
  print('DRIVER_OK');
}
''';

void main() {
  group('CapabilitySessionStoreMembers', () {
    test('inMemorySession starts empty and carries the session methods', () {
      final source = emit((b) => b.configureInMemorySession());
      expect(source, contains('final Map<String, Object?> _tokens;'));
      expect(source, contains('_tokens = {}'));
      expect(source, contains('Object? read(String key)'));
      expect(source, contains('void write(String key, Object? value, )'));
      expect(source, contains('void clear()'));
    });

    test('persistedSession seeds copied tokens behind a durable store', () {
      final source = emit((b) => b.configurePersistedSession());
      expect(source, contains('Probe(Map<String, Object?> tokens'));
      expect(source, contains('KeyValueStore? store'));
      expect(source, contains('_tokens = <String, Object?>{...tokens}'));
      expect(source, contains('_store = store'));
      expect(source, contains('Object? read(String key)'));
      expect(source, contains('Future<void> hydrate() {'));
      expect(source, contains('Future<void> _persist('));
      expect(source, contains('Future<void> _clearStore('));
      // One serialized chain orders write, clear and hydrate; a clear folds
      // in pending writes and retained tombstones; rejections are recorded.
      expect(source, contains('Future<void> _queue = Future<void>.value();'));
      expect(source, contains('Future<void> _enqueue('));
      expect(source, contains('final Map<String, int> _pendingWrites'));
      expect(source, contains('..._pendingWrites.keys,'));
      expect(source, contains('..._failedTombstones,'));
      expect(source, contains('AppFailure? takeFailure()'));
      expect(source, contains('Future<void> get settled'));
      // Lifecycle + diagnostics: the queue can be drained once, and the
      // retained tombstones are inspectable without being mutable.
      expect(source, contains('Future<void>? _disposal'));
      expect(source, contains('bool _disposed = false;'));
      expect(source, contains('_disposed = true;'));
      expect(source, contains('if (_disposed) {'));
      expect(source, contains('Set<String> get failedTombstones'));
      expect(
        source,
        contains('return Set<String>.unmodifiable(_failedTombstones);'),
      );
      expect(source, contains('Future<void> dispose()'));
      expect(source, contains('return _disposal ??= _drain();'));
      expect(source, contains('Future<void> _drain() async'));
      expect(source, contains('await _queue;'));
    });

    test('persistedSession _hydrate aborts when a clear() superseded it', () {
      // Contract for the generation guard: the emitted _hydrate must take the
      // generation captured at hydrate() time and abort (without touching the
      // snapshot) once _disposed or a newer generation is observed. Pre-fix
      // the emitted _hydrate has no such guard.
      final source = emit((b) => b.configurePersistedSession());
      expect(
        source,
        contains('if (_disposed || generation != _generation)'),
        reason: '_hydrate must abort the loop when disposed or superseded',
      );
      expect(source, contains('_hydrate(store, generation)'));
      expect(source, contains('final generation = _generation;'));
    });
  });

  group('issue #2145 behavioral (real emitted code)', () {
    late _EmittedFixture fixture;

    setUpAll(() async {
      fixture = await _EmittedFixture.build();
    });
    tearDownAll(() async {
      await fixture.dispose();
    });

    test(
      'a hydrate suspended across clear() cannot resurrect the token',
      () async {
        final result = await fixture.runDriver('driver.dart', 'resurrection');
        expect(
          result.exitCode,
          0,
          reason:
              'resurrection repro failed:\n${result.stdout}\n${result.stderr}',
        );
        expect(result.stdout, contains('RESURRECTION_OK'));
      },
    );

    test('a successful _persist prunes a stale failed tombstone', () async {
      final result = await fixture.runDriver('driver.dart', 'tombstone');
      expect(
        result.exitCode,
        0,
        reason:
            'tombstone-prune repro failed:\n${result.stdout}\n${result.stderr}',
      );
      expect(result.stdout, contains('TOMBSTONE_OK'));
    });

    test('unaffected behavior still holds (negative controls)', () async {
      final result = await fixture.runDriver('driver.dart', 'negative');
      expect(
        result.exitCode,
        0,
        reason: 'negative controls failed:\n${result.stdout}\n${result.stderr}',
      );
      expect(result.stdout, contains('NEGATIVE_OK'));
    });
  });
}
