import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';

import '../core/builder/factories/locked_zorphy_annotation.dart';

/// The behavioural gate for the emitted `PersistedSessionProvider`
/// (issue #822): the store mutations are serialized through one queue, a
/// clear covers writes that were still pending, and a rejected mutation is
/// retained and reported instead of dropped.
///
/// The golden tests pin the source text; this one runs it. A `KeyValueStore`
/// whose writes are released by hand makes the orderings that used to race
/// observable: on the unfixed emitter the second write reaches the store
/// before the first settles, a clear misses the pending write, and the failed
/// tombstone vanishes with the snapshot.
void main() {
  test('persisted session proof: mutations are ordered, clear covers pending '
      'writes, and rejections are retained', () async {
    final temp = await Directory.systemTemp.createTemp('zcg_l3_session_proof_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    for (final op in const CapabilityFactory().emit(
      coreVersion: '8.0.0-dev.5',
      providers: const <CapabilityProvider>[
        CapabilityProvider.persistedSession,
      ],
    )) {
      final file = File('${temp.path}/${op.path}');
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: l3_session_proof\n'
      'environment:\n'
      '  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zuraffa_core: ^8.0.0-dev.5\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n',
    );
    final proof = File('${temp.path}/bin/proof.dart');
    await proof.parent.create(recursive: true);
    await proof.writeAsString(_sessionProofScript);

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

    final run = await Process.run(
      Platform.resolvedExecutable,
      ['run', 'bin/proof.dart'],
      workingDirectory: temp.path,
      environment: env,
    );
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted persisted session broke its proof:\n'
          '${run.stdout}\n${run.stderr}',
    );
    expect(run.stdout, contains('SESSION_PROOF_OK'));
  });
}

/// The proof harness the persisted-session gate runs against the EMITTED
/// provider. `_ControlledStore` hands every write a completer, so the proof
/// decides exactly when a durable mutation lands and can make two of them
/// overlap whenever the provider allows it.
const String _sessionProofScript = r'''
import 'dart:async';

import 'package:l3_session_proof/src/data/providers/persisted_session_provider.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// One store write the proof releases by hand.
final class _Write {
  _Write(this.key, this.value);

  final String key;
  final Object? value;
  final Completer<Result<void, AppFailure>> completer =
      Completer<Result<void, AppFailure>>();
}

final class _ControlledStore implements KeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};
  final List<_Write> writes = <_Write>[];
  bool rejectNextWrite = false;
  Object? throwNextWrite;

  @override
  Future<Result<void, AppFailure>> write(String key, Object? value) {
    final thrown = throwNextWrite;
    if (thrown != null) {
      throwNextWrite = null;
      throw thrown;
    }
    if (rejectNextWrite) {
      rejectNextWrite = false;
      return Future<Result<void, AppFailure>>.value(
        Result<void, AppFailure>.err(
          AppFailure.storage(
            message: 'rejected by the proof store',
            code: 'proof.rejected',
          ),
        ),
      );
    }
    final write = _Write(key, value);
    writes.add(write);
    return write.completer.future;
  }

  void complete(int index) {
    final write = writes[index];
    values[write.key] = write.value;
    write.completer.complete(const Result<void, AppFailure>.ok(null));
  }

  @override
  Future<Result<Object?, AppFailure>> read(String key) async {
    return Result<Object?, AppFailure>.ok(values[key]);
  }

  @override
  ZfaSignal<Object?> watch(String key) => ZfaSignal<Object?>(this, values[key]);
}

Future<void> _turn() => Future<void>.delayed(Duration.zero);

Never _fail(String message) {
  throw StateError('SESSION_PROOF_FAILED: $message');
}

void _check(bool condition, String message) {
  if (!condition) _fail(message);
}

AppFailure? _takeFailure(PersistedSessionProvider session) {
  try {
    return (session as dynamic).takeFailure() as AppFailure?;
  } on NoSuchMethodError {
    _fail('a rejected store mutation has no error channel '
        '(takeFailure is missing)');
  }
}

Future<void> _settled(PersistedSessionProvider session) async {
  dynamic queue;
  try {
    queue = (session as dynamic).settled;
  } on NoSuchMethodError {
    _fail('the store mutation queue has no completion path '
        '(settled is missing)');
  }
  await (queue as Future<void>);
}

Future<void> _dispose(PersistedSessionProvider session) {
  try {
    return (session as dynamic).dispose() as Future<void>;
  } on NoSuchMethodError {
    _fail('the provider has no dispose() lifecycle hook');
  }
}

Set<String> _failedTombstones(PersistedSessionProvider session) {
  try {
    return (session as dynamic).failedTombstones as Set<String>;
  } on NoSuchMethodError {
    _fail('the provider does not expose its failed tombstones');
  }
}

/// Two writes of one key must settle in call order: the second never reaches
/// the store, or the snapshot, before the first has.
Future<void> _orderedWrites() async {
  final store = _ControlledStore();
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  session.write('token', 'first');
  session.write('token', 'second');
  await _turn();
  _check(
    store.writes.length == 1,
    'the second write reached the store before the first settled',
  );
  _check(
    session.read('token') == null,
    'the snapshot published a write that has not settled',
  );
  store.complete(0);
  await _turn();
  _check(
    store.writes.length == 2,
    'the queued write did not run after the first settled',
  );
  _check(
    session.read('token') == 'first',
    'the snapshot did not publish the first settled write',
  );
  store.complete(1);
  await _settled(session);
  _check(store.values['token'] == 'second', 'the store kept a stale value');
  _check(session.read('token') == 'second', 'the snapshot kept a stale value');
}

/// A write pending at clear() time is tombstoned too, and never resurfaces.
Future<void> _clearCoversPendingWrites() async {
  final store = _ControlledStore();
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  session.write('token', 'value');
  await _turn();
  session.clear();
  store.complete(0);
  await _turn();
  await _turn();
  _check(
    store.writes.length == 2 && store.writes[1].value == null,
    'clear() did not tombstone a write that was still pending',
  );
  store.complete(1);
  await _turn();
  _check(
    store.values['token'] == null,
    'a write pending at clear() survived it in the store',
  );
  _check(
    session.read('token') == null,
    'a write pending at clear() survived it in the snapshot',
  );
}

/// A write issued after clear() must land after the tombstones, never before.
Future<void> _clearThenWriteKeepsTheNewerWrite() async {
  final store = _ControlledStore();
  final session = PersistedSessionProvider(
    <String, Object?>{'token': 'seed'},
    store: store,
  );
  session.clear();
  session.write('token', 'fresh');
  await _turn();
  _check(
    store.writes.length == 1 && store.writes[0].value == null,
    'the clear did not tombstone the snapshot key before the new write',
  );
  store.complete(0);
  await _turn();
  _check(
    store.writes.length == 2 && store.writes[1].value == 'fresh',
    'the write issued after clear() did not run after its tombstone',
  );
  store.complete(1);
  await _turn();
  _check(
    store.values['token'] == 'fresh',
    'the tombstone deleted a newer durable write',
  );
  _check(
    session.read('token') == 'fresh',
    'the snapshot lost the write issued after clear()',
  );
}

/// A rejected tombstone outlives the snapshot it came from, so a later clear
/// retries it, and the rejection is reported.
Future<void> _failedTombstoneIsRetried() async {
  final store = _ControlledStore()..values['token'] = 'seed';
  final session = PersistedSessionProvider(
    <String, Object?>{'token': 'seed'},
    store: store,
  );
  store.rejectNextWrite = true;
  session.clear();
  await _turn();
  _check(
    session.read('token') == null,
    'clear() must drop the snapshot at once',
  );
  session.clear();
  await _turn();
  _check(
    store.writes.length == 1 && store.writes[0].key == 'token',
    'the failed tombstone was lost with the snapshot: a later clear did not '
        'retry it',
  );
  _check(
    _takeFailure(session) != null,
    'the rejected tombstone was not reported',
  );
  store.complete(0);
  await _turn();
  _check(
    store.values['token'] == null,
    'the retried tombstone did not retire the value',
  );
}

/// A rejected write must not untrack a later queued write of the same key:
/// clear() still tombstones it, so the cleared value cannot land afterwards.
Future<void> _rejectedWriteKeepsTheQueuedWriteTracked() async {
  final store = _ControlledStore()..rejectNextWrite = true;
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  session.write('token', 'first');
  session.write('token', 'second');
  await _turn();
  session.clear();
  await _turn();
  _check(
    store.writes.length == 1 && store.writes[0].value == 'second',
    'the queued write did not reach the store after the rejected one',
  );
  store.complete(0);
  await _turn();
  _check(
    store.writes.length == 2 && store.writes[1].value == null,
    'clear() missed a still-queued write: no tombstone was queued for it',
  );
  store.complete(1);
  await _settled(session);
  _check(
    store.values['token'] == null,
    'clear() missed a still-queued write: the store kept the cleared value',
  );
}

/// An exception thrown across the store seam is recorded, never left as an
/// unhandled async error.
Future<void> _storeExceptionIsRecorded() async {
  final store = _ControlledStore();
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  store.throwNextWrite = StateError('disk on fire');
  session.write('token', 'value');
  await _turn();
  _check(
    _takeFailure(session) != null,
    'an exception thrown by the store was dropped',
  );
  _check(
    session.read('token') == null,
    'a failed write must not publish to the snapshot',
  );
}

/// hydrate() is queued behind the mutations that preceded it, so it cannot
/// restore a value a clear already removed.
Future<void> _hydrateWaitsForTheQueue() async {
  final store = _ControlledStore()..values['token'] = 'durable';
  final session = PersistedSessionProvider(
    <String, Object?>{'token': 'seed'},
    store: store,
  );
  session.clear();
  final hydrated = session.hydrate();
  await _turn();
  _check(store.writes.length == 1, 'clear() queued one tombstone');
  store.complete(0);
  await hydrated;
  _check(
    session.read('token') == null,
    'hydrate() restored a value clear() had removed',
  );
}

/// dispose() drains what is already queued, is idempotent, and releases the
/// provider's references once the queue settles.
Future<void> _disposeDrainsTheQueue() async {
  final store = _ControlledStore();
  final session = PersistedSessionProvider(<String, Object?>{}, store: store);
  session.write('token', 'value');
  await _turn();
  var drained = false;
  final disposed = _dispose(session);
  disposed.then((_) => drained = true);
  await _turn();
  _check(!drained, 'dispose() completed before the queued write settled');
  store.complete(0);
  await disposed;
  _check(
    store.values['token'] == 'value',
    'dispose() dropped a queued durable write',
  );
  _check(
    session.read('token') == null,
    'dispose() kept the snapshot it was supposed to release',
  );
  await _dispose(session);
  _check(store.writes.length == 1, 'a second dispose() re-ran the queue');

  // dispose() is terminal: a mutation issued afterwards must neither reach the
  // store, extend the drained queue, nor repopulate the released snapshot.
  session.write('late', 'value');
  session.clear();
  await session.hydrate();
  await _turn();
  _check(
    store.writes.length == 1,
    'a mutation issued after dispose() reached the store',
  );
  _check(
    session.read('late') == null,
    'a write issued after dispose() repopulated the snapshot',
  );

  final local = PersistedSessionProvider(<String, Object?>{});
  await _dispose(local);
  local.write('late', 'value');
  _check(
    local.read('late') == null,
    'a write issued after dispose() repopulated a storeless provider',
  );
}

/// failedTombstones exposes the rejected tombstones as a read-only view.
Future<void> _failedTombstonesAreInspectable() async {
  final store = _ControlledStore()..values['token'] = 'seed';
  final session = PersistedSessionProvider(
    <String, Object?>{'token': 'seed'},
    store: store,
  );
  _check(
    _failedTombstones(session).isEmpty,
    'a fresh provider already reports a failed tombstone',
  );
  store.rejectNextWrite = true;
  session.clear();
  await _turn();
  _check(
    _failedTombstones(session).contains('token'),
    'a rejected tombstone is not inspectable',
  );
  var unmodifiable = false;
  try {
    _failedTombstones(session).add('intruder');
  } on UnsupportedError {
    unmodifiable = true;
  }
  _check(unmodifiable, 'failedTombstones hands out a mutable set');
  session.clear();
  await _turn();
  _check(
    !_failedTombstones(session).contains('token'),
    'a retried tombstone is still reported as failed',
  );
  store.complete(0);
  await _settled(session);
}

Future<void> main() async {
  await _orderedWrites();
  await _clearCoversPendingWrites();
  await _clearThenWriteKeepsTheNewerWrite();
  await _failedTombstoneIsRetried();
  await _rejectedWriteKeepsTheQueuedWriteTracked();
  await _storeExceptionIsRecorded();
  await _hydrateWaitsForTheQueue();
  await _disposeDrainsTheQueue();
  await _failedTombstonesAreInspectable();
  print('SESSION_PROOF_OK');
}
''';
