// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
part of 'durable_storage_factory.dart';

extension _DurableStorageContainerEmitters on DurableStorageFactory {
  Method _journalOrderedMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_journalOrdered'
      ..returns = refer('List<ZfaWalRecord>')
      ..body = Code(
        backend == DurableStorageBackend.sqlite
            ? r'''
// SQLite: the journal table is the store; order by the decoded sequence (the
// same order the JSONL map sort produces) and decode each row.
final rows = _db.select(
  'SELECT wire FROM durable_journal '
  "ORDER BY CAST(json_extract(wire, '\$.sequence') AS INTEGER)",
);
return List<ZfaWalRecord>.unmodifiable(
  rows
      .map((r) => ZfaWalRecord.fromWire(_decodeWire(r['wire']! as String)).getOrThrow())
      .toList(growable: false),
);'''
            : '''
final records = _journal.values.toList()
  ..sort((a, b) => a.sequence.compareTo(b.sequence));
return records;''',
      ),
  );

  Method _checkpointKeyMethod() => Method(
    (m) => m
      ..name = 'checkpointKey'
      ..returns = refer('String')
      ..static = true
      ..requiredParameters.addAll([
        _param('taskId', 'String'),
        _param('phaseIndex', 'int'),
      ])
      ..body = Code("return '\$taskId|\$phaseIndex';"),
  );

  // ---------------------------------------------------------------------------
  // Process-wide single-owner arbiter
  // ---------------------------------------------------------------------------

  /// The process-wide single-owner arbiter for [file]'s lock file.
  ///
  /// The OS record lock alone is not a single-owner fence. On POSIX it is an
  /// advisory `fcntl` lock: per-PROCESS, so every isolate of this process
  /// passes it, and closing ANY handle to the file drops it for the whole
  /// process. A bound loopback socket is exclusive even inside one process,
  /// is released by the OS when the process dies (no stale-lock cleanup), and
  /// its port is an identity every isolate can probe.
  ///
  /// The claim is a token file named `<lock>.owner.<port>` beside the
  /// persistent lock file: the lock file stays, so different processes still
  /// contend on the same inode. A token whose port no longer answers is a
  /// crashed holder's and is reclaimed by the exact name that was probed, so
  /// a live claimant can never be mistaken for a dead one.
  Method _acquireOwnerMethod(String className) => Method(
    (m) => m
      ..name = '_acquireOwner'
      ..static = true
      ..returns = refer('Future<ServerSocket>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(_param('file', 'File'))
      ..docs.addAll([
        '/// Claims the process-wide single-owner fence for [file] and',
        '/// returns the socket that holds it.',
        '///',
        '/// Refused with `storage.lock_held` when another isolate or',
        '/// process owns the store; the token of a crashed holder is',
        '/// reclaimed instead.',
      ])
      ..body = Code('''
final lockFile = File('\${file.path}.lock');
// The identity of the lock is the file, not the spelling of its path:
// File.absolute does not normalize, so './store.db' and 'store.db' would
// mint two different token prefixes. One canonical spelling keeps every
// claimant, probe and release on the same token.
final lockPath = lockFile.absolute.uri.normalizePath().toFilePath();
final tokenPrefix = '\$lockPath.owner.';
for (var attempt = 0; attempt < 8; attempt++) {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  // The owner must answer probes: a full backlog would refuse a connect and
  // make a live claim look dead. The answer carries the lock path, so a probe
  // can tell a claimant from an unrelated listener that reused the port of a
  // crashed holder: a bare connect proves a listener, not a claimant.
  socket.listen(
    (client) {
      try {
        client.write(lockPath);
      } on Object {
        // The probe is already gone: there is no answer left to send.
      }
      // Drain the inbound side before half-closing: in dart:io an
      // unsubscribed accepted Socket keeps the VM alive after the probe
      // disconnects and the ServerSocket closes.
      client.drain<void>().ignore();
      // A probe that destroys its socket early fails this close in the
      // background; ignoring that failure keeps it out of the zone as an
      // unhandled async error.
      client.close().ignore();
    },
    onError: (Object _) {
      // A broken accepted connection says nothing about this owner and is
      // never a reason to abort the claim.
    },
  );
  final token = File('\$tokenPrefix\${socket.port}');
  try {
    await token.create(exclusive: true);
  } on FileSystemException {
    // A leftover token already holds this exact port: take another one.
    await socket.close();
    continue;
  }
  var refused = false;
  Duration? retryAfter;
  var acquired = false;
  try {
    await for (final entity in File(lockPath).parent.list()) {
      if (entity is! File) {
        continue;
      }
      final path = entity.path;
      if (!path.startsWith(tokenPrefix)) {
        continue;
      }
      final port = int.tryParse(path.substring(tokenPrefix.length));
      if (port == null || port == socket.port) {
        continue;
      }
      if (!await _ownerAnswers(port, lockPath)) {
        try {
          await entity.delete();
        } on FileSystemException {
          // Another isolate reclaimed it first; the listing is the truth.
        }
        continue;
      }
      // A live rival. The OLDEST claim wins, so a simultaneous claim resolves
      // to exactly one owner; an equal timestamp is retried with a fresh
      // token instead of being decided in one pass.
      final FileStat rivalStat;
      try {
        rivalStat = await entity.stat();
      } on FileSystemException {
        // The rival token vanished between list() and stat(): it was
        // reclaimed, so it is no longer a rival.
        continue;
      }
      // A vanished path stats as notFound with an epoch timestamp, which
      // would sort as the OLDEST claim: skip it instead of letting a ghost
      // outrank a live claim.
      if (rivalStat.type == FileSystemEntityType.notFound) {
        continue;
      }
      final FileStat claimStat;
      try {
        claimStat = await token.stat();
      } on FileSystemException {
        // Our own token vanished: this claim was reclaimed, so it is no
        // longer ours to keep.
        refused = true;
        break;
      }
      if (claimStat.type == FileSystemEntityType.notFound) {
        refused = true;
        break;
      }
      final rivalCreated = rivalStat.modified;
      final claimCreated = claimStat.modified;
      final age = rivalCreated.compareTo(claimCreated);
      if (age < 0) {
        // The rival's claim predates ours: whether it is still scanning or
        // the owner that already returned, it outranks this attempt.
        refused = true;
        break;
      }
      final tieRetry = _ownerClaimRetryAfter(
        rivalCreated,
        claimCreated,
        socket.port,
        attempt,
      );
      if (tieRetry != null) {
        retryAfter = tieRetry;
        break;
      }
    }
    acquired = !refused && retryAfter == null;
  } finally {
    if (!acquired) {
      // Every path out of the scan releases this claim, so a rival that
      // vanished mid-scan can never leak the token or the socket.
      try {
        await token.delete();
      } on FileSystemException {
        // Already gone: nothing to release.
      }
      await socket.close();
    }
  }
  if (retryAfter != null) {
    // Jitter by port: claimants that tied must not retry in lockstep.
    await Future<void>.delayed(retryAfter);
    continue;
  }
  if (acquired) {
    return socket;
  }
  break;
}
throw AppFailure.storage(
  message: ${_lockMessage(className)},
  code: 'storage.lock_held',
);
'''),
  );

  /// The testable tie seam for the single-owner arbiter (#2690): the
  /// equal-mtime response, emitted as a static method so a test can drive
  /// the tie policy with controlled timestamps instead of forcing a race.
  Method _ownerClaimRetryAfterMethod() => Method(
    (m) => m
      ..name = '_ownerClaimRetryAfter'
      ..static = true
      ..returns = refer('Duration?')
      ..docs.addAll([
        '/// The single-owner arbiter\'s tie response.',
        '///',
        '/// Returns the jittered pause to retry after when the rival claim',
        '/// [rivalCreated] and our claim [claimCreated] carry the same',
        '/// filesystem timestamp (one tick — the undecidable window where the',
        '/// rival may be mid-scan or the owner that already returned, so both',
        '/// must back off and a fresh token settles it on the next scan), and',
        '/// `null` when the timestamps differ, leaving the refuse/proceed',
        '/// decision to the caller.',
        '///',
        '/// Extracted from the tie branch so the policy is testable directly:',
        '/// the equal-mtime window depends on clock-resolution timestamps a',
        '/// caller cannot force through the public API (#2690).',
      ])
      ..requiredParameters.addAll([
        _param('rivalCreated', 'DateTime'),
        _param('claimCreated', 'DateTime'),
        _param('port', 'int'),
        _param('attempt', 'int'),
      ])
      ..body = Code(
        'if (rivalCreated.compareTo(claimCreated) != 0) {\n'
        '          return null;\n'
        '        }\n'
        '        // Jitter by port: claimants that tied must not retry in lockstep. The\n'
        '        // pause grows with the attempt: a fixed 3-19 ms jitter can be shorter\n'
        '        // than a coarse filesystem mtime tick, repeating the tie until the\n'
        '        // attempt budget is exhausted.\n'
        '        return Duration(milliseconds: (3 + port % 17) * (attempt + 1));\n',
      ),
  );

  /// Whether the claimant that bound [port] is still alive: it answers a
  /// probe with [identity], the lock path it owns.
  ///
  /// A bare connect proves a listener, not a claimant: after a crash the
  /// token stays behind, and any unrelated process can later reuse its
  /// ephemeral port. That listener cannot answer with [identity], so its
  /// token is stale and reclaimable. Only connection-refused proves nobody
  /// listens; any other socket error (fd exhaustion, permissions) says
  /// nothing about the claimant and must never make a live token reclaimable.
  Method _ownerAnswersMethod() => Method(
    (m) => m
      ..name = '_ownerAnswers'
      ..static = true
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('port', 'int'),
        _param('identity', 'String'),
      ])
      ..body = Code(r'''
try {
  // Bounded: a stalled listener must never hang open() forever.
  final probe = await Socket.connect(
    InternetAddress.loopbackIPv4,
    port,
    timeout: const Duration(seconds: 2),
  );
  try {
    final answer = await utf8
        .decodeStream(probe)
        .timeout(const Duration(seconds: 2), onTimeout: () => '');
    return answer == identity;
  } finally {
    probe.destroy();
  }
} on SocketException catch (error) {
  final code = error.osError?.errorCode;
  // Connection refused is the only failure that proves nobody listens on the
  // port (111 on Linux, 61 on macOS, 10061 on Windows). Any other failure is
  // local and transient while the owner may still be alive.
  return code != 111 && code != 61 && code != 10061;
}
'''),
  );

  /// Releases the arbiter [socket] and its token.
  Method _releaseOwnerMethod() => Method(
    (m) => m
      ..name = '_releaseOwner'
      ..static = true
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('lockFile', 'File'),
        _param('socket', 'ServerSocket'),
      ])
      ..body = Code(r'''
final lockPath = lockFile.absolute.uri.normalizePath().toFilePath();
try {
  await File('$lockPath.owner.${socket.port}').delete();
} on FileSystemException {
  // Already reclaimed: a dead port let the next owner in after a crash.
}
await socket.close();
'''),
  );

  // ---------------------------------------------------------------------------
  // SQLite single-owner fence (#2097)
  //
  // The socket arbiter above is the JSONL mechanism (a JSON-lines file has no
  // database to hold an exclusive lock). SQLite gets a different fence that
  // needs no listening socket: a second SQLite connection that opens
  // `<file>.lock.owner` with `PRAGMA locking_mode = EXCLUSIVE` and
  // `BEGIN EXCLUSIVE` is refused with SQLITE_BUSY by the unix VFS, which
  // tracks locks per inode process-wide — so a second isolate of the same
  // process and a second process are both refused, and the OS releases the
  // fence when the holder crashes (no stale token to sweep). This is what
  // lets the storage open inside a macOS App Sandbox without the
  // `com.apple.security.network.server` entitlement and without the
  // "accept incoming network connections" firewall prompt.
  // ---------------------------------------------------------------------------

  /// Claims the SQLite single-owner fence for [file] by taking an exclusive
  /// lock on a side-owner database `<file>.lock.owner`. Returns the open
  /// owner database; the caller releases it with [_releaseOwnerDatabase].
  ///
  /// Refused with `storage.lock_held` when another isolate or process owns
  /// the store. The lock is held by the open owner connection, so the OS
  /// reclaims it when the holder crashes — there is no token to reconcile.
  Method _acquireOwnerDatabaseMethod(String className) => Method(
    (m) => m
      ..name = '_acquireOwner'
      ..static = true
      ..returns = refer('Future<Database>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(_param('file', 'File'))
      ..docs.addAll([
        '/// Claims the process-wide single-owner fence for [file] by taking',
        '/// an exclusive lock on the side-owner database `<file>.lock.owner`,',
        '/// and returns that open database.',
        '///',
        '/// Refused with `storage.lock_held` when another isolate or',
        '/// process owns the store; the OS reclaims the lock when the',
        '/// holder crashes, so there is no stale token to reclaim.',
      ])
      ..body = Code('''
final lockPath = File('\${file.path}.lock').absolute.uri.normalizePath().toFilePath();
final ownerPath = '\$lockPath.owner';
// Mixed-backend interop (#2736 finding 4): the JSONL backend claims the same
// store with live owner tokens `<lockBasename>.owner.<port>` beside the lock
// file. A sqlite open must refuse when a JSONL owner holds the fence, so the
// backends agree on ownership instead of each believing it does.
final lockDir0 = File(lockPath).parent;
final jsonlTokenPrefix = lockPath + '.owner.';
await for (final entity in lockDir0.list()) {
  if (!entity.path.startsWith(jsonlTokenPrefix)) continue;
  final port = int.tryParse(entity.path.substring(jsonlTokenPrefix.length));
  if (port == null) continue;
  bool live = false;
  try {
    final probe = await Socket.connect(InternetAddress.loopbackIPv4, port,
        timeout: const Duration(seconds: 2));
    try {
      final answer = await utf8.decodeStream(probe).timeout(const Duration(seconds: 2), onTimeout: () => '');
      live = answer == lockPath;
    } finally {
      probe.destroy();
    }
  } on SocketException catch (error) {
    final code = error.osError?.errorCode;
    live = !(code == 111 || code == 61 || code == 10061);
  } on Object {
    live = false;
  }
  if (live) {
    throw AppFailure.storage(
      message: ${_lockMessage(className)},
      code: 'storage.lock_held',
    );
  }
}
// The owner-DB open is inside the boundary too: an unwritable store
// directory makes sqlite3.open fail with a raw SqliteException(14), which
// must not leak past the facade — the store refuses to open with the same
// typed storage.lock_held as the contention path (#2619).
Database owner;
try {
  owner = sqlite3.open(ownerPath);
} on Object {
  throw AppFailure.storage(
    message: ${_lockMessage(className)},
    code: 'storage.lock_held',
  );
}
try {
  owner.execute('PRAGMA locking_mode = EXCLUSIVE');
  owner.execute('BEGIN EXCLUSIVE');
} on Object {
  owner.close();
  throw AppFailure.storage(
    message: ${_lockMessage(className)},
    code: 'storage.lock_held',
  );
}
return owner;
'''),
  );

  /// Releases the owner database [owner] taken by [_acquireOwnerDatabase]:
  /// rolls the exclusive transaction back and disposes the connection, which
  /// returns the fence. Every close/refusal path calls this so a refused or
  /// closed store never leaks the fence. [lockFile] is part of the stable
  /// signature and mirrors the JSONL release, which uses it for the token.
  Method _releaseOwnerDatabaseMethod() => Method(
    (m) => m
      ..name = '_releaseOwner'
      ..static = true
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('lockFile', 'File'),
        _param('owner', 'Database'),
      ])
      ..docs.addAll([
        '/// Releases the owner database [owner] taken by',
        '/// [_acquireOwnerDatabase]: rolls the exclusive transaction back and',
        '/// disposes the connection, returning the single-owner fence.',
        '/// [lockFile] is part of the stable signature (it mirrors the JSONL',
        '/// release, which uses it for the token file); the database fence',
        '/// needs no file cleanup.',
      ])
      ..body = Code('''
try {
  owner.execute('ROLLBACK');
} finally {
  owner.close();
}
'''),
  );

  // ---------------------------------------------------------------------------
  // Shared builders
  // ---------------------------------------------------------------------------

  Field _finalField(String name, String type, [String? initial]) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type)
      ..assignment = initial == null ? null : Code(initial),
  );

  Field _lateFinalField(String name, String type) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..late = true
      ..type = refer(type),
  );

  /// A non-final field; [initial] is omitted when null, so a nullable field
  /// is not written as the `= null` the analyzer flags (`avoid_init_to_null`).
  Field _mutableField(String name, String type, String? initial) => Field(
    (f) => f
      ..name = name
      ..type = refer(type)
      ..assignment = initial == null ? null : Code(initial),
  );

  Field _finalMapField(String name, String keyType, String valueType) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('Map<$keyType, $valueType>')
      ..assignment = Code('<$keyType, $valueType>{}'),
  );

  Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  Parameter _requiredNamed(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type),
  );

  String _header(DurableStorageBackend backend, String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:host | layer:runtime | '
      'backend:${moduleStem(backend)} | '
      'source:zuraffa_core@$coreVersion';
}
