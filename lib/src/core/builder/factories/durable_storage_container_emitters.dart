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
