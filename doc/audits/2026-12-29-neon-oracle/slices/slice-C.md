# Slice C Audit Report — `lib/src/core/builder/`

Audited all 62 hand-written Dart files under `lib/src/core/builder/` (15,810 LOC) and verified every finding directly against resolved `zuraffa_core@8.0.0-dev.69`, `zorphy_annotation@3.11.7`, `code_builder@4.13.0`, and this repo's `analysis_options.yaml` (`package:lints/recommended.yaml` + strict modes). All findings below are NEW and non-overlapping with excluded open issues (#2020/#2028, #2055, #2093, #2094, #2095, #2097, #2098, #2100, #2119, #2075).

---

## 1. Architectural Strengths & Design Weaknesses (SWOT Input)

### Strengths
- **Centralized layer contracts & version-gating**: `SpecUrls`, `ZfaReferences`, `kernel_barrels.dart` (semver milestone gates for `zuraffa_core` dev.34/40/51/53/60/68), and deterministic `naming.dart` helpers give emitters a single source of truth for Layer 1/3 URIs and naming rules.
- **Typed spec layer**: `patterns/` (`FormSpec`, `I18nSpec`, `SkinSpec`, `RouteSpec`, `RouterSpec`) and `di_bootstrap_specs.dart` model generator inputs as immutable Zorphy v3 value archetypes rather than untyped maps.
- **Strong lifecycle engineering in core paths**: `DiBootstrapFactory` implements topological module sort, reverse teardown, bounded shared-deadline shutdown draining (`reactionBus -> supervisor -> taskRunner`), and `ZfaContainer` parent-borrow vs child-own adapter disposal; `UseCaseResultBoundary` keeps async phase chains in `Result` space; `DurableUseCaseFactory._requireWireType` proactively blocks `dart:core` `.fromWire()` mistakes.
- **Disciplined modular decomposition**: `part`/`part of` and mixin-chaining splits keep nearly every hand-written emitter under the 500-LOC cap without leaking internal helpers into the public API.

### Design Weaknesses
- **Parallel emitter stacks with drifting contracts**:
  - `UseCaseFactory`/`DurableUseCaseFactory` vs `UseCaseAstEmitter` diverge on phase parameter scope (`stepInput` vs `phaseInput`), allocator strategy (`CodeBuilderFactory.emit` vs `DartEmitter.scoped`), dependency deduplication (`durableGuard`), and template conflict validation.
  - `DiBootstrapFactory` (`ZuraffaBootstrap`) vs `BootstrapAstEmitter` (`AppBootstrap`) diverge on open-failure lock cleanup and task validation.
  - `StoreBindingFactory` vs `RepositoryFactory` diverge on `fromWire` decoding and `ctx.abortFailure` checkpoints.
- **Compiles-clean test blind spots**:
  - `emitted_factory_golden_test.dart:292` faked `User.fromWire` as returning `User` instead of Zorphy v3's `ZorphyBoundaryResult<User>`, masking compile failures in `RepositoryFactory.dataSource`.
  - `UseCaseAstEmitter` compiles-clean tests omit `coreVersion: dev.68+` and `durableGuard`, masking `undefined_identifier: ZorphyWireMode` and `stepInput` bugs.
  - `StoreBindingFactory` lacks any runtime execution test for composite keys with `sync: true`.
  - `RouteFactory` tests check string substrings without running `dart analyze --fatal-infos` under `lints/recommended`.
- **String-level interpolation & heuristic parsing** (compounding #2075): `.contains('=>')` closure detection, raw `$storeType` interpolation bypassing import allocation, and shared file-path stripping applied to font family names.
- **Orphaned dead emitters (338 LOC)**: `lib/src/core/builder/factories/route_navigation_adapter.dart` (`GoRouterNavigationAdapter`, 244 LOC) and `lib/src/core/builder/factories/route_deep_link_buffer.dart` (`ZfaDeepLinkBuffer`, 94 LOC) have **zero callers anywhere in `lib/`** after `#769` moved off `go_router` and re-emitted `ZfaDeepLinkBuffer` in `lib/src/self_host/flutter_navigation_engine.dart`.
- **Layer 1 / Layer 3 bootstrap duplication**: On `zuraffa_core >= dev.68`, `zuraffa_core/zuraffa_core.dart` exports `ZuraffaBootstrap` and `ZfaStartupReport`, yet `di_bootstrap_core_emitters.dart` still emits a second `ZfaStartupReport` and omits `ZfaStartupReport` from its `hide:` list (`di_bootstrap_core_emitters.dart:322-326`), creating `ambiguous_import` whenever a consumer imports both barrels.

---

## 2. Verified High-Confidence New Gaps

### 1. Composite-key `--sync` store data sources and outbox codecs unconditionally crash at runtime (`TypeError` + `key.unsupported`)
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/store_binding_write_emitters.dart:29-39, 81` (`StoreBindingWriteEmitters.save`)
  - `lib/src/core/builder/factories/store_binding_write_emitters.dart:134-141` (`StoreBindingWriteEmitters.patch`)
  - `lib/src/core/builder/factories/store_binding_registration_emitters.dart:159-185` (`StoreBindingRegistrationEmitters.outboxCodec`)
- **Quoted code**:
  ```dart
  // store_binding_write_emitters.dart:81, 32-39 (save)
  final key = $entityType.descriptor.zfaPrincipalKeyOf(entity);
  ...
  await outbox.enqueue(
    key as ${key.type},
    patch,
    requestId: ctx.traceId,
    context: ctx,
  );
  ```
  ```dart
  // store_binding_write_emitters.dart:134-136 (patch)
  final key = $entityType.descriptor.zfaPrincipalKeyOf(prior ?? value) as ${key.type};
  ```
  ```dart
  // store_binding_registration_emitters.dart:159-185 (outboxCodec)
  static final ZfaOutboxCodec<$entityType, ${key.type}> _codec =
      zfaDescriptorOutboxCodec<$entityType, ${key.type}>(
        $entityType.descriptor,
        patchFromWire: $patchType.fromWire,
      );
  ...
  Map<String, Object?> encodeKey(${key.type} key) => _codec.encodeKey(key);
  ```
- **Concrete failure scenario**:
  For any composite-key entity (`@ZorphyEntity(principalKey: [#sellerId, #sku])`), `key.type` is the generated Dart record typedef (`ListingKey` = `({String sellerId, String sku})`). In `zuraffa_core@8.0.0-dev.69`:
  1. `ZfaDescriptorPrincipalKey.zfaPrincipalKeyOf` (`zfa_descriptor_key.dart:47-55`) returns an `UnmodifiableMapView<String, Object?>`, **not** the record typedef. Thus `key as ListingKey` in both `save()` and `patch()` unconditionally throws `TypeError` on every synced write, entering the `catch` rollback path and failing every write.
  2. Even if a `ListingKey` record were passed to `outbox.enqueue`, `<Entity>OutboxCodec.encodeKey(ListingKey key)` delegates to `zfaDescriptorOutboxCodec` → `zfaEncodePrincipalKey(_descriptor, key)` (`zfa_principal_key.dart:187`), which checks `if (key is! Map<String, Object?>) throw _unsupportedPrincipalKey(key);` and unconditionally throws `AppFailure.boundaryViolation(code: 'key.unsupported')` for any Dart record.
- **Single-PR fix approach**:
  - In `StoreBindingWriteEmitters`, keep `zfaPrincipalKeyOf(entity)` / `_storeKey(id)` (the `Map<String, Object?>`) for `adapter.*` calls, and when `key.composite` is true construct the typed record `(${key.components.map((c) => '$c: $target.$c').join(', ')})` for `outbox.enqueue(...)`.
  - In `StoreBindingRegistrationEmitters.outboxCodec`, when `key.composite` is true, emit `encodeKey(${key.type} key)` calling `zfaEncodePrincipalKey($entityType.descriptor, <String, Object?>{${key.components.map((c) => "'$c': key.$c").join(', ')}})` instead of `_codec.encodeKey(key)`.
  - Add a compiles-clean + runtime round-trip test for a composite-key entity with `sync: true` covering `save`, `patch`, and `OutboxCodec.encodeKey`/`decodeKey`.

---

### 2. `Store<Entity>DataSource.save()` and `.patch()` omit the `ctx.abortFailure` checkpoint
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/store_binding_write_emitters.dart:78-91` (`StoreBindingWriteEmitters.save`)
  - `lib/src/core/builder/factories/store_binding_write_emitters.dart:185-199` (`StoreBindingWriteEmitters.patch`)
- **Quoted code**:
  ```dart
  // save (lines 80-83)
  '${sync ? 'final key = $entityType.descriptor.zfaPrincipalKeyOf(entity);\n' : ''}'
  '$previous'
  'final saved = await adapter.upsert(entity);\n'
  ```
  ```dart
  // patch (lines 187-190)
  '$normalize'
  '$prior'
  'final result = await adapter.patch($keyVar, delta);\n'
  ```
  All five sibling methods (`pointRead:33`, `query:100`, `watch:126`, `compareAndSet:257`, `_delete:293`) start with `final abort = ctx.abortFailure; if (abort != null) return Result.err(abort);`.
- **Concrete failure scenario**:
  Calling `save(entity, cancelledCtx)` or `patch(id, delta, expiredCtx)` when `sync: false` (or when `outbox == null` / `delta.isEmpty`) ignores `ctx` completely, writes to durable storage, notifies watchers, and returns `Ok(value)`. When `sync: true` with a live outbox, it mutates durable storage first and only discovers cancellation inside `outbox.enqueue(..., context: ctx)`, forcing an unnecessary write + rollback + watcher notification cycle.
- **Single-PR fix approach**:
  Prepend `final abort = ctx.abortFailure;\nif (abort != null) return Result.err(abort);\n` to both `save()` and `patch()` bodies, and add unit + runtime cancellation tests.

---

### 3. `UseCaseAstEmitter` emits uncompilable durable use cases when `coreVersion >= 8.0.0-dev.68` (`undefined_identifier: ZorphyWireMode`)
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/usecase_ast_emitter.dart:80-89` (`UseCaseAstEmitter.buildLibrary`)
  - `lib/src/core/builder/factories/usecase_ast_emitter.dart:222` (`UseCaseAstEmitter._buildDurableUseCaseClass`)
  - `lib/src/core/builder/factories/usecase_ast_emitter.dart:68-72` (`UseCaseAstEmitter.emit`)
- **Quoted code**:
  ```dart
  // usecase_ast_emitter.dart:80-86
  final importUris = <String>{
    if (spec.isDurable) ...<String>[
      'package:zuraffa_core/durable.dart',
      if (!kernelReexportsZorphyAnnotation(spec.coreVersion))
        SpecUrls.zorphyAnnotation,
    ] else
      'package:zuraffa_core/runtime.dart',
  ```
  ```dart
  // usecase_ast_emitter.dart:222 (coreVersion not threaded)
  if (_usesIdentityFields(spec)) identityWireValue(),
  ```
  ```dart
  // usecase_ast_emitter.dart:252, 315, 327, 360 & usecase_ast_templates.dart:199
  '$outputType.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()'
  ```
- **Concrete failure scenario**:
  Verified in `zuraffa_core@8.0.0-dev.69`: `lib/zuraffa_core.dart` exports `package:zorphy_annotation/zorphy_annotation.dart`, while `lib/durable.dart` does **not**. When `UseCaseAstEmitter.emit` receives `isDurable: true` and `coreVersion: '8.0.0-dev.68'` (or `dev.69`), `buildLibrary` drops `SpecUrls.zorphyAnnotation` and imports only `package:zuraffa_core/durable.dart`. Because `emit()` uses `DartEmitter.scoped()` (`Allocator.simplePrefixing()`), even when `identityFields` is non-empty, `identityWireValue()` allocates a **prefixed** `import 'package:zorphy_annotation/zorphy_annotation.dart' as _i1;` for `_i1.ZorphyWireEncodable` — leaving every bare `ZorphyWireMode.strict` reference unresolved (`undefined_identifier`). With `identityExpression`, `zorphy_annotation` is omitted completely, failing with the same compile error.
- **Single-PR fix approach**:
  For `spec.isDurable && kernelReexportsZorphyAnnotation(spec.coreVersion)`, import `SpecUrls.zuraffaCore` (or retain `SpecUrls.zorphyAnnotation` if staying on `durable.dart`); pass `coreVersion: spec.coreVersion` to `identityWireValue(coreVersion: spec.coreVersion)`; and emit with an unprefixed allocator (`CodeBuilderFactory.emit`) so `ZorphyWireEncodable` does not emit a redundant `_i1`-prefixed duplicate import. Add compiles-clean tests with `coreVersion: zuraffaCoreVersion()` for both `identityFields` and `identityExpression`.

---

### 4. `UseCaseAstTemplates._guardedPhaseExecute` binds `(phaseInput, runtime)` instead of documented `(stepInput, runtime)` and ignores custom phase wire codecs
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/usecase_ast_templates.dart:145-207` (`UseCaseAstTemplates._guardedPhaseExecute`)
  - Contract: `lib/src/core/builder/factories/usecase_template_specs.dart:122-125` (`UseCaseDurableGuardSpec.idempotencyKeyTemplate`)
- **Quoted code**:
  ```dart
  // usecase_template_specs.dart:122-125
  /// A Dart expression evaluated in the phase scope (`stepInput`, `runtime`)
  /// answering the idempotency request id; null uses `runtime.idempotencyKey()`.
  final String? idempotencyKeyTemplate;
  ```
  ```dart
  // usecase_ast_templates.dart:177-203
  final journal = guard.journalFirst
      ? '''final journal = await $wal.appendWire(
          intentName: '${phase.inputType.trim()}',
          wirePayload: phaseInput.toWire(),
          ...
  return '''(phaseInput, runtime) async {
    $journal
    final outcome = await ${idempotency.name}.executeOnce<$outputType>(
      requestId: $requestId,
      context: runtime.context,
      encode: (value) => value.toWire(),
      decode: (wire) => $outputType.fromWire(
        wire,
        mode: ZorphyWireMode.strict,
      ).getOrThrow(),
  ```
- **Concrete failure scenario**:
  1. Any `UseCaseEmissionSpec` supplying `idempotencyKeyTemplate: 'stepInput.orderId'` (matching `UseCaseDurableGuardSpec`'s doc, `durable_dda_plugin_readers_helpers.dart:7`, and `durable_usecase_helpers.dart:344`) emits `(phaseInput, runtime) async { ... requestId: stepInput.orderId ... }` -> **compile error (`undefined_identifier: stepInput`)**.
  2. Any `DurablePhaseSpec` declaring custom `encodeInputExpression`, `encodeOutputExpression`, or `decodeOutputExpression` has all three silently ignored by `_guardedPhaseExecute`, which hardcodes `phaseInput.toWire()`, `(value) => value.toWire()`, and `$outputType.fromWire(...)` -> **compile error** on any non-default wire type.
- **Single-PR fix approach**:
  Rename the outer lambda parameter in `_guardedPhaseExecute` to `stepInput` (matching `DurableUseCaseFactory`) and invoke `_wrapClosure` for `phase.encodeInputExpression`, `phase.encodeOutputExpression`, and `phase.decodeOutputExpression` (defaulting only when null). Add unit + compiles-clean tests covering `stepInput.<field>` and custom phase codecs under `durableGuard`.

---

### 5. Substring `.contains('=>')` in `UseCaseAstEmitter` misclassifies expressions containing inner lambdas and block-bodied closures
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/usecase_ast_emitter.dart:437-450` (`UseCaseAstEmitter._wrapClosure`)
  - `lib/src/core/builder/factories/usecase_ast_templates.dart:133-141` (`UseCaseAstTemplates._phaseExecuteSource`)
- **Quoted code**:
  ```dart
  // usecase_ast_emitter.dart:441-443
  if (expressionOrClosure.contains('=>')) {
    return CodeExpression(Code(expressionOrClosure));
  }
  ```
  ```dart
  // usecase_ast_templates.dart:135-138
  final trimmed = phase.executeExpression.trim();
  final source = trimmed.contains('=>')
      ? trimmed
      : '(phaseInput, runtime) async => $trimmed';
  ```
- **Concrete failure scenario**:
  1. **Body expression with inner lambda**: `identityExpression: "<String, Object?>{'ids': input.items.map((e) => e.id).toList()}"` passes `UseCaseAstValidator`, then `_wrapClosure` sees `'=>` and emits a bare `Map` literal as `extractIdentity:` instead of `(input) => ...` -> **compile error (`argument_type_not_assignable`)**. Same failure occurs for any `decode*Expression`/`encode*Expression`/`executeExpression` containing `.map((e) => ...)`, `.where((e) => ...)`, etc.
  2. **Block-bodied closure**: `executeExpression: '(phaseInput, runtime) async { return await repo.save(phaseInput, runtime.context); }'` contains no `=>`, so `_phaseExecuteSource` double-wraps it into `(phaseInput, runtime) async => (phaseInput, runtime) async { ... }` -> **compile error (`return_of_invalid_type`)** returning a closure instead of `Future<Result<O, AppFailure>>`.
- **Single-PR fix approach**:
  Replace `.contains('=>')` with a shared analyzer AST helper using `parseString(content: 'final _e = $source;', throwIfDiagnostics: false)` that checks whether the top-level initializer expression (unwrapping parentheses) is an `ast.FunctionExpression`. Wrap iff it is not a top-level `FunctionExpression`.

---

### 6. ZFA009 custom `identityExpression` validator falsely rejects non-`input` closure parameters and nested empty maps, while allowing named-argument `input:` bypasses
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/identity_expression_inspector.dart:16-56` (`IdentityExpressionAstInspector`)
  - `lib/src/core/builder/factories/usecase_ast_validator.dart:250-316` (`UseCaseAstValidator._validateCustomIdentityExpression`)
- **Quoted code**:
  ```dart
  // usecase_ast_validator.dart:270-281
  final inspector = IdentityExpressionAstInspector();
  body.accept(inspector);
  inspector.nonDeterministicConstructs.addAll(
    scanIdentityDeterminism(
      body,
      intentParamNames: const <String>{'input'},
    ).map((finding) => finding.token),
  );
  ```
  ```dart
  // identity_expression_inspector.dart:16-43
  @override
  void visitExpressionFunctionBody(ast.ExpressionFunctionBody node) {
    _inspectReturnedExpression(node.expression);
    super.visitExpressionFunctionBody(node);
  }
  ...
  @override
  void visitSimpleIdentifier(ast.SimpleIdentifier node) {
    if (node.name == 'input' && !_isPropertyAccessRightSide(node)) {
      referencesInput = true;
    }
    super.visitSimpleIdentifier(node);
  }
  ```
- **Concrete failure scenarios**:
  1. **False positive on valid closure parameter**: `identityExpression: "(order) => <String, Object?>{'id': order.id}"` is rejected with `ZFA009: extractIdentity does not reference input` because `'input'` is hardcoded instead of inspecting the inner `FunctionExpression`'s formal parameters. If the parameter is named `ctx`/`context`, `scanIdentityDeterminism` also misclassifies `ctx.deadline` as ephemeral runtime context.
  2. **False positive on inner empty set/map**: `visitExpressionFunctionBody` visits every nested lambda in the AST, so `(input) => {'id': input.id, 'tags': input.tags.map((t) => <String>{}).toList()}` sets `returnsEmptyMap = true` and fails ZFA009.
  3. **False negative (ZFA009 bypass)**: `_isPropertyAccessRightSide` only excludes `PrefixedIdentifier`/`PropertyAccess`, not `ast.Label` (named argument labels). Therefore `"{'id': helper(input: 1)}"` sets `referencesInput = true` and passes ZFA009 despite never referencing the `input` parameter, collapsing distinct tasks onto one static `taskId`.
- **Single-PR fix approach**:
  Unwrap any top-level `ast.FunctionExpression` in `_validateCustomIdentityExpression` to extract its actual formal parameter names (defaulting to `{'input'}` for bare map expressions), pass that set to both `IdentityExpressionAstInspector` and `scanIdentityDeterminism`, stop checking `returnsEmptyMap` inside nested `FunctionExpression` nodes, and exclude `ast.Label` parents from `referencesInput`.

---

### 7. `DurableUseCaseFactory.durableUseCase` emits duplicate fields and constructor parameters when `durableGuard` overlaps declared `dependencies`
- **Location & Symbol**:
  - `lib/src/core/builder/factories/durable_usecase_factory.dart:155-197` (`DurableUseCaseFactory.durableUseCase`)
- **Quoted code**:
  ```dart
  final guardFields = <String, String>{
    if (durableGuard != null)
      dependencyFieldName('ZfaIdempotencyStore'): 'ZfaIdempotencyStore',
    if (durableGuard != null && durableGuard.journalFirst)
      dependencyFieldName('ZfaWalJournal'): 'ZfaWalJournal',
  };
  final fields = <Field>[
    for (final entry in injected.entries) Field(...),
    for (final entry in guardFields.entries) Field(...),
  ];
  final constructor = Constructor(
    (c) => c
      ..requiredParameters.add(...)
      ..requiredParameters.addAll([
        for (final name in injected.keys) Parameter(...),
        for (final name in guardFields.keys) Parameter(...),
      ]),
  );
  ```
- **Concrete failure scenario**:
  `UseCaseFactory.useCase` fixed this exact defect for `ZfaStore` in `#1171` (`usecase_factory.dart:97-112`), but `DurableUseCaseFactory.durableUseCase` never deduplicates `guardFields` against `injected`. Whenever a durable use case with `durableGuard` also lists `ZfaIdempotencyStore` or `ZfaWalJournal` in `dependencies` (e.g., because a phase also uses it, or matching `UseCaseAstEmitter`'s spec convention), the emitted class declares `final ZfaIdempotencyStore _zfaIdempotencyStore;` and `this._zfaIdempotencyStore` twice -> **compile error (`duplicate_definition`)**.
- **Single-PR fix approach**:
  Skip entries in `guardFields` whose field name already exists in `injected` (throwing `ZfaMisuseError` if the existing dependency has an incompatible type), mirroring `#1171`, and add a regression test.

---

### 8. `DurableFanOut` (`_fanOutExecute`) crashes on nullable/void `ChildOutput`, leaks `ZfaPool` without `try/finally`, and omits the phase `try/catch` boundary
- **Location & Symbol**:
  - `lib/src/core/builder/factories/durable_fan_out_helpers.dart:77-186` (`_fanOutExecute`)
- **Quoted code**:
  ```dart
  // Lines 90, 159, 179 (all three concurrency/partialFailures paths)
  committed[entry.key] = outcome.valueOrNull!;
  ```
  ```dart
  // Lines 95-118 & 125-166 (no try/finally around pool.close(), no try/catch around phase)
  final pool = ZfaPool(${fanOut.concurrency});
  ...
  await pool.close();
  return $aggregate;
  ```
- **Concrete failure scenario**:
  1. For any fan-out child task whose `ChildOutput` is nullable (`Receipt?`) or `void`, a succeeding `Ok(null)` hits `outcome.valueOrNull!` and throws `TypeError: Null check operator used on a null value` at runtime.
  2. Unlike `_executeExpression` (`durable_usecase_helpers.dart:217-228`), `_fanOutExecute` has no `try { ... } on AppFailure / on Object` conversion to `Result.err(...)` and no `try/finally` around `await pool.close()`. If `childMapMethod(stepInput)` or the aggregating `executeMethod(...)` throws, the raw exception escapes the phase (breaking the kernel's retry/compensation contract) and leaks the `ZfaPool`.
- **Single-PR fix approach**:
  Pattern-match `switch (outcome) { case Ok(:final value): committed[...] = value; case Err(:final failure): ... }`, guard `pool.close()` with `try { ... } finally { await pool.close(); }`, and wrap `_fanOutExecute`'s body in the same `try / on AppFailure / on Object` boundary used by `_executeExpression`. Add runtime tests for nullable `ChildOutput` and throwing `childMapMethod`/`aggregate`.

---

### 9. `RepositoryFactory.dataSource` emits uncompilable `Entity.fromWire(raw)` calls against real Zorphy v3 entities and omits pre-abort + error handling in `watch()`
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/repository_factory.dart:60-89` (`RepositoryFactory.dataSource`)
  - `lib/src/core/builder/factories/repository_factory.dart:173-190` (`RepositoryFactory._streamOverride`)
- **Quoted code**:
  ```dart
  // repository_factory.dart:60-89
  'return Result.ok($entityType.fromWire(raw));'
  'return Result.ok(rows.map($entityType.fromWire).toList());'
  'raw == null ? null : $entityType.fromWire(raw),'
  ```
  ```dart
  // repository_factory.dart:179-189 (_streamOverride)
  await for (final rows in backend.watch(query)) {
    final abort = ctx.abortFailure;
    if (abort != null) {
      yield Result<List<$entityType>, AppFailure>.err(abort);
      return;
    }
    yield Result<List<$entityType>, AppFailure>.ok(
      rows.map($entityType.fromWire).toList(),
    );
  }
  ```
- **Concrete failure scenario**:
  1. Every Zorphy v3 `@ZorphyEntity` generates `static ZorphyBoundaryResult<Entity> fromWire(Map<String, Object?> raw, ...)` (verified in `form_patterns.zorphy.dart:52`, `di_bootstrap_compiles_clean_test.dart:102`). `RepositoryFactory.dataSource` never calls `.getOrThrow()` (or matches `BoundaryOk`/`BoundaryErr`), so every emitted `Remote/Local/InMemory<Entity>DataSource` fails `dart analyze` with 6 compile errors (`ZorphyBoundaryResult<E>` is not assignable to `E`; `List<ZorphyBoundaryResult<E>>` is not assignable to `List<E>`). This slipped past CI only because `emitted_factory_golden_test.dart:292` faked `static User fromWire(Object? raw)`.
  2. `_streamOverride` (`watch()`) does not check `ctx.abortFailure` before subscribing to `backend.watch(query)` (so an already-cancelled context still subscribes and hangs until an event arrives) and has no `try / on Object catch` around `await for` or wire decoding (so backend stream errors and boundary violations escape as raw stream errors instead of `yield Result.err(AppFailure.from(error, stackTrace))`).
- **Single-PR fix approach**:
  Emit `$entityType.fromWire(raw).getOrThrow()` (and `rows.map((row) => $entityType.fromWire(row).getOrThrow()).toList()`), update `emitted_factory_golden_test.dart` to use the real `ZorphyBoundaryResult<User>` signature, and add an initial `ctx.abortFailure` check plus `try / on Object catch` in `_streamOverride`.

---

### 10. `ServiceFactory.provider` runs `ctx.throwIfCancelled()` outside `try` (leaking uncaught `ZfaContextAbortedException`) and fails to map async stream errors/cancellations onto `Stream<Result<O, AppFailure>>`
- **Location & Symbol**:
  - `lib/src/core/builder/factories/service_factory.dart:80-120` (`ServiceFactory._providerMethod`)
- **Quoted code**:
  ```dart
  ServiceReturnKind.stream => Method(
    ...
      ..body = Code(
        'ctx.throwIfCancelled();\n'
        'try {\n'
        '  return backend.${spec.name}($callArgs);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Stream.error(_failure(error, stackTrace));\n'
        '}',
      ),
  ),
  ServiceReturnKind.future => Method(
    ...
      ..modifier = MethodModifier.async
      ..body = Code(
        'ctx.throwIfCancelled();\n'
        'try {\n'
        '  final value = await backend.${spec.name}($callArgs);\n'
        '  return Result.ok(value);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result.err(_failure(error, stackTrace));\n'
        '}',
      ),
  ),
  ```
- **Concrete failure scenario**:
  1. `ctx.throwIfCancelled()` throws `ZfaContextAbortedException` (`zfa_context.dart:270-275`). Because it executes *before* `try`: a cancelled/expired/over-budget `ctx` rejects a `Future<Result<O, AppFailure>>` method with an uncaught `ZfaContextAbortedException` (violating the `Result`-channel contract upheld by `RepositoryFactory._override`), and throws **synchronously** out of a `Stream<Result<O, AppFailure>>` method before any stream is returned.
  2. On the `stream` branch, (a) a synchronous backend throw emits `Stream.error(_failure(...))` onto the stream error channel instead of `Stream.value(Result.err(_failure(...)))`, (b) asynchronous errors emitted by `backend.${spec.name}($callArgs)` bypass the synchronous `try/catch` completely and escape unmapped as raw SDK exceptions, and (c) mid-stream cancellation of `ctx` is never checked.
- **Single-PR fix approach**:
  For `future`, replace `ctx.throwIfCancelled();` with `final abort = ctx.abortFailure; if (abort != null) return Result.err(abort);` inside/before `try`. For `stream`, emit an `async*` bridge checking `ctx.abortFailure` before subscribing and before each yielded event, wrapping `await for` in `try / on Object catch` and yielding `Result.err(_failure(error, stackTrace))`. Add behavioral tests with cancelled `ZfaContext` and throwing/erroring backends.

---

### 11. `RouteFactory` emits invalid `'//tab'` paths on root tab shells, lint-failing `final _guard`, broken nested tab shells, and unchecked `AppComposition` collisions
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/route_factory.dart:234-258` (`RouteFactory._destination`)
  - `lib/src/core/builder/factories/route_factory.dart:290-303` (`RouteFactory._redirect`)
  - `lib/src/core/builder/factories/route_factory.dart:69-76, 176-226` (`RouteFactory._providers`, `_compositionClass`)
- **Quoted code**:
  ```dart
  // route_factory.dart:235-245
  if (route.isTabShell) {
    final tabs = route.tabs
        .map((tab) {
          final tabPath = tab.path.startsWith('/')
              ? tab.path
              : '${route.path}/${tab.path}';
          return _destinationEntry(tab, notFoundRoute, pathExpression: "'$tabPath'", type: 'ZfaTabDestination');
        })
        .join('\n');
  ```
  ```dart
  // route_factory.dart:291-295
  if (route.guards.isNotEmpty)
    'final _guard = ${route.className}Guard($guardArgument);\n'
  ```
- **Concrete failure scenarios**:
  1. **Broken root tab paths**: A root tab shell (`path: '/'`) with relative tab `path: 'home'` emits `path: '//home'` (and trailing-slash shells like `'/app/'` emit `'/app//home'`), which never matches `'/home'`.
  2. **`--fatal-infos` lint failure on every guarded route**: `final _guard = ...` violates `no_leading_underscores_for_local_identifiers` (active in `package:lints/recommended.yaml` and `package:flutter_lints/flutter.yaml`).
  3. **Nested tab shell compile error**: `_flatten` recursively adds nested tab shells to `AppComposition` as `TabShell Function(ZfaTabShellNavigator)`, but `_destination` unconditionally emits `_destinationEntry(tab, ...)` which reads `composition.nestedShell` as a getter (compile error) and drops all nested tabs.
  4. **`AppComposition` member collisions**: Guard getters (`_lowerCamel(guard)`) and route members (`_viewMember(route)`) share one namespace with no collision check, and `_providers` silently drops duplicate `_viewMember` entries even when their `hasParameters`/`isTabShell` signatures conflict.
- **Single-PR fix approach**:
  Normalize tab path concatenation (`final base = route.path == '/' ? '' : route.path.replaceFirst(RegExp(r'/+$'), '');`), rename `final _guard` to `final guard`, explicitly reject nested tab shells (if unsupported by `ZfaTabDestination`) and `AppComposition` member/signature collisions with `ZfaMisuseError`, and add a compiles-clean test with `package:lints/recommended.yaml`.

---

### 12. `DurableStorageFactory._applyMethod` decodes outbox rows via `ZfaOutboxEntry.fromWire` instead of `zfaDecodeOutboxEntry`, bricking open on legacy pre-retry rows
- **Location & Symbol**:
  - `lib/src/core/builder/factories/durable_storage_engine_emitters.dart:354` (`_DurableStorageEngineEmitters._applyMethod`)
- **Quoted code**:
  ```dart
  // durable_storage_engine_emitters.dart:354
  final appliedEntry = ZfaOutboxEntry.fromWire(wire).getOrThrow();
  ```
  Compare `durable_storage_engine_emitters.dart:338` (`zfaDecodeTaskRecord(wire).getOrThrow()`) and `zuraffa_core@8.0.0-dev.69/lib/src/durable/sync/zfa_sync_outbox.dart:68-78`:
  ```dart
  /// A [ZfaOutboxStorage] backend decodes its rows through this function instead
  /// of the generated `fromWire`...
  ZorphyBoundaryResult<ZfaOutboxEntry> zfaDecodeOutboxEntry(
    Map<String, Object?> wire,
  ) => wire.containsKey('attemptCount')
      ? ZfaOutboxEntry.fromWire(wire)
      : ZfaOutboxEntry.fromWire(<String, Object?>{...wire, 'attemptCount': 0});
  ```
- **Concrete failure scenario**:
  Opening a persisted `JsonlDurableStorage` or `SqliteDurableStorage` containing any outbox row written before retry metadata (`attemptCount`) was introduced throws `BoundaryErr` inside `_replay()`, failing `open()` with `AppFailure.storage(code: 'storage.corrupt_record')` and locking the app out of its queued local patches.
- **Single-PR fix approach**:
  Replace `ZfaOutboxEntry.fromWire(wire).getOrThrow()` with `zfaDecodeOutboxEntry(wire).getOrThrow()` (already exported by `package:zuraffa_core/durable.dart`) and add a replay test with a legacy outbox row omitting `attemptCount`.

---

### 13. Emitted `DurableStorageFactory` backends mask `SQLITE_FULL` in `_sqliteRewriteBody`, fail to seal `committed` in `commit()`, and corrupt `_terminalOrder` on mid-eviction I/O failure
*(All three are outside #2093, #2095, #2097, #2098, #2119.)*
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/durable_storage_rewrite_emitters.dart:416-421` (`_DurableStorageRewriteEmitters._sqliteRewriteBody`)
  - `lib/src/core/builder/factories/durable_storage_task_emitters.dart:283-286, 315-321` (`commit`, `compactExpired`)
  - `lib/src/core/builder/factories/durable_storage_task_emitters.dart:165-177` (`compactCompletedBefore`)
- **Quoted code**:
  ```dart
  // durable_storage_rewrite_emitters.dart:416-421
  } on Object {
    _db.execute('ROLLBACK TO durable_rewrite');
    _db.execute('RELEASE durable_rewrite');
    rethrow;
  }
  ```
  ```dart
  // durable_storage_task_emitters.dart:283-286 (commit)
  await _append('idem', 'upsert', record.requestId, record.toWire());
  _idempotency[record.requestId] = record;
  ```
  ```dart
  // durable_storage_task_emitters.dart:169-175 (compactCompletedBefore)
  for (final taskId in toEvict) {
    await _append('task', 'evict', taskId, const <String, Object?>{});
    _tasks.remove(taskId);
    _checkpoints.removeWhere((key, _) => key.startsWith('$taskId|'));
  }
  _terminalOrder.removeRange(0, evictCount);
  ```
- **Concrete failure scenarios**:
  1. When SQLite auto-rolls back the savepoint on `SQLITE_FULL`/`SQLITE_IOERR` during `compactThrough`/`compactDelivered`, `_db.execute('ROLLBACK TO durable_rewrite')` throws `SqliteException: no such savepoint`, masking the real storage failure (unlike `_migrateMethod` at `durable_storage_engine_emitters.dart:142-151`, which specifically wrapped it in `try/on Object {}`).
  2. Unlike `InMemoryIdempotencyStorage.commit` (`zfa_idempotency_store.dart:161`: `record.copyWith(status: ZfaIdempotencyStatus.committed)`), durable `commit()` writes `record` as-is: a caller passing an `inFlight` record leaves it unsealed on disk (causing `unsafe` replays to fail with `InterruptedFailure`). Likewise, `compactExpired` (`line 317`) skips committed records with `completedAtMillis == null`, whereas `InMemoryIdempotencyStorage.compactExpired` evicts them so they cannot leak forever.
  3. If `_append('task', 'evict', ...)` throws midway through `toEvict` in `compactCompletedBefore`, earlier tasks were already evicted from disk and `_tasks`, yet `_terminalOrder.removeRange(0, evictCount)` is skipped, leaving ghost IDs in `_terminalOrder` (separate from #2095's checkpoint prefix collision).
- **Single-PR fix approach**:
  Wrap `ROLLBACK TO`/`RELEASE durable_rewrite` in `try/on Object {}`; seal `final committed = record.copyWith(status: ZfaIdempotencyStatus.committed);` in `commit()` and match `completedAt == null || completedAt < beforeMillis` in `compactExpired()`; track `var evicted = 0;` and remove `_terminalOrder.removeRange(0, evicted)` in `finally` inside `compactCompletedBefore`.

---

### 14. `BootstrapAstEmitter` (`AppBootstrap.open`) leaks the single-owner storage lock on factory/registration failure and allows duplicate/reserved field collisions
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/bootstrap_ast_emitter.dart:138-213` (`BootstrapAstEmitter._validateTasks`)
  - `lib/src/core/builder/factories/bootstrap_ast_emitter.dart:414-465` (`BootstrapAstEmitter._openMethod`)
- **Quoted code**:
  ```dart
  // bootstrap_ast_emitter.dart:421-462
  declareFinal('storage').assign(storageExpression.awaited).statement,
  ...
  for (final task in tasks)
    declareFinal(task.param).assign(refer(task.factory).call([refer('runner')])).statement,
  refer(className).property('_').call(...).returned.statement,
  ```
- **Concrete failure scenarios**:
  1. **Permanent single-owner lock leak**: When `AppBootstrap.open(file, ...)` opens `SqliteDurableStorage` or `JsonlDurableStorage` and any `create<Task>(runner)` factory or `register<Task>DurableTask(...)` inside `AppBootstrap._(...)` throws, `storage.close()` is never invoked — leaking the file handle, OS lock, and loopback owner socket so every subsequent `AppBootstrap.open(file, ...)` fails with `AppFailure.storage(code: 'storage.lock_held')`.
  2. **Compile errors on parameter/field collisions**: `_validateTasks` only deduplicates `taskName`. Two tasks with the same `parameterName`/`useCaseType`, or any task whose `resolvedParameterName` is `'storage'`, `'registry'`, `'runner'`, `'owner'`, `'ownerId'`, `'file'`, or `'registerTasks'`, emit duplicate class fields, constructor parameters, or local variables -> **compile error (`duplicate_definition`)**.
- **Single-PR fix approach**:
  Wrap post-`open` setup in `_openMethod` with `try { ... } on Object { await storage.close(); rethrow; }` when `takesFile` is true; in `_validateTasks`, track `seenParams`/`seenFactories` and reject collisions with reserved names via `ArgumentError.value`.

---

### 15. `UseCasePatterns.typeReference` and `CommonPatterns.copyWithMethod` emit invalid Dart (`String??`, dropped function/generic params, rejected records, raw analyzer throws)
- **Locations & Symbols**:
  - `lib/src/core/builder/patterns/usecase_patterns.dart:142-271` (`UseCasePatterns.typeReference`, `_referenceOf`)
  - `lib/src/core/builder/patterns/common_patterns.dart:68-87` (`CommonPatterns.copyWithMethod`)
- **Quoted code**:
  ```dart
  // usecase_patterns.dart:147, 206-271
  final unit = parseString(content: 'typedef _T = $normalized;').unit; // throwIfDiagnostics defaults to true!
  ...
  case NamedType():
    final name = annotation.name.lexeme; // drops annotation.importPrefix
  case GenericFunctionType():
    return FunctionType((b) => b
      // drops annotation.typeParameters!
      ..requiredParameters.addAll([
        for (final parameter in annotation.parameters.parameters)
          if (parameter.type != null && ...) // silently drops untyped params!
  default:
    throw ZfaMisuseError('"$annotation" is not a supported Dart type', ...); // rejects RecordTypeAnnotation!
  ```
  ```dart
  // common_patterns.dart:73-79
  Parameter((b) => b..name = field.name..named = true..type = refer('${field.type}?'))
  ```
- **Concrete failure scenarios**:
  1. `UseCasePatterns.typeReference` (used by `UseCaseShellField`/`UseCaseShellParameter`/`UseCaseEntrySpec`):
     - Any Dart 3 record type (e.g., composite key `({String sellerId, String sku})`) throws `ZfaMisuseError`.
     - Any generic function type (`T Function<T>(T value)`) drops `<T>` and emits `T Function(T)` -> **compile error (`undefined_class: T`)**.
     - Any untyped function parameter (`void Function(event)`) is silently deleted, emitting `void Function()` (wrong arity -> **compile error**).
     - Invalid type syntax throws an uncaught `ArgumentError` from analyzer's `parseString` instead of reaching the `ZfaMisuseError` guard on line 151.
  2. `CommonPatterns.copyWithMethod` on any already-nullable `PatternField(name: 'note', type: 'String?')` emits `String?? note` -> **parse error / `unnecessary_question_mark`** (violating AGENTS.md rule 2).
- **Single-PR fix approach**:
  In `UseCasePatterns.typeReference`, pass `throwIfDiagnostics: false` and check `parsed.errors.isNotEmpty`; support `RecordTypeAnnotation` (via `RecordType`), preserve `GenericFunctionType.typeParameters` and `NamedType.importPrefix`, and reject or map untyped function parameters explicitly instead of dropping them. In `CommonPatterns.copyWithMethod`, emit `field.type.endsWith('?') ? field.type : '${field.type}?'`.

---

### 16. Conflicting use-case templates are silently ignored (with `unused_import`), and non-identical `storeFreshness.storeType` fails to allocate its import
- **Locations & Symbols**:
  - `lib/src/core/builder/factories/usecase_ast_validator.dart:151-168` (`UseCaseAstValidator.validateStructural`)
  - `lib/src/core/builder/factories/usecase_ast_emitter.dart:80-118` (`buildLibrary`, `_buildStandardUseCaseClass`)
  - `lib/src/core/builder/factories/usecase_factory.dart:78-96` (`UseCaseFactory.useCase`)
  - `lib/src/core/builder/factories/usecase_result_boundary.dart:206-244` (`freshnessBoundaryBody`)
- **Quoted code**:
  ```dart
  // usecase_ast_emitter.dart:86, 113-116
  if (spec.storeFreshness != null) 'package:zuraffa_core/durable.dart',
  ...
  if (spec.streaming != null) return _buildStreamingUseCaseClass(spec);
  if (spec.storeFreshness != null) {
    return _buildFreshnessUseCaseClass(spec);
  }
  ```
  ```dart
  // usecase_result_boundary.dart:210, 220 (raw string interpolation, no refer/allocator)
  final storeType = spec.storeType ?? outputType;
  ...
  final cached = $storeField.read<$storeType>($storeType.descriptor, key);
  ```
- **Concrete failure scenarios**:
  1. Setting both `streaming` and `storeFreshness` on `UseCaseEmissionSpec` passes `UseCaseAstValidator.validateStructural`, silently ignores `storeFreshness`, and still emits `import 'package:zuraffa_core/durable.dart';` -> **fails `dart analyze --fatal-infos` with `unused_import`**. Similarly, in `UseCaseFactory.useCase`, passing both `phases` and `streaming`/`storeFreshness` silently drops `phases` instead of throwing `ZfaMisuseError`.
  2. When `UseCaseStoreFreshnessSpec.storeType` differs from `outputType`, `$storeType` is interpolated into raw `Code(...)` without passing `refer(storeType, typeImports[storeType])` to the allocator. In `UseCaseFactory.useCase`, the library never imports `storeType` -> **compile error (`undefined_identifier` / `undefined_class`)**.
- **Single-PR fix approach**:
  Reject conflicting template combinations in both `UseCaseAstValidator.validateStructural` (`streaming && storeFreshness`, `isDurable && (streaming || storeFreshness)`, `!isDurable && durableGuard`) and `UseCaseFactory.useCase` (`phases.isNotEmpty && (streaming != null || storeFreshness != null)`). Emit `freshnessBoundaryBody` via `Code.scope((a) => ...)` using `a(refer(storeType, typeImports[storeType]))` so the allocator imports `storeType`.

---

### 17. `skinFontFamilyConstantName` applies file-extension stripping to font family names, truncating dotted names
- **Location & Symbol**:
  - `lib/src/core/builder/patterns/skin_patterns.dart:260-285` (`skinFontFamilyConstantName`, `_identifierWords`)
- **Quoted code**:
  ```dart
  String skinFontFamilyConstantName(String family) {
    final words = _identifierWords(family);
    final name = words.isEmpty ? 'font' : _camelCase(words);
    final guarded = _needsPrefix(name) ? 'asset${_upperFirst(name)}' : name;
    return '${guarded}FontFamily';
  }
  ...
  final dot = last.lastIndexOf('.');
  final stem = dot > 0 ? last.substring(0, dot) : last;
  ```
- **Concrete failure scenario**:
  `_identifierWords` strips everything after the last `.` (designed for file extensions like `.png`). Reusing it on font family names truncates `'M.Plus'` to `'mFontFamily'` and collapses versioned families `'Inter 4.0'` and `'Inter 4.1'` both to `'inter4FontFamily'`, causing silent loss/collision in `AppAssets`.
- **Single-PR fix approach**:
  Add `bool stripExtension = true` to `_identifierWords` and pass `stripExtension: false` (and skip `assets/` prefix stripping) from `skinFontFamilyConstantName`, with unit tests for dotted font names (`'Inter 4.0'`, `'M.Plus'`).

