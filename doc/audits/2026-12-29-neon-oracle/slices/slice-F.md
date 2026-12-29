# Slice F Audit Report — `zuraffa_codegen` (`lib/src/self_host/` + `lib/src/graphql/`)

All findings below are verified against the workspace sources and the locked `zuraffa_core` (`8.0.0-dev.69`) / `zuraffa_graphql` (`8.0.0-dev.66`) contracts. Everything covered by open issues `#1940`, `#2038`, `#2039`, `#2058`, `#2059`, `#2060`, `#2070`, `#2079`, `#2093-#2098`, `#2100-#2115`, `#2116-#2118`, `#2119`, `#2121-#2122` has been excluded.

---

## 1. Architectural Strengths & Design Weaknesses (SWOT Input)

### Strengths
- **Strict Layer 2/3 composition discipline (`self_host/`):** `ZuraffaPackageEmitter` derives `pubspec.yaml` dependencies and `lib/zuraffa.dart` exports directly from emitted sources, enforces `--axes` accumulation contracts, and uses `code_builder` + `DartFormatter` for deterministic emission.
- **Shared durable adapter deduplication (`persistence_adapter_*`):** Extracting `PersistentStoreDataSource` + `_PersistentStoreState` (`store_internals.dart`) eliminated two-way drift between `SqliteStoreDataSource` and `FileWalStoreDataSource`, and per-key `_serialized` + bulk `_serializedAll` chains give clear single-isolate ordering semantics.
- **End-to-end Vendure compiles-clean gate (`test/graphql/vendure_compiles_clean_test.dart`):** Runs real `build_runner` + `zorphy` + `dart analyze --fatal-infos` + runtime decode checks over 200+ Vendure types, catching real Zorphy integration issues (union `__typename`, `ZfaMoney`, escaped field `wireName`).
- **Clean separation of GraphQL wire codecs (`GraphqlUnionEmitter` / `GraphqlOperationEmitter`):** GraphQL unions cleanly bridge `__typename` wire envelopes onto Zorphy sealed hierarchies while preserving native `toWire()`/`fromWire()` round-trips.

### Design Weaknesses
- **Pervasive `Code('...')` string-embedded Dart bodies inside `code_builder`:** Although `StringBuffer` is avoided, nearly all non-trivial runtime logic in `capability_*`, `persistence_*`, `sync_*`, `runtime_*`, and `testing_factory_*` is authored as multi-hundred-line raw Dart strings inside `Code(...)`, sacrificing static analysis, IDE refactoring, and type-checking against `zuraffa_core` until downstream compiles-clean gates run (and unwired/untested pieces like `ErrorMappingConfig.toFailureCode` ship uncompilable).
- **Contract drift between `zuraffa_core` upgrades and Layer 3 emitters:** Multiple emitted providers carry stale pre-upgrade workarounds or diverge from kernel contracts (`MapI18nProvider` duplicates a broken pre-dev.41 `fallbackChain` and English-only `_pluralCategory`; `ZfaSyncCoordinator` still pays two full-queue `pendingKeys` scans for a pre-`ZfaSyncTick` limitation; `WorldDifferentialGate` still hardcodes removed `'Hive'` and strips `ZfaDiffOutcome.passed`; `VirtualClockProvider` cannot advance time).
- **Composite-key / canonical-identity impedance mismatch across layers:** `zuraffa_core` defines canonical principal-key identity (`zfaPrincipalKeyDigest` / `zfaPrincipalKeyWireValue`) supporting `DateTime`, `Enum`, `List`, and `Map<String, Object?>` keys, but three separate Slice F seams revert to raw `Object` equality (`Set.contains` / `Set.difference`) or raw `jsonEncode(key)` (`_reconcileMirrorToDurable`, `FileWalRows`, `ZfaSyncCoordinator`, `HttpJsonSyncTransport`).
- **Hollow testing stubs & incomplete GraphQL spec coverage:** `FaultInjectingDataSource` and `FaultInjectingProvider` are empty 1-getter stubs; `ErrorMappingConfig` is dead/unwired and uncompilable; `SdlParser`/`GraphqlDocumentParser` lack directive preservation and federated SDL support; `SchemaParser` retains the stale-stub bug `SdlParser` already fixed.

---

## 2. Verified NEW Gaps

### 1. `PersistedSessionProvider._hydrate` ignores `_generation` — concurrent `clear()` (logout) permanently resurrects stale tokens in memory
- **Location:** `lib/src/self_host/capability_session_store_members.dart:255-294` (and `lib/src/self_host/capability_emit_support.dart:38-58`)
- **Symbol:** `CapabilitySessionStoreMembers.configurePersistedSession` (`hydrate`, `_hydrate`, `clear`, `_persist`)
- **Quoted code:**
  ```dart
  // capability_session_store_members.dart:276-291
  capabilityMethod(
    '_hydrate',
    'for (final key in _tokens.keys.toList()) {\n'
        '  final result = await store.read(key);\n'
        ...
        '  if (value == null) {\n'
        '    _tokens.remove(key);\n'
        '  } else {\n'
        '    _tokens[key] = value;\n'
        '  }\n'
        '}',
  ```
- **Failure scenario:** `_tokens` holds `{'access': 'seed'}`. Caller starts `session.hydrate()`. While `_hydrate` suspends on `await store.read('access')`, logout calls `session.clear()`, which synchronously clears `_tokens`, increments `_generation`, and enqueues `_clearStore` *behind* `_hydrate`. When `store.read('access')` returns `Ok('secret_jwt')`, `_hydrate` writes `_tokens['access'] = 'secret_jwt'` without checking `_generation` or `_disposed`. `_clearStore` then tombstones `store` without touching `_tokens`. Even after `await session.settled`, `session.read('access')` permanently returns `'secret_jwt'` (directly contradicting `hydrate()`'s own doc comment). Separately, `_persist` (lines 322-353) never removes `key` from `_failedTombstones` when a subsequent `write(key, value)` succeeds.
- **Single-PR fix:** Capture `final generation = _generation;` in `hydrate()`, pass it to `_hydrate(store, generation)`, and guard `_tokens[key] = value` (and abort loop) whenever `_disposed || generation != _generation`. Remove `key` from `_failedTombstones` on successful `_persist`. Add paired concurrency regression tests.

---

### 2. `VirtualClockProvider` cannot advance time, resolves `sleep()` immediately, and returns timezone-dependent local `DateTime`
- **Location:** `lib/src/self_host/capability_clock_identity_members.dart:30-66` (interacts with `ClockSchedulerProvider` at `:319-441`)
- **Symbol:** `CapabilityClockIdentityMembers.configureVirtualClock` (`VirtualClockProvider`)
- **Quoted code:**
  ```dart
  // capability_clock_identity_members.dart:34-64
  ..name = '_nowMs'
  ..modifier = FieldModifier.final$
  ...
  capabilityMethod('now', 'return DateTime.fromMillisecondsSinceEpoch(_nowMs);', returnType: 'DateTime'),
  capabilityMethod('sleep', 'return Future<void>.value();', returnType: 'Future<void>', params: [(name: 'duration', type: 'Duration')]),
  ```
- **Failure scenario:** `ClockService` (`zuraffa_core/lib/src/runtime/service/zfa_services.dart:22-24`) requires a virtual clock to advance only when told to, and `CapabilityFactory._extraDocs(clockScheduler)` promises `schedule` and `tick` fire only when time is advanced. With `VirtualClockProvider(0)` (immutable `_nowMs`, no `advance(Duration)`), `ClockSchedulerProvider(VirtualClockProvider(0)).schedule(Duration(hours: 1), fire)` fires immediately on the next microtask, and `tick(Duration(seconds: 1))` spins in an infinite microtask loop yielding the exact same local-timezone `DateTime` forever. Furthermore, `DateTime.fromMillisecondsSinceEpoch(_nowMs)` without `isUtc: true` produces different timestamps across CI/developer timezones.
- **Single-PR fix:** Make `VirtualClockProvider` hold mutable `_nowMs` (or delegate to `ZfaVirtualClock`), return UTC `DateTime.fromMillisecondsSinceEpoch(_nowMs, isUtc: true)`, track pending sleepers keyed by target instant in `sleep(duration)`, and add `advance(Duration)` that completes due sleepers in chronological order.

---

### 3. `MapI18nProvider` hardcodes `activeLocale = 'en'`, diverges from `I18nService.fallbackChainFor` / `pluralCategoryFor`, allows double-interpolation injection, and leaks `_overlayUpdates`
- **Location:** `lib/src/self_host/capability_localization_members.dart:10-166`
- **Symbol:** `CapabilityLocalizationMembers.configureMapI18n` (`MapI18nProvider`)
- **Quoted code:**
  ```dart
  // capability_localization_members.dart:41-92, 144-164
  capabilityMethod('activeLocale', "return 'en';", returnType: 'String', getter: true),
  ...
  'if (script != null && region != null) {\n'
  '  add(\'\$language-\$script-\$region\');\n'
  '  add(\'\$language-\$region\');\n'   // omits '$language-$script'!
  ...
  r'''var result = template;
  for (final entry in (params ?? const <String, Object?>{}).entries) {
    result = result.replaceAll('{${entry.key}}', '${entry.value}');
  }'''
  ...
  r'''if (count == 1) return 'one';
  return 'other';'''
  ```
- **Failure scenario:**
  1. `activeLocale` and `defaultLocale` are hardcoded to `'en'` in a `final class` with no constructor parameters, making `fallbackChain` dead code.
  2. The duplicated `fallbackChain` omits `$language-$script` when both script and region exist (diverging from `I18nService.fallbackChainFor` in `zuraffa_core` `zfa_services.dart:132-138` which inserts `zh-Hant` between `zh-Hant-TW` and `zh-TW`) and skips `normalizeLocaleTag`.
  3. `_pluralCategory` ignores `I18nService.pluralCategoryFor(activeLocale, count)` (wrong for Arabic/Slavic/French/etc. and negative counts like `-1`).
  4. `_interpolate` runs sequential `replaceAll`: `t('Hi {user}, {secret}', {'user': '{secret}', 'secret': 'TOKEN'})` expands `{user}` into `'TOKEN'`.
  5. `_overlayUpdates` broadcast `StreamController` has no `dispose()` method to close it, and 5 `I18nService` members (`defaultLocale`, `fallbackChain`, `resolve`, `plural`, `applyOverlay`) omit `@override`.
- **Single-PR fix:** Accept optional `activeLocale` / `defaultLocale` in `MapI18nProvider`, delegate `fallbackChain` and `plural` to `I18nService.fallbackChainFor` / `I18nService.pluralCategoryFor`, perform single-pass regex interpolation (`RegExp(r'\{([^}]+)\}')` via `replaceAllMapped`), add `@override` annotations, and add `dispose()` closing `_overlayUpdates`.

---

### 4. `ZfaStoreAdapter.decode(..., computePool:)` captures `this` (unsendable `StreamController` / `ZfaStore`), always failing at runtime with `IsolateComputePool`
- **Location:** `lib/src/self_host/persistence_adapter_stream_emitters.dart:401-432` (interacts with `lib/src/self_host/runtime_provider_emitters.dart:351-376`)
- **Symbol:** `PersistenceAdapterStreamEmitters.decodeMethod` (`PersistentStoreDataSource.decode`, `InMemoryStoreDataSource.decode`)
- **Quoted code:**
  ```dart
  // persistence_adapter_stream_emitters.dart:405-431
  refer('pool').property('run').call([
    refer('raw'),
    Method((m) => m
      ..requiredParameters.add(Parameter((p) => p..name = 'input'))
      ..lambda = true
      ..body = refer('_store').property('decode').call(
        [refer('_descriptor'), refer('input')],
        {'mode': refer('ZorphyWireMode').property('strict')},
        [refer('T')],
      ).code,
    ).closure,
  ], ...)
  ```
- **Failure scenario:** `IsolateComputePool.run` runs `Isolate.run(() => work(input))`. The emitted closure captures `this` (holding `_changes` `StreamController`, `_watches`, `_mutations`, `_barrier`, `_rows`, and `_store` with live reactive signals). Calling `adapter.decode(raw, computePool: IsolateComputePool())` always fails inside `Isolate.run` with `ArgumentError: Illegal argument in isolate message: object is unsendable`, which `IsolateComputePool` converts to `Err(UnexpectedFailure)` — making the entire `computePool` offload unusable with Layer 3's own `IsolateComputePool`.
- **Single-PR fix:** Emit a top-level/static pure decode helper (taking `(ZorphyEntityDescriptor<T>, Map<String, Object?>)` — mirroring `ZfaStore.decode`'s pure `migrateWire` + `fromWire` logic without capturing `this` or `_store`) and pass `(descriptor, raw)` to `pool.run` with that static tear-off. Add an integration test exercising `adapter.decode(raw, computePool: IsolateComputePool())`.

---

### 5. Durable store adapters pass raw `Object` keys to `PersistentStoreRows` — `DateTime`/`Enum` principal keys crash `FileWalRows`, and composite `Map` keys with different insertion order fail to erase / duplicate rows
- **Location:** `lib/src/self_host/persistence_adapter_write_emitters.dart:132-141, 175-182, 336-352`; `lib/src/self_host/persistence_adapter_cas_emitters.dart:232-238`; `lib/src/self_host/persistence_file_wal_rows_methods.dart:55-62, 72-80, 305`
- **Symbol:** `persistWriteMethod`, `deleteMethod`, `flushMethod`, `reconcileMethod`, `FileWalRows.put` / `erase` / `_fold`
- **Quoted code:**
  ```dart
  // persistence_adapter_write_emitters.dart:132-141
  final key = _descriptor.zfaPrincipalKeyOf(entity);
  zfaPrincipalKeyDigest(_descriptor, key);
  await _rows.put(_descriptor.typeName, key, _descriptor.toWire(entity));
  // persistence_file_wal_rows_methods.dart:57, 74, 305
  _append(collection, <String, Object?>{'key': key, 'row': row});
  if (!await _isLive(collection, jsonEncode(key))) return false;
  final slot = jsonEncode(record['key']);
  ```
- **Failure scenario:** `zuraffa_core`'s `zfaPrincipalKeyDigest` (`zfa_principal_key.dart:78-135`) explicitly accepts `DateTime`, `Enum`, `-0.0`, and order-independent `Map<String, Object?>` composite keys.
  1. For an entity with a `DateTime` or `Enum` principal key, `zfaPrincipalKeyDigest` passes preflight, then `FileWalRows._append` calls `jsonEncode({'key': key, ...})` and throws `JsonUnsupportedObjectError` — every `upsert`/`patch`/`delete`/`batch` fails.
  2. For a composite `Map` key, `put` with `{'a': 1, 'b': 2}` writes slot `'{"a":1,"b":2}'`; `delete({'b': 2, 'a': 1})` encodes `'{"b":2,"a":1}'`, so `_isLive` returns `false`, `erase` leaves the row on disk, and the next `load()` resurrects the deleted entity.
- **Single-PR fix:** Pass the canonical `zfaPrincipalKeyDigest(_descriptor, key)` (or `zfaEncodePrincipalKey` / `zfaCanonicalJson` key) at the adapter → `PersistentStoreRows` boundary across `_persist`, `delete`, `_flush`, and `_reconcilePatch` (and canonicalize `Map` keys in `FileWalRows` slot calculation). Add conformance tests covering `DateTime`, `Enum`, and reordered composite `Map` keys.

---

### 6. `PersistentStoreDataSource._reconcileMirrorToDurable` abandons other entity types in multi-entity batches and uses raw `Object` identity for keys; durable `patch()` leaves RAM/disk diverged if post-republish `_persist(published)` throws
- **Location:** `lib/src/self_host/persistence_adapter_write_emitters.dart:288-300, 360-409`; `lib/src/self_host/persistence_adapter_mutation_emitters.dart:168-174`
- **Symbol:** `reconcileMirrorToDurableMethod`, `batchMethod`, `patchWriteMethod`
- **Quoted code:**
  ```dart
  // persistence_adapter_write_emitters.dart:377-399
  final durableKeys = <Object>{};
  for (final raw in await _rows.rows(_descriptor.typeName)) {
    ...
    durableKeys.add(_descriptor.zfaPrincipalKeyOf(value));
  }
  for (final stale in _store.readAll<T>(_descriptor)) {
    final key = _descriptor.zfaPrincipalKeyOf(stale);
    if (!durableKeys.contains(key)) {
      _store.delete<T>(_descriptor, key);
    }
  }
  ```
- **Failure scenario:**
  1. `_flush(mutation)` supports cross-entity batches via `entry.typeName` and `_store.registry.require(entry.typeName)`. If `_flush` fails on the 2nd entity type (e.g. `LineItem` after `Order`), `_store.batchResult` already committed both types in RAM, yet `_reconcileMirrorToDurable()` only reconciles `_descriptor.typeName` (`Order`), leaving all `LineItem` mutations permanently phantom/corrupt in `_store`.
  2. `durableKeys` is a `Set<Object>` of raw `zfaPrincipalKeyOf(value)`. For composite `Map`/`List` keys, Dart uses identity equality, so `!durableKeys.contains(key)` is always `true`, spuriously deleting every composite-keyed row before re-upserting.
  3. In durable `patch()` (`persistence_adapter_mutation_emitters.dart:168-171`), when `published != next`, `await _persist(published)` has no catch/reconcile: if it throws, `_store` already published `published` while disk still holds `next`, and the caller gets `Err(store.patch.invalid)` with RAM and disk permanently out of sync and no `_notify()`.
- **Single-PR fix:** Pass the distinct `typeName`s from `mutation.entries` into `_reconcileMirrorToDurable(Set<String> typeNames)`, resolve each via `_store.registry.require(typeName)`, and compare keys by `zfaPrincipalKeyDigest(desc, key)`. In durable `patch()`, wrap `await _persist(published)` to reconcile or report consistently.

---

### 7. `ZfaStoreAdapter.read` throws unhandled exceptions on unaddressable keys, and `watch()` ignores `_disposed` and leaves initial `_snapshot(where)` unguarded
- **Location:** `lib/src/self_host/persistence_adapter_crud_emitters.dart:240-257`; `lib/src/self_host/persistence_adapter_stream_emitters.dart:90-120`
- **Symbol:** `PersistenceAdapterCrudEmitters.readMethod`, `PersistenceAdapterStreamEmitters.watchMethod`
- **Quoted code:**
  ```dart
  // persistence_adapter_crud_emitters.dart:253
  return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));
  // persistence_adapter_stream_emitters.dart:103-118
  controller.onListen = () {
    subscription = _changes.stream.listen((_) {
      try { controller.add(_snapshot(where)); } on Object catch (error, stackTrace) {
        controller.addError(error, stackTrace);
      }
    }, onDone: () => controller.close());
    controller.add(_snapshot(where));
  };
  ```
- **Failure scenario:**
  1. `_store.read` calls `zfaPrincipalKeyDigest` (`zfa_store_indexes.dart:257-260`), which throws `AppFailure.boundaryViolation(code: 'key.unsupported')` on unaddressable keys (`double.nan`, `Uint8List`, wrong key arity) once the bucket is non-empty. Unlike `upsert`/`patch`/`delete`/`compareAndSet`/`batch`, `read()` has no `try/catch`, so it throws a raw exception out of a `Future<Result<T?, AppFailure>>` method (violating `ZfaStoreAdapter`).
  2. `watch()` never checks `_disposed || _changes.isClosed` and isn't tracked in `_watches`, so calling `watch()` on a disposed adapter still emits a stale initial snapshot before `onDone` closes it; and line 115 executes `_snapshot(where)` outside `try/catch`, throwing synchronously out of `.listen()` and leaking `subscription` when a filter throws on initial listen.
- **Single-PR fix:** Wrap `_store.read` in `try/catch` returning `Result.err(...)` (passing through `AppFailure` or wrapping via `AppFailure.storage`). In `watch()`, close immediately when `_disposed || _changes.isClosed`, register in `_watches`, and wrap the initial `_snapshot(where)` in `try/catch -> controller.addError`.

---

### 8. `FeatureFlagProvider.write` uses a fixed `${file.path}.tmp` path with no `try/finally` cleanup
- **Location:** `lib/src/self_host/runtime_factory.dart:299-316`
- **Symbol:** `RuntimeFactory._featureFlagLibrary` (`FeatureFlagProvider.write`)
- **Quoted code:**
  ```dart
  // runtime_factory.dart:308-315
  file.parent.createSync(recursive: true);
  final temp = File('${file.path}.tmp');
  temp.writeAsStringSync(
    jsonEncode(<Object?>[for (final flag in flags) flag.toWire()]),
  );
  temp.renameSync(file.path);
  ```
- **Failure scenario:** Two concurrent isolates/processes calling `FeatureFlagProvider.write` race on the identical `${file.path}.tmp` path (clobbering partial JSON or failing `renameSync` with ENOENT), and any `FileSystemException` during write/rename leaves `${file.path}.tmp` orphaned on disk permanently. (Distinct from `#2060`, which tracks `runtime_provider_emitters.dart`.)
- **Single-PR fix:** Generate a unique per-write temp file name (`pid` + random/counter nonce, matching `FileWalRows._seedStagingSequence`) and wrap write+rename in `try/finally` best-effort temp deletion.

---

### 9. `HttpJsonSyncTransport` has no `decodeKey` parameter (cannot pull non-primitive/composite keys), decodes JSON as Latin-1 via `response.body`, and duplicates differently-cased `Authorization` headers
- **Location:** `lib/src/self_host/sync_http_json_emitters.dart:116-140, 267-278`; `lib/src/self_host/sync_http_json_support_emitters.dart:25-36, 336-354`
- **Symbol:** `SyncHttpJsonEmitters.httpJsonClass` (`remotePatches`), `SyncHttpJsonSupportEmitters._headersFor` / `_keyFromWire`
- **Quoted code:**
  ```dart
  // sync_http_json_emitters.dart:269
  decoded = jsonDecode(response.body);
  // sync_http_json_support_emitters.dart:353
  return key is K ? key : null;
  // sync_http_json_support_emitters.dart:25-31
  final headers = <String, String>{..._headers};
  ...
  headers['authorization'] = 'Bearer $token';
  ```
- **Failure scenario:**
  1. `HttpJsonSyncTransport` requires `encodeKey` for `push`, yet omits `decodeKey` (unlike sibling `GraphQLSyncTransport`). For any non-primitive key `K` (composite record/value key, enum, `DateTime`, or even `Map<String, String>` since `jsonDecode` yields `Map<String, dynamic>`), `key is K` is always `false`, failing every `remotePatches()` with `sync.pull.key`.
  2. Per RFC 8259, servers send `Content-Type: application/json` without `; charset=utf-8`. `package:http`'s `response.body` falls back to `latin1`, silently corrupting UTF-8 non-ASCII characters (`"İstanbul"`, `"München"`, `"€"`) into mojibake.
  3. Passing static `headers: {'Authorization': 'Bearer old'}` alongside `authorize` produces both `'Authorization'` and `'authorization'` keys, which `dart:io` merges into an invalid comma-joined header.
- **Single-PR fix:** Add optional `K? Function(Object? json)? decodeKey` mirroring `GraphQLSyncTransport`, decode response JSON with `jsonDecode(utf8.decode(response.bodyBytes))`, and strip any case-insensitive `'authorization'` entry before writing `headers['authorization']`.

---

### 10. `ZfaSyncCoordinator` miscounts `delivered` for composite `Map`/`List` keys (reporting pending keys as delivered on offline failures) and ignores `ZfaSyncTick.pushed`
- **Location:** `lib/src/self_host/sync_coordinator_emitters.dart:262-345`
- **Symbol:** `SyncCoordinatorEmitters.coordinatorClass` (`_drainOne`, `_fold`)
- **Quoted code:**
  ```dart
  // sync_coordinator_emitters.dart:266-271, 317-342
  final before = (await registration.outbox.pendingKeys).toSet();
  final result = await registration.worker.tick();
  final after = (await registration.outbox.pendingKeys).toSet();
  return _fold(name, result, before.difference(after).length);
  ...
  if (value.conflicts.isNotEmpty) {
    return ZfaSyncEntityReport(name, ZfaSyncOutcome.conflicted, delivered: retired, conflicts: value.conflicts);
  }
  ...
  case Err<...>(:final failure):
    return ZfaSyncEntityReport(name, ZfaSyncOutcome.deferred, delivered: retired, failure: failure);
  ```
- **Failure scenario:** `ZfaSyncWorker.tick()` (`zuraffa_core` `zfa_sync_worker.dart:41-47, 464`) returns `Ok(ZfaSyncTick(pushed: value.patches, conflicts: value.conflicts))` on mixed conflict ticks and guarantees zero patches retired on `Err`. Because `_drainOne` computes `before.difference(after).length` using `Set<Object?>` identity equality, any entity with a composite `Map`/`List` key produces fresh equal-value-but-non-identical instances on each `pendingKeys` decode: `before.difference(after)` equals the entire `before` set. On an offline `Err` tick with 20 queued composite-key items (0 actually sent), `ZfaSyncReport.delivered` falsely reports **20 delivered**! Even for scalar keys, using `retired` instead of `value.pushed.length` on conflicted `Ok` ticks pays two full-queue decodes per tick and miscounts under concurrent enqueues.
- **Single-PR fix:** Remove the redundant before/after `pendingKeys` snapshots; in `_fold`, use `delivered: value.pushed.length` for both conflicted and clean `Ok` branches and `delivered: 0` for `Err`.

---

### 11. `InMemorySyncTransport` aliases caller `remote`/`pushed` maps by reference and breaks cursor delta semantics after `seed()` / multi-push updates
- **Location:** `lib/src/self_host/sync_in_memory_emitters.dart:54-65, 184-192, 224-273`
- **Symbol:** `SyncInMemoryEmitters.inMemoryClass` (constructor, `remotePatches`, `push`, `seed`)
- **Quoted code:**
  ```dart
  // sync_in_memory_emitters.dart:63, 229
  Code('_remote = remote ?? <K, ZorphyPatch<T>>{}'),
  ...
  pushed.add(patches);
  ```
- **Failure scenario:** Passing `InMemorySyncTransport(remote: initial)` aliases `initial` directly — `push()` mutates and `seed()` clears the caller's map. Likewise `pushed.add(patches)` stores the caller's mutable map by reference (unlike `_history.add(Map.of(patches))` two lines above). Additionally, `seed(newMap)` clears `_remote` but only appends `newMap` to `_history`, so a client pulling from a pre-seed cursor sees only newly seeded keys and never observes the cleared keys, causing silent divergence between cursor-delta pulls and full pulls.
- **Single-PR fix:** Copy `remote` (`Map<K, ZorphyPatch<T>>.of(remote)`) in the constructor and `Map.unmodifiable(patches)` in `pushed.add(...)`; on `seed()`, either invalidate pre-seed cursors (`_minVersion = _version`) so pre-seed cursors receive `SyncCursorRejectedFailure` and re-sync cleanly, or track tombstones.

---

### 12. `WorldDifferentialGate` discards `ZfaDiffOutcome.passed` (false parity on uniform crashes / throw-vs-return), hardcodes removed `'Hive'` world, and `runDurable` misses completed/failed tasks, checkpoints, and cursors
- **Location:** `lib/src/self_host/testing_factory_world.dart:41-58, 77-96, 117-128, 164-231` (plus `testing_factory_faults.dart:466-485`, `testing_factory_refresh_cycle.dart:99-103`)
- **Symbol:** `_TestingFactoryWorld` (`WorldDifferentialGate.worlds`, `run`, `isParity`, `runDurable`, `taskSnapshot`, `outboxSnapshot`), `FaultInjecting*Storage._take`, `RefreshCycleProof.runCycle`
- **Quoted code:**
  ```dart
  // testing_factory_world.dart:51-56, 88-91
  static const List<String> worlds = ['InMemory', 'Hive', 'SQLite', 'FileWal'];
  outcomes[entry.key] = ZfaDiffOutcome.of(entry.value).payload;
  // testing_factory_faults.dart:470-485
  if (fault.signal != null) { await fault.signal!; }
  ...
  _faultLog.add('${op.name}:delay'); // logs hangUntil as :delay!
  ```
- **Failure scenario:**
  1. Stripping `.payload` from `ZfaDiffOutcome` discards `.passed` (`zuraffa_core` `zfa_world_differential_gate.dart:159-174`). If all worlds crash with the same `StateError` / `AppFailure`, or one world returns `e` while another throws `e`, `isParity(outcomes)` returns **`true`** (false pass; kernel `ZfaWorldDifferentialGate` marks dual-red as `drift`).
  2. `worlds` still includes `'Hive'`, which was removed from v8 `PersistenceMechanism` and refused by `ZuraffaBootstrap`: running the 3 actual v8 worlds always returns `isParity == false`.
  3. `runDurable` ignores extra keys in `outboxes`, snapshots only `listIncompleteTasks()` (two worlds where one completed a task and the other never ran it both snapshot `[]` and falsely pass!) and ignores `loadCheckpoints` and `outbox.loadCursor()`.
  4. In `testing_factory_faults.dart:470-485`, `FaultInjecting*Storage._take` logs `hangUntil` faults as `'${op.name}:delay'` instead of `:hangUntil`; and in `testing_factory_refresh_cycle.dart:99-103`, `RefreshCycleProof.runCycle` records `_firedAtMillis.add(clock.nowMillis)` *after* `await onRefresh(clock)` (recording completion time instead of fire time if `onRefresh` advances the clock).
- **Single-PR fix:** Return/compare full `ZfaDiffOutcome` (requiring `passed == true` for parity) or fail parity on any `passed == false`, remove `'Hive'` from `worlds`, compare symmetric key sets + checkpoints + cursors in `runDurable`, log `:hangUntil` when `fault.signal != null`, and capture `final firedAt = clock.nowMillis` before `await onRefresh(clock)`.

---

### 13. `ZuraffaFlutterPackageEmitter._barrel` re-exports bare `package:zuraffa_core/zuraffa_core.dart`, leaking all four compiler-only `Zfa*Descriptor` specs into Layer 3 Flutter consumers
- **Location:** `lib/src/self_host/zuraffa_flutter_package_emitter.dart:200-211`
- **Symbol:** `ZuraffaFlutterPackageEmitter._barrel`
- **Quoted code:**
  ```dart
  // zuraffa_flutter_package_emitter.dart:201-208
  final library = CodeBuilderFactory.buildLibrary(
    directives: [
      Directive.export(SpecUrls.zuraffaCore),
      for (final bridge in manifest.bridges) ...
  ```
- **Failure scenario:** `lib/zuraffa.dart` uses `BarrelFactory.curatedDirectives(const codegen.ZfaLayerSpec.fromTrusted())` to structurally hide `ZfaCapabilityDescriptor`, `ZfaDiBootstrapDescriptor`, `ZfaLinkDescriptor`, and `ZfaWidgetBridgeDescriptor` (ZFA-002 / `#553`). Because `ZuraffaFlutterPackageEmitter._barrel` exports `package:zuraffa_core/zuraffa_core.dart` bare, every Flutter app importing `package:zuraffa_flutter/zuraffa_flutter.dart` receives all four compiler-only descriptor types in its public namespace.
- **Single-PR fix:** Replace `Directive.export(SpecUrls.zuraffaCore)` with `Directive.export(SpecUrls.zuraffaCore, hide: ...)` sourced from `ZfaLayerSpec`'s hidden compiler-only descriptor list (or `BarrelFactory.curatedDirectives`), and add a barrel visibility test asserting none of the four compiler-only descriptors are exported.

---

### 14. `SelfHostVerifier.verify(strict: true)` silently skips every symlink under `lib/` despite documenting that symlinks are caught
- **Location:** `lib/src/self_host/self_host_verifier.dart:166-179`
- **Symbol:** `SelfHostVerifier.verify`
- **Quoted code:**
  ```dart
  // self_host_verifier.dart:167-177
  // `followLinks: false` keeps the strict gate deterministic: a symlink
  // under `lib/` pointing outside the tree is reported by its own path...
  await for (final entity in libDir.list(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
  ```
- **Failure scenario:** In `dart:io`, `Directory.list(followLinks: false)` emits symlinks as `Link` entities, not `File` entities. `if (entity is! File) continue;` skips every `Link`, so an extra or malicious symlink placed under `zuraffa/lib/` or `zuraffa_flutter/lib/` silently passes `zfa self-host verify --strict`.
- **Single-PR fix:** Treat `entity is Link` as drift immediately (unless its basename starts with `.` or it matches an allowed path? Better: symlinks are never emitted, so always record `entity is Link` in `drifted`), and add a strict-mode symlink test.

---

### 15. `SchemaParser` overwrites Pass 1 `GraphQLType` stubs with new instances in Pass 2 — forward references and recursive types permanently retain empty stubs
- **Location:** `lib/src/graphql/schema/schema_parser.dart:80-150`
- **Symbol:** `SchemaParser._parseTypeStub`, `SchemaParser._resolveType`
- **Quoted code:**
  ```dart
  // schema_parser.dart:87, 114-120
  case 'OBJECT':
    return GraphQLObjectType(name: name!, fields: const []);
  ...
  case 'OBJECT':
    types[name] = GraphQLObjectType(
      name: name,
      fields: _parseFields(data['fields'], types), ...
    );
  ```
- **Failure scenario:** Unlike `SdlParser._resolve` (which explicitly documents this exact pitfall at `sdl_parser.dart:244-249` and mutates growable lists in place), `SchemaParser._resolveType` replaces `types[name]` with a new instance. Whenever type `A` references type `B` declared later in `__schema.types` (or any self-recursive type like `Category.children: [Category!]!`), `A`'s field's `type.innerType` points permanently to Pass 1's empty stub (`fields: []`, `possibleTypes: []`, `values: []`). Downstream emitters traversing `field.type.innerType` (such as `GraphqlOperationEmitter` lines 162, 238, 257) fail with `"The schema has no field '...' on ..."` or emit empty types.
- **Single-PR fix:** Create each named type once in Pass 1 with growable lists (`<GraphQLField>[]`, `<String>[]`, `<GraphQLInputField>[]`) and populate them in place in Pass 2, matching `SdlParser._resolve`. Add forward-reference and self-recursive introspection tests.

---

### 16. `GraphQLType.dartType` drops nullability (`?`) on all non-scalar named types
- **Location:** `lib/src/graphql/types/graphql_type.dart:73, 86, 98, 110, 125, 146, 168-171`
- **Symbol:** `GraphQLObjectType.dartType`, `GraphQLInputObjectType.dartType`, `GraphQLUnionType.dartType`, `GraphQLEnumType.dartType`, `GraphQLInterfaceType.dartType`
- **Quoted code:**
  ```dart
  // graphql_type.dart:73, 86, 98, 110, 125, 146
  // GraphQLObjectType / InputObject / Union / Enum / Interface:
  @override
  String get dartType => name;
  // GraphQLListType:
  @override
  String get dartType => 'List<${ofType.dartType}>?';
  ```
- **Failure scenario:** In GraphQL, unwrapped named types are nullable by default and only `GraphQLNonNullType` removes `?`. While `GraphQLScalarType` returns `'$mapped?'` and `GraphQLNonNullType` strips a trailing `?`, all five non-scalar named types return bare `name`. Consequently, nullable `product: Product` yields `'Product'` (indistinguishable from `Product!`) and `[Product]` yields `'List<Product>?'` instead of `'List<Product?>?'`. (Distinct from `#2070`'s `'dynamic?'` on `GraphQLScalarType`.)
- **Single-PR fix:** Return `'$name?'` on `GraphQLObjectType`, `GraphQLInputObjectType`, `GraphQLUnionType`, `GraphQLEnumType`, and `GraphQLInterfaceType`, so `GraphQLNonNullType` uniformly strips `?` for every named type. Update `graphql_type_test.dart`.

---

### 17. `SdlParser` rejects federated `schema @directive { ... }` headers, breaks on escaped `\"""` block strings, and `SdlPrinter` drops defaults/`@deprecated` and emits invalid empty unions
- **Location:** `lib/src/graphql/sdl/sdl_parser.dart:72-86`; `lib/src/graphql/sdl/sdl_tokenizer.dart:41-59`; `lib/src/graphql/sdl/sdl_printer.dart:57-59, 93-101`
- **Symbol:** `_SdlReader._parseSchemaHeader`, `_tokenize`, `SdlPrinter.printSchema` / `_memberOfField` / `_memberOfInput`
- **Quoted code:**
  ```dart
  // sdl_parser.dart:72-73
  void _parseSchemaHeader(Map<String, String> roots) {
    final openedAt = _expectOpen('{');
  // sdl_tokenizer.dart:41-42
  if (source.startsWith('"""', index)) {
    final end = source.indexOf('"""', index + 3);
  // sdl_printer.dart:57-59
  case GraphQLUnionType _:
    lines..add('union ${type.name} = ${type.possibleTypes.join(' | ')}')
  ```
- **Failure scenario:**
  1. Any Apollo Federation v2 schema (`schema @link(url: "...") { query: Query }`) crashes `_parseSchemaHeader` with `Expected '{', got '@'`.
  2. Any SDL description containing a spec-legal escaped triple quote `\"""` terminates the block string early in `_tokenize`, failing with a syntax error (same tokenizer bug in `graphql_document_reader.dart:335-343`).
  3. `SdlPrinter` emits invalid SDL `union Foo = ` when `possibleTypes` is empty, and drops input/arg `defaultValue` and `@deprecated` directives on round-trip.
- **Single-PR fix:** Call `_skipDirectives()` before `_expectOpen('{')` in `_parseSchemaHeader`; scan block strings skipping `\"""` escapes (and share/fix in `graphql_document_reader.dart`); omit `= ...` for empty unions and print defaults/`@deprecated` in `SdlPrinter`.

---

### 18. `GraphqlDocumentParser` crashes on directives on fragment spreads and typeless inline fragments, silently drops operation/fragment/inline-fragment directives, and prints unescaped newlines for block-string values
- **Location:** `lib/src/graphql/document/graphql_document_reader.dart:76-103, 128-167, 198-200, 253-254`; `lib/src/graphql/document/graphql_document_printer.dart:37-87`
- **Symbol:** `_DocumentReader._parseSelection` / `_parseOperation` / `_parseFragment` / `_quote`, `GraphqlDocumentPrinter`
- **Quoted code:**
  ```dart
  // graphql_document_reader.dart:152-167, 253-254
  if (_checkPunctuation('...')) {
    _advance();
    if (_checkName('on')) {
      _advance();
      final onType = _expectName();
      _skipDirectives(); // <-- parsed & discarded!
      return GraphqlInlineFragmentNode(onType: onType, selection: _parseSelectionSet());
    }
    if (_checkPunctuation('{')) { // <-- fails on `... @include(if: $x) { ... }`!
      return GraphqlInlineFragmentNode(onType: '', selection: _parseSelectionSet());
    }
    return GraphqlFragmentSpreadNode(_expectName()); // <-- fails on `...Frag @include(...)`!
  }
  static String _quote(String value) =>
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"'; // <-- unescaped \n!
  ```
- **Failure scenario:**
  1. `...ProductFields @include(if: $full)` or `... @skip(if: $compact) { description }` throws `GraphqlDocumentError: Expected a name, got '@'`.
  2. `... on Product @include(if: $withPrice) { price }` and `query Q @cached(ttl: 60) { ... }` parse without error but **silently drop the directives**, so `GraphqlDocumentPrinter.print` emits a semantically different query (unconditionally fetching `@include`/`@skip` branches and breaking APQ hashes).
  3. A multi-line block string argument (`note: """a\nb"""`) is printed by `_quote` as `"a\nb"` with a raw newline inside a single-quoted GraphQL string — a GraphQL syntax error rejected by servers.
- **Single-PR fix:** Add `directives` fields to `GraphqlOperationNode`, `GraphqlVariableNode`, `GraphqlFragmentNode`, `GraphqlFragmentSpreadNode`, and `GraphqlInlineFragmentNode`; parse directives on fragment spreads and typeless inline fragments (`_checkPunctuation('@') || _checkPunctuation('{')`); render them in `GraphqlDocumentPrinter`; and escape `\n`/`\r`/`\t` in `_quote`.

---

### 19. `GraphqlOperationEmitter` emits non-nullable getters for conditional selections (interface inline fragments and `@include`/`@skip`) causing guaranteed runtime `BoundaryErr`, and crashes on aliased `__typename`
- **Location:** `lib/src/graphql/codegen/graphql_operation_emitter.dart:161, 235-275, 290-377`
- **Symbol:** `GraphqlOperationEmitter._dataClasses`, `_flattenFields`, `_fieldOf`, `referencedTypes`
- **Quoted code:**
  ```dart
  // graphql_operation_emitter.dart:235, 319-332, 368-375
  if (field.responseKey == '__typename') continue;
  ...
  case GraphqlInlineFragmentNode():
    if (node.onType.isEmpty || _appliesTo(type, node.onType)) {
      collect(node.selection); // flattens non-null concrete fields directly into parent!
    }
  ```
- **Failure scenario:**
  1. For `interface Node { id: ID! }` implemented by `User { name: String! }` and `Post { title: String! }`, querying `node { id ... on User { name } ... on Post { title } }` emits non-nullable `String get name;` and `String get title;` on `$GetNodeDataNode`. Every server response is either a `User` (missing `title`) or a `Post` (missing `name`), so `fromWire` fails with `BoundaryErr` on 100% of responses!
  2. Any non-null field carrying `@include(if: $flag)` or `@skip(if: $flag)` likewise emits a non-nullable getter and fails `fromWire` whenever omitted by the server.
  3. Aliasing `kind: __typename` has `responseKey == 'kind'` and `name == '__typename'`: `field.responseKey == '__typename'` misses it, calling `_fieldOf(type, '__typename')` which crashes with `ArgumentError: The schema has no field '__typename'`. Conversely, aliasing `__typename: id` silently drops the field.
- **Single-PR fix:** Track whether each flattened selection is conditional (came from a narrower inline/named fragment or carries `@include`/`@skip`) and unwrap `GraphQLNonNullType` so conditional fields emit nullable getters. Special-case `field.name == '__typename'` as synthetic `GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String'))`, skipping only when `field.responseKey == '__typename'`.

---

### 20. `GraphqlDataSourceEmitter` silently drops `envelope.errors` on partial GraphQL responses and discards server error details when `data == null`
- **Location:** `lib/src/graphql/codegen/graphql_data_source_emitter.dart:187-212`
- **Symbol:** `GraphqlDataSourceEmitter._dataSourceBody`
- **Quoted code:**
  ```dart
  // graphql_data_source_emitter.dart:192-199
  const decode =
      'final data = envelope.data;\n'
      'if (data == null) {\n'
      "  return Err(AppFailure.unexpected(message: 'GraphQL response carried "
      "no data'));\n"
      '}\n'
      'return Ok(data);';
  ```
- **Failure scenario:** `GraphqlClient._decode` (`zuraffa_graphql` `graphql_client.dart:102-123`) returns `Ok(GraphqlResponseEnvelope(data: decoded, errors: wire.errors, ...))` for any GraphQL response carrying both `data` and `errors` (e.g. `{data: {viewer: null}, errors: [{message: "Unauthorized", extensions: {code: "UNAUTHENTICATED"}}]}`). Emitted `Graphql<Op>DataSource.call` checks only `data == null`, silently discards `envelope.errors`, and returns `Ok(GetViewerData(viewer: null))`! And if `envelope.data == null` with `envelope.errors.isNotEmpty`, it ignores `envelope.errors` and returns generic `AppFailure.unexpected('GraphQL response carried no data')` instead of mapping via `GraphqlFailureMapper.fromGraphqlErrors(envelope.errors, statusCode: envelope.statusCode)`.
- **Single-PR fix:** Check `if (envelope.hasErrors)` (or `envelope.errors.isNotEmpty`) and map via `GraphqlFailureMapper.fromGraphqlErrors(envelope.errors, statusCode: envelope.statusCode)` when errors are present (and before falling back to `'GraphQL response carried no data'`). Add unit + compiles-clean tests covering partial-error envelopes.

---

### 21. `ErrorMappingConfig` violates `ZFA012` / AGENTS rule 7 (`fromJson`), emits uncompilable `AppFailure.boundaryViolation` calls missing required `violations:`, crashes with `TypeError` on malformed configs, and is unwired
- **Location:** `lib/src/graphql/codegen/error_mapping_config.dart:32-81, 118-140`
- **Symbol:** `ErrorMappingConfig`, `ErrorMappingConfig.fromJson`, `ErrorMappingConfig.toFailureCode`
- **Quoted code:**
  ```dart
  // error_mapping_config.dart:48, 71-74, 133-139
  factory ErrorMappingConfig.fromJson(Map<String, Object?> json) { ...
    perOp[entry.key.toString()] = Map<String, String>.from(entry.value as Map);
  }
  ...
  return refer('AppFailure', SpecUrls.zuraffaCore).property(factory).call(
    [],
    {'message': literalString(resolvedMessage), 'code': literalString(errorTypeName)},
  );
  ```
- **Failure scenario:**
  1. `zuraffa_core`'s `AppFailure.boundaryViolation` (`app_failure.dart:94-99`) declares `required List<FieldViolation> violations`. For `'business'` and `'validation'` categories, `toFailureCode` emits `AppFailure.boundaryViolation(message: ..., code: ...)` without `violations:`, which fails `dart analyze` with `missing_required_argument` (unnoticed because `error_mapping_config_test.dart` only asserts substrings, violating AGENTS rule 15).
  2. Declaring `fromJson` on a hand-written concrete class violates `ZFA012` / AGENTS rule 7.
  3. Non-string values in `global` or non-map entries in `perOperation` crash with raw `TypeError` (`entry.value as Map`, `Map<String, String>.from`) instead of `FormatException`.
  4. `ErrorMappingConfig` has zero callers anywhere in `lib/`.
- **Single-PR fix:** Emit `'violations': literalConstList([], refer('FieldViolation', SpecUrls.zuraffaCore))` on the `boundaryViolation` arm, convert `ErrorMappingConfig` to a `@ZorphyValue()` archetype or replace `fromJson` with a validated `fromZfaConfig(Map<String, Object?>)` factory throwing `FormatException` (matching `TypeMapper.fromZfaConfig`), add a compiles-clean probe test, and wire it into union/operation error mapping (or remove if superseded).

---

### 22. `GraphqlCustomFieldsEmitter` omits `@ZorphyField(wireName: ...)` on rewritten keys and emits `String??` / `dynamic?` on nullable field types
- **Location:** `lib/src/graphql/codegen/graphql_custom_fields_emitter.dart:80-89`
- **Symbol:** `GraphqlCustomFieldsEmitter.emit`
- **Quoted code:**
  ```dart
  // graphql_custom_fields_emitter.dart:80-88
  for (final entry in fields.entries)
    Method(
      (m) => m
        ..name = TypeMapper.fieldName(entry.key)
        ..type = MethodType.getter
        ..returns = refer('${entry.value}?'),
    ),
  ```
- **Failure scenario:**
  1. Unlike `GraphqlEntityEmitter`, no `@ZorphyField(wireName: entry.key)` annotation is emitted when `TypeMapper.wireName(entry.key) != null`. Any snake_case or Dart-keyword Vendure custom field (e.g., `is_featured` → `isFeatured`, `default` → `default$`) decodes from `raw['isFeatured']` / `raw['default$']` instead of `raw['is_featured']` / `raw['default']` and silently returns `null` at runtime.
  2. Configuring `"String?"` or `"dynamic"` in `.zfa.json` emits `String??` / `dynamic?`, failing `dart analyze --fatal-infos`.
- **Single-PR fix:** Emit `@ZorphyField(wireName: ...)` whenever `TypeMapper.wireName(entry.key) != null`, and normalize `entry.value` so `?` is not appended to types already ending in `?` or equal to `dynamic`.

---

### 23. `GraphqlEntityEmitter` emits `@ZorphyEntity(principalKey: #id)` when `id` is `@deprecated`, and both entity & operation emitters ignore `TypeMapper.typeOverrides` for non-scalar types
- **Location:** `lib/src/graphql/codegen/graphql_entity_emitter.dart:48-68, 162-177`; `lib/src/graphql/codegen/graphql_operation_dart_types.dart:15-21`; `lib/src/graphql/mapping/type_mapper.dart:77-81`
- **Symbol:** `GraphqlEntityEmitter.emitObject` / `_named`, `_GraphqlOperationDartTypes._named`, `TypeMapper._namedBase`
- **Quoted code:**
  ```dart
  // graphql_entity_emitter.dart:48, 59-61, 162-176
  final hasId = fields.any((field) => field.name == 'id');
  ...
  for (final field in fields) if (!field.isDeprecated) _Member(...)
  ...
  GraphQLObjectType() || GraphQLInputObjectType() || GraphQLInterfaceType() => '\$${TypeMapper.className(type.name)}',
  // type_mapper.dart:77-81
  String _namedBase(GraphQLType type) {
    final override = typeOverrides[type.name];
    if (override != null) return override;
    if (type is GraphQLScalarType) return _mapScalarName(type.name);
    return type.name; // omits DartTypeNamer.className!
  }
  ```
- **Failure scenario:**
  1. If a schema marks `id: ID! @deprecated`, `hasId` is `true` while the `id` getter is omitted, emitting `@ZorphyEntity(principalKey: #id)` with no `id` getter — Zorphy fails to generate valid code.
  2. `TypeMapper.typeOverrides` (documented as "Any-type overrides; they win over customScalars and built-ins") is completely bypassed for non-scalar types in `GraphqlEntityEmitter._named` and `GraphqlOperationEmitter._named`.
  3. `TypeMapper._namedBase` returns raw `type.name` instead of `DartTypeNamer.className(type.name)` (e.g., `Map` instead of `Map$`) and `TypeMapper.mapType` appends `?` unconditionally to `customScalars` / `typeOverrides` (turning `'String?'` / `'dynamic'` into `'String??'` / `'dynamic?'`).
- **Single-PR fix:** Compute `final activeFields = fields.where((f) => !f.isDeprecated).toList();` before `hasId = activeFields.any((f) => f.name == 'id')`; consult `typeMapper.typeOverrides[type.name]` first in `_named`; use `DartTypeNamer.className(type.name)` in `_namedBase` and avoid double-`?` in `mapType`.

---

### 24. `GraphqlUnionEmitter._variantClass` emits raw `\$$member` instead of `\$${TypeMapper.className(member)}`
- **Location:** `lib/src/graphql/codegen/graphql_union_emitter.dart:248-268`
- **Symbol:** `GraphqlUnionEmitter._variantClass`
- **Quoted code:**
  ```dart
  // graphql_union_emitter.dart:249-264
  final className = '$root\$${DartTypeNamer.className(member)}';
  ...
  ..name = DartTypeNamer.fieldName(member)
  ..type = MethodType.getter
  ..returns = refer('\$$member'),
  ```
- **Failure scenario:** For any union member whose GraphQL name is normalized or reserved-word-escaped by `DartTypeNamer.className` (e.g., `Map` → `$Map$`, `Object` → `$Object$`, `user_error` → `$UserError`), `GraphqlEntityEmitter` generates `$Map$` / `$UserError` and `_decoder` (line 191) calls `Map$.fromWire` / `UserError.fromWire`, but `_variantClass` emits `$Map` / `$user_error` — guaranteed compile error (`undefined_class`).
- **Single-PR fix:** Change line 263 to `..returns = refer('\$${TypeMapper.className(member)}')` and add a union emitter test with a reserved/snake_case member name.

---

### 25. `GraphqlEnumEmitter` and `TypeMapper.enumValue` emit illegal/colliding Dart enum constants (`values`, `index`, `wire`, `toWire`, `fromWire`, `_private`, and keywords)
- **Location:** `lib/src/graphql/codegen/graphql_enum_emitter.dart:118-137`; `lib/src/graphql/mapping/type_mapper.dart:158-167`
- **Symbol:** `GraphqlEnumEmitter._members`, `TypeMapper.enumValue`
- **Quoted code:**
  ```dart
  // graphql_enum_emitter.dart:123-125
  final base = _isDartIdentifier(wire) && !DartTypeNamer.isReserved(wire)
      ? wire
      : DartTypeNamer.fieldName(wire);
  // type_mapper.dart:158-167
  static String enumValue(String graphQLValue) {
    final parts = graphQLValue.toLowerCase().split('_').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return graphQLValue.toLowerCase();
    if (parts.length == 1) return parts.first; // returns 'default', 'new', 'in', 'values', 'index'!
    ...
  }
  ```
- **Failure scenario:**
  1. In `GraphqlEnumEmitter`, any GraphQL enum containing `values`, `index`, `name`, `wire`, `toWire`, `fromWire`, `hashCode`, `runtimeType`, `toString`, or `noSuchMethod` passes `_isDartIdentifier(wire) && !DartTypeNamer.isReserved(wire)` and emits a compile-breaking enum constant (colliding with `Enum.values`, `Enum.index`, `Object` members, or the emitted `final String wire` / `fromWire` / `toWire` members!). A leading-underscore value (`_UNKNOWN`) emits a library-private constant inaccessible to callers.
  2. `TypeMapper.enumValue('DEFAULT')`, `'NEW'`, `'IN'`, `'VALUES'` returns unescaped Dart keywords / reserved enum identifiers `'default'`, `'new'`, `'in'`, `'values'`.
- **Single-PR fix:** Define a dedicated `_reservedEnumMemberNames` set (`values`, `index`, `name`, `wire`, `toWire`, `fromWire`, `hashCode`, `runtimeType`, `toString`, `noSuchMethod`) and escape both those and leading-`_` tokens (e.g., `$name$` / `value$name`) in `GraphqlEnumEmitter._members` and `TypeMapper.enumValue` (plus run `DartTypeNamer.isReserved` in `TypeMapper.enumValue`).

---

### 26. `GraphqlSliceGenerator._closure` fails to exclude non-generated root types (`Query`/`Mutation`) and silently drops unknown `config.typeNames`
- **Location:** `lib/src/graphql/codegen/graphql_slice_generator.dart:98-128, 201-227, 280-289`
- **Symbol:** `GraphqlSliceGenerator.generate`, `_closure`, `_isGenerated`
- **Quoted code:**
  ```dart
  // graphql_slice_generator.dart:100-104, 219-227
  final imports = {
    for (final reference in _memberNames(type))
      if (_isGenerated(reference) && reference != name)
        reference: _relative(path, _typePath(reference)),
  };
  ...
  while (queue.isNotEmpty) {
    final name = queue.removeLast();
    final type = schema.getType(name);
    if (type == null || !included.add(name)) continue;
    queue.addAll(_referencedNames(type));
  }
  ```
- **Failure scenario:**
  1. If any non-root object has a field returning `Query` (standard Relay pattern: `type MutationPayload { query: Query! }`), `_closure` adds `'Query'` to `included` without checking `_isGenerated('Query')` and emits `types/query.dart`. Meanwhile `imports` on `types/mutation_payload.dart` filters out `'Query'` because `_isGenerated('Query') == false`, leaving `$Query` unimported and uncompilable!
  2. Passing a typo in `GraphqlSliceConfig(typeNames: {'Prodcut'})` silently yields zero files instead of throwing `ArgumentError` (unlike `customFields`, which fails closed on line 136).
  3. `_referencedNames` also traverses deprecated fields and field `args` that `GraphqlEntityEmitter` never emits, pulling unreferenced orphan files into narrowed slices.
- **Single-PR fix:** Validate every seed in `config.typeNames` exists in `schema` (throw `ArgumentError` if absent), gate `_closure` BFS additions with `_isGenerated(name)`, and decide consistently whether root-typed fields are omitted or mapped to `Object?` (and use `_memberNames` for closure traversal of objects/interfaces).

