# Slice D Deep Audit Report (`lib/src/make/`, `lib/src/dda/`, `lib/src/app/`, `lib/src/core/{catalog,generation,errors,context,transaction,plugin_system,ast}`)

## 1. Architectural Strengths & Design Weaknesses (SWOT Input)

### Strengths
- **Pure-plan / atomic-transaction architecture**: Every emitter in `make/`, `dda/`, and `app/` plans immutable `FileOperation` batches against a `FileSystem` seam rather than writing directly to `dart:io`, enabling in-memory testing, `--dry-run`, `--check` sandboxing, and receipt generation (`GenerationTransaction`, `BuildPipeline.plan`).
- **Consistent `code_builder` + `dart_style` emission**: Output libraries are assembled structurally (`CodeBuilderFactory.emit`, `XraySeamFactory`, `AppCompositionFactory`) with deterministic sorting across imports, operations, catalog sections, and file lists.
- **Unified error ergonomics (`ZfaMisuseError`)**: Requiring a non-null `fixHint` at construction time enforces actionable diagnostics across DDA, external-plugin, and make surfaces.
- **Single-source probe table in `XraySeamFactory`**: Deriving extension registration, `XrayProbeSet`, and `XrayProbeSet.extensions` from one `_probes` list prevents registration/name drift; gating all install/hook side effects inside `assert(() { ... }())` ensures release AOT tree-shaking.

### Design Weaknesses
- **Multiple parallel type/import/package-config resolvers with diverging semantics**: Slice D implements **three** independent AST + `package_config.json` import resolvers (`TypeLibraryResolver`, `_PortScope` in `port_spec_resolver.dart`, and `TypeImportResolver` in `durable_type_syntax.dart`). Each re-implements `package_config.json` parsing and file walking with different bugs (e.g., `_PortScope` skips `ExportDirective`s; `TypeImportResolver` fails on generic/nullable types and forgets local shadowing; `PackageConfigLookup` misses `YamlException` and scheme checks).
- **Split-brain grammar validation in `plugin_from_step*.dart` and `AppManifest`**: Some spec parsers validate strictly with `_relativePath` / `_identifierValue` / `CliUsageException` (exit 2), while sibling parsers use raw `as String?`/`as bool?`/`as int?` casts (uncaught `TypeError`, exit 1), skip `_relativePath`, or silently drop spec payloads (`theme`, `form`, `browser_rpc`).
- **String-slicing & regex over Dart syntax where AST nodes already exist**: `port_spec_resolver.dart` (`_typeOf`), `durable_dda_plugin_readers_helpers.dart` (`indexOf('Result<')`, `indexOf('Map<')`), `pubspec_merge.dart` (line-regex YAML patching), and `plugin_from_step_ui_specs.dart` (`_typeName` regex) all fail on valid Dart/YAML constructs that the analyzer/YAML AST already parses cleanly.
- **Lossy `AstScanner` literal model conflating "absent" with "unparsed"**: Returning `null` for unsupported AST expressions (`SimpleIdentifier`, `PrefixExpression`, `PrefixedIdentifier`) makes downstream validators (`DurableDdaPlugin`, `CacheDdaPlugin`) treat malformed or bare-identifier arguments as *omitted*, silently dropping user intent or bypassing `< 1` guards.
- **Registry vs. dispatcher contract drift**: `zfaDefaultRegistry()` (backing `zfa catalog --json`), `pluginFromStep` (backing `zfa make`), and the actual `ZuraffaCodegenPlugin` subclasses are maintained as separate manual lists with no structural invariant binding them together.

---

## 2. Verified NEW Gaps (High-Confidence, Zero Overlap with Open Issues)

### 1. X-Ray `zfaXrayQueryStoreJson` `orderBy` crashes at runtime with `TypeError` on EVERY concrete `ZorphyEntityDescriptor<T>` (same contravariant collapse as #1867), silently drops invalid `orderBy` fields, and `and`/`or` filters silently drop malformed entries
- **Location**: `lib/src/app/xray_wire_helpers.dart:135-146` (`XrayWireHelpers._compareRecordsHelper` -> `_compareRecords`), `lib/src/app/xray_wire_helpers.dart:48-53` (`XrayWireHelpers._matchesHelper` -> `_matches`)
- **Quoted code**:
  ```dart
  // xray_wire_helpers.dart:135-143
  'for (final sort in sorts) {\n'
  "  final pointer = sort['field'];\n"
  '  if (pointer is! String) continue;\n'
  '  final field = descriptor.fieldByPath(pointer);\n'
  '  if (field == null) continue;\n'
  '  final order = _compareValues(\n'
  '    field.getValue?.call(a),\n'
  '    field.getValue?.call(b),\n'
  '  ) ?? 0;\n'
  ```
  ```dart
  // xray_wire_helpers.dart:48-53
  '  final matches = filters\n'
  '      .whereType<Map<String, Object?>>()\n'
  '      .map((filter) => _matches(descriptor, record, filter));\n'
  "  return op == 'and'\n"
  '      ? matches.every((match) => match)\n'
  '      : matches.any((match) => match);\n'
  ```
- **Concrete failure scenario**:
  1. Register any concrete entity descriptor (e.g., `ZorphyEntityDescriptor<Product>`, whose `Field<Product, V>.getValue` has runtime type `V Function(Product)`), seed >= 2 records, and query with `orderBy: [{"field": "/price"}]`. Because `descriptor` has static type `ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>`, evaluating `field.getValue` triggers Dart's covariant-return check against `Object? Function(ZorphyEntityBase<Object?>)?` and **throws `TypeError: type '(Product) => double' is not a subtype of type '((ZorphyEntityBase<Object?>) => Object?)?'`**, turning every sorted query on a real store into `xray.internal`.
  2. Even for a base-typed descriptor, runtime enum values from `field.getValue` do not implement `Comparable<Object>` (unlike wire strings from `toWire(record)[field.name]` used by `_matches`), so sorting by enum fields is a silent no-op; unknown/non-string `orderBy.field` silently `continue` instead of raising `boundaryViolation`.
  3. In `_matches`, `{"op": "and", "filters": ["bad"]}` silently drops `"bad"` via `.whereType<Map<String, Object?>>()`, leaving an empty iterable where `every(...)` returns `true` and matches **every record in the store**.
- **Single-PR fix**: In `_compareRecords`, validate `pointer` and `field` up front (throwing `AppFailure.boundaryViolation(code: 'xray.request.orderBy')` like `_matches`), read wire values via `descriptor.toWire(a)[field.name]` / `descriptor.toWire(b)[field.name]` (cached per record before `records.sort`), and validate every element of `and`/`or` `filters` is a `Map<String, Object?>` (throwing `xray.request.where`). Add concrete-descriptor `orderBy` + malformed `and`/`or` cases to `test/app/xray_seed_concrete_regression_test.dart` and `test/app/xray_wire_helpers_test.dart`.

---

### 2. X-Ray `zfaXrayDispatchIntentJson` crashes with `JsonUnsupportedObjectError` on every synchronous `ZfaSyncUseCase` (`Result<T, AppFailure>`), silently swallows `Err(AppFailure)` from async `ZfaUseCase`s, and `zfaXrayRegisterUiHook` drops hooks registered before `zfaXrayInstall`
- **Location**: `lib/src/app/xray_probe_emitter.dart:211-232` (`XrayProbeEmitter._dispatchProbe` -> `zfaXrayDispatchIntentJson`), `lib/src/app/xray_extension_registrar_emitter.dart:173-176` (`XrayExtensionRegistrarEmitter._registerHook` -> `zfaXrayRegisterUiHook`)
- **Quoted code**:
  ```dart
  // xray_probe_emitter.dart:211-232
  '  final outcome = binding.dispatch(intent);\n'
  '  if (outcome is Future<Object?>) {\n'
  '    unawaited(\n'
  '      outcome.then<void>(\n'
  '        (_) {},\n'
  '        onError: (Object error, StackTrace stack) {\n'
  '          state.lastDispatchFailure = \'\$error\';\n'
  '        },\n'
  '      ),\n'
  '    );\n'
  '    return <String, Object?>{\n'
  "      'intent': name,\n"
  "      'accepted': true,\n"
  "      'pending': true,\n"
  '    };\n'
  '  }\n'
  '  return <String, Object?>{\n'
  "    'intent': name,\n"
  "    'accepted': true,\n"
  "    'data': outcome,\n"
  '  };\n'
  ```
  ```dart
  // xray_extension_registrar_emitter.dart:173-176
  'assert(() {\n'
  '  _state?.ui = hook;\n'
  '  return true;\n'
  '}());',
  ```
- **Concrete failure scenario**:
  1. Per `ZFA006` and `xray_extension_registrar_emitter.dart:73-76`, every Zuraffa use case returns `Result<T, AppFailure>` or `Future<Result<T, AppFailure>>`. For any synchronous `ZfaSyncUseCase`, `outcome` is an `Ok`/`Err` instance; `_guard` calls `jsonEncode({'intent': name, 'accepted': true, 'data': outcome})`, which throws `JsonUnsupportedObjectError` (because `Result` has no `toJson`), returning `xray.internal` even when the use case succeeded.
  2. For any asynchronous `ZfaUseCase`, failures resolve cleanly to `Result.err(failure)` (they do not throw). `outcome.then((_) {}, onError: ...)` discards `Err(failure)` without updating `state.lastDispatchFailure`, so `describe` reports `lastDispatchFailure: null` on failed dispatches.
  3. If `zuraffa_ui`'s overlay mounts before `zfaXrayInstall` finishes (e.g., `runApp` starts while async `boot()` is pending), `_state?.ui = hook` silently drops `hook` because `_state` is `null`; every subsequent `tree`/`diff`/`ui.act`/`ui.query` fails with `xray.ui.unavailable`.
- **Single-PR fix**: Unwrap `Result<Object?, AppFailure>` in both sync and async branches (encode `Ok.value` via `ZorphyWireEncodable.toWire()` / JSON-safe primitives and surface `Err.error.toWire()` on sync or record `state.lastDispatchFailure = failure.message` on async); also reject non-Map non-null `request['arguments']` with `boundaryViolation`. In `xray_state_emitter.dart` + `xray_extension_registrar_emitter.dart`, keep a `_pendingUiHook` field applied in `zfaXrayInstall` and cleared in `zfaXrayClearUiHook`.

---

### 3. `DurableDdaPlugin.companionOperations` emits an absolute `FileOperation.path` under `DefaultFileSystem`, breaking deterministic receipts, duplicate-op detection, and causing `zfa make dda.durable --check` to overwrite live user source files
- **Location**: `lib/src/dda/plugins/durable/durable_dda_plugin.dart:442-448` (`DurableDdaPlugin.companionOperations`), `lib/src/dda/compiler/build_pipeline.dart:80-97` (`BuildPipeline.plan`)
- **Quoted code**:
  ```dart
  // durable_dda_plugin.dart:442-448
    return [
      FileOperation.append(
        path: origin,
        previousContent: existing,
        content: '\n\n$toAppend',
      ),
    ];
  ```
  ```dart
  // build_pipeline.dart:83-97
    // The scanner's origins are the backend's own paths (absolute under a
    // rooted filesystem), so the directory they are made relative to must be
    // resolved the same way. Operation paths stay session-relative.
    final dispatch = DecoratorDispatcher(plugins).dispatch(
      scanned,
      outputDir: context.fileSystem.resolve(context.outputDir),
    );
    ...
      ...dispatch.companionOperations,
  ```
- **Concrete failure scenario**: `FileOperation.path` is contracted as session-relative (`lib/src/core/transaction/file_operation.dart:93`). Under `DefaultFileSystem(root: projectRoot)`, `AstScanner.scanDirectory` stores the absolute OS path in `node.origin` (`/Users/alice/app/lib/src/tasks/order.dart`). When a `@ZfaDurableTask` has a private `@ZfaPhase` method, `companionOperations` emits `FileOperation.append(path: '/Users/alice/app/lib/src/tasks/order.dart', content: '\n\n$toAppend')`.
  1. Running `zfa make dda.durable --check` executes `p.join(sandbox.path, operation.path)` (`check_sandbox.dart:93`), which in `package:path` ignores `sandbox.path` when the second argument is absolute and **overwrites the live user file `/Users/alice/app/lib/src/tasks/order.dart` with only `\n\n$toAppend`** during a read-only `--check`.
  2. On commit, `ReceiptWriter` hashes the machine-specific absolute path into `.zfa/receipts/` (violating determinism / AGENTS.md rule 3), and `GenerationTransaction.validate` cannot detect a duplicate operation targeting the same file via a relative path.
- **Single-PR fix**: Pass `sessionRoot` (or `outputDir` + relative `context.outputDir`) into `companionOperations` — or normalize `companionOperations` paths to session-relative POSIX paths inside `BuildPipeline.plan` via `p.posix.joinAll(p.split(p.relative(op.path, from: context.fileSystem.resolve('.'))))` when `p.isAbsolute(op.path)`. Add a rooted `DefaultFileSystem` test verifying every `BuildPlan.operations` path is session-relative.

---

### 4. `AstScanner` silently drops bare identifiers, negative literals, prefixed annotations, and extra positional args — silently discarding documented `phaseWrapper: trackPhase` and bypassing `version < 1` / `concurrency < 1` validation; `DurableDdaPlugin` silently drops wrong-typed `compensate`/`children`
- **Location**: `lib/src/dda/compiler/ast_scanner.dart:131, 143-152, 209-238, 294`; `lib/src/dda/plugins/durable/durable_dda_plugin.dart:170-176, 330-356`; `lib/src/dda/plugins/durable/durable_dda_plugin_readers_helpers.dart:115-124, 138-145`
- **Quoted code**:
  ```dart
  // ast_scanner.dart:131, 147, 209-223
  final name = annotation.name.name; // 'zfa.ZfaDurableTask' for prefixed imports!
  ...
  final value = _literalValue(argument.argumentExpression); // never decodes SimpleIdentifier!
  ...
  Object? _plainLiteralValue(Expression expression) => switch (expression) {
    BooleanLiteral(value: final value) => value,
    ...
    // No PrefixExpression (-1), no SimpleIdentifier, no PrefixedIdentifier!
    _ => null,
  };
  ```
  ```dart
  // durable_dda_plugin.dart:330-344 (expects DecoratorIdentifier that _argumentsFrom NEVER produces!)
  static String? _readPhaseWrapper(String task, Object? value) {
    if (value == null) return null;
    if (value is String) { ... }
    else if (value is DecoratorIdentifier) { name = value.name; }
    // fixHint: "phaseWrapper: 'trackPhase' or phaseWrapper: trackPhase"
  ```
  ```dart
  // durable_dda_plugin_readers_helpers.dart:138-145
  DecoratorSymbol? _symbol(Object? value) =>
      value is DecoratorSymbol ? value : null;
  List<DecoratorSymbol> _symbols(Object? value) => <DecoratorSymbol>[
    if (value is List)
      for (final element in value)
        if (element is DecoratorSymbol) element,
  ];
  ```
- **Concrete failure scenario**:
  1. `@ZfaDurableTask(name: 'Sync', identity: [#id], phaseWrapper: trackPhase)` — literally the syntax documented in `_readPhaseWrapper`'s own fixHint — decodes `phaseWrapper` to `null` (because `_argumentsFrom` calls `_literalValue`, not `_invocationArguments`), so `_readPhaseWrapper` returns `null` and **silently emits a task with no wrapper** (and `phaseWrapper: _private` bypasses the private-name error).
  2. `@ZfaDurableTask(name: 'Sync', version: -1, identity: [#id])` or `@ZfaPhase(name: 'a', concurrency: -2)` parses `-1`/`-2` as `PrefixExpression`, which `_plainLiteralValue` decodes to `null`, bypassing `version < 1` and `concurrency < 1` checks and silently defaulting to `1`.
  3. `@zfa.ZfaDurableTask(...)` or `@zfa.ZfaRoute(...)` under a prefixed import (`import '...dart' as zfa;`) has `annotation.name.name == 'zfa.ZfaDurableTask'`, silently skipping the entire class/phase.
  4. `@ZfaPhase(compensate: 'undo')`, `@ZfaPhase(compensate: undo)` (missing `#`), or `@ZfaPhase(children: ['childMap'])` silently drops compensation/fan-out via `_symbol`/`_symbols` returning `null`/`[]` instead of throwing `ZfaMisuseError`.
  5. Multiple positional args in `_argumentsFrom`/`_invocationArguments` overwrite `result['positional']`, and `_fieldsOf` (`ast_scanner.dart:294`) falls back to `'dynamic'` for untyped fields.
- **Single-PR fix**: In `AstScanner`: strip prefix on `PrefixedIdentifier` in `_decoratorsOf`; decode unary `-`/`+` `PrefixExpression` on int/double literals in `_plainLiteralValue`; decode `SimpleIdentifier` to `DecoratorIdentifier` (and preserve distinction between explicit `null` literal vs unsupported expression) in `_argumentsFrom`; stop falling back to `'dynamic'` in `_fieldsOf` (use `''` like `_methodsOf`). In `DurableDdaPlugin`: validate non-null `compensate`, `compensatePending`, and `children` elements strictly (throwing `ZfaMisuseError` when not `DecoratorSymbol`, matching `identity:`).

---

### 5. `DurableDdaPlugin` + `TypeImportResolver` drops imports for generic/nullable phase types, ignores local-type shadowing, and emits uncompilable code for private `children:`, static `@ZfaPhase`, named-parameter phases, and non-`String` fan-out keys
- **Location**: `lib/src/dda/plugins/durable/durable_type_syntax.dart:253-311` (`TypeImportResolver.uriFor`, `_uriFor`), `lib/src/dda/plugins/durable/durable_dda_plugin_readers.dart:51-180, 226-247` (`_readPhase`, `_typeImportsFor`), `lib/src/dda/plugins/durable/durable_dda_plugin.dart:416-434` (`companionOperations`), `lib/src/dda/plugins/durable/durable_dda_plugin_readers_helpers.dart:87-109` (`_childTypes`)
- **Quoted code**:
  ```dart
  // durable_type_syntax.dart:253-256, 291-292
  static final RegExp _simpleName = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');
  String? uriFor(String type) => _uriFor(type, 'type');
  ...
  String? _uriFor(String name, String kind) {
    if (!_simpleName.hasMatch(name)) return _prefixedUriFor(name);
  ```
  ```dart
  // durable_dda_plugin_readers.dart:91-99, 159-175
  final committedArgs = mapOpen < 0 ? const <String>[] : splitTopLevel(...);
  if (committedArgs.length != 2 || committedArgs.last.trim() != childTypes.output) // never checks committedArgs.first == 'String'
  ...
  if (parameterCount != 2 && !threadsTaskInput) { ... } // never checks isStatic, isNamed, isOptional, or parameters[1].type
  ```
- **Concrete failure scenario**:
  1. A `@ZfaDurableTask` phase using a custom codec with a generic or nullable imported type (e.g., `Future<Result<List<OrderItem>, AppFailure>>` or `Receipt?`, where `OrderItem`/`Receipt` is imported from `../models/order_item.dart`): `_typeImportsFor` passes `'List<OrderItem>'` to `resolver.uriFor`, which fails `_simpleName` and returns `null`, falling back to `sourceUri` (`my_task.dart`). `../models/order_item.dart` is never imported -> **`undefined_class: OrderItem` compile error**. Also, unlike `functionUriFor` (line 266), `uriFor` never checks `_declares(origin, ...)` before scanning `imports`, so a locally-declared type shadowing an import imports the wrong library.
  2. A fan-out phase declaring a private child-map method `children: [#_childTasks]` passes `_readPhase`, but `companionOperations` (`durable_dda_plugin.dart:416-420`) only wraps `execute`, `compensate`, and `compensatePending`, emitting `_myTask._childTasks(stepInput)` in another library -> **`undefined_method` compile error**.
  3. Static `@ZfaPhase` / `compensate` / `compensatePending` / `children` methods, and 2-parameter `@ZfaPhase` methods with named/optional parameters (`run(In input, {required ZfaPhaseRuntime runtime})`) pass `_readPhase` and emit uncompilable calls.
  4. `_childTypes` (`durable_dda_plugin_readers_helpers.dart:87-109`) throws an uncaught `StateError('unbalanced type arguments in "String"')` on `Map<ZfaTask<A, B>, String>` instead of `ZfaMisuseError`, and `committedMapType` accepts `Map<int, ChildOut>` (missing `committedArgs.first.trim() != 'String'`).
- **Single-PR fix**: Decompose phase types via `UseCasePatterns.namedTypesIn(type)` inside `_typeImportsFor` and check `_declares(origin, name, ...)` first in `TypeImportResolver.uriFor` (also use `UseCasePatterns.typeReference` in `DurableUseCaseFactory`). Refuse `isStatic` / named / optional parameters on phase/compensate/child methods, wrap or refuse private `childMapMethod` in `companionOperations`, and validate `Map<String, ...>` via parsed `NamedType` AST in `_childTypes` / `_readPhase`.

---

### 6. `DecoratorDispatcher` & built-in DDA plugins emit duplicate classes on repeated annotations, silently collide on same-named classes across files, and emit backslash imports on Windows
- **Location**: `lib/src/dda/compiler/decorator_dispatcher.dart:57-62, 161-171` (`DdaPlugin.originImport`, `DecoratorDispatcher.dispatch`), `lib/src/dda/plugins/cache/cache_dda_plugin.dart:33-34`, `lib/src/dda/plugins/di/di_dda_plugin.dart:45-46`, `lib/src/dda/plugins/middleware/middleware_dda_plugin.dart:46-48`, `lib/src/dda/plugins/route/route_dda_plugin.dart:30`, `lib/src/dda/compiler/build_pipeline.dart:124-156`
- **Quoted code**:
  ```dart
  // decorator_dispatcher.dart:57-62
  String? originImport(DecoratorAST node, String outputDir) {
    final origin = node.origin;
    if (origin == null) return null;
    final relative = p.relative(origin, from: outputDir);
    return p.posix.joinAll(p.posix.split(relative));
  }
  ```
  ```dart
  // cache_dda_plugin.dart:33-34 (identical pattern in di_dda_plugin.dart:45-46)
  @override
  List<Spec> emitAllFor(DecoratorAST node, String annotation) =>
      annotation == _firstHandled(node) ? <Spec>[emit(node)] : const <Spec>[];
  ```
- **Concrete failure scenario**:
  1. On Windows, `p.relative(origin, from: outputDir)` returns `domain\repo.dart`; `p.posix.split(relative)` does not split on `\`, so `originImport` emits `import 'domain\repo.dart';` (invalid Dart URI; compare with `p.posix.joinAll(p.split(relative))` in `type_library_resolver.dart:396`).
  2. Any repeated decorator on one class (`@Cacheable(ttl: 10) @Cacheable(ttl: 20)`, `@Repository() @Repository()`, `@Retry() @Retry()`, `@ZfaRoute(path: '/a') @ZfaRoute(path: '/b')`) invokes `emitAllFor` twice with the same `decorator.name`, matching `_firstHandled(node)` both times and emitting two duplicate class definitions (`FooCache`, `FooDiBinding`, `FooRetryMiddleware`, `FooRoute`) in the same file (`duplicate_definition`).
  3. Two classes with the same name in different subdirectories (e.g., `a/home_view.dart` and `b/home_view.dart`, or two `@ZfaDurableTask(name: 'Sync')` classes in one directory) emit duplicate top-level symbols into the same output file in `BuildPipeline._assemble` with no diagnostic.
- **Single-PR fix**: Use `p.split(relative)` in `originImport`. Deduplicate matched annotation names per `(node, plugin)` in `DecoratorDispatcher.dispatch` (or fail closed with `ZfaMisuseError` on duplicate same-name annotations), and check for duplicate top-level emitted `Spec` names per output file in `BuildPipeline._assemble` (raising `ZfaMisuseError` naming both origins).

---

### 7. `PortSpecResolver` fails on barrel-exported supertypes (including `zuraffa_core`), corrupts function-typed & annotated formal parameters, and emits invalid Dart for operator members
- **Location**: `lib/src/make/port_spec_resolver.dart:214-233` (`_PortScope.resolve`), `lib/src/make/port_spec_resolver.dart:364-400` (`_ownMembersOf`), `lib/src/make/port_spec_resolver.dart:448-467` (`_typeOf`)
- **Quoted code**:
  ```dart
  // port_spec_resolver.dart:221-232
  for (final directive in unit.directives.whereType<ImportDirective>()) {
    if (directive.prefix?.name != prefix) continue;
    ...
    for (final imported in unitsAt(target)) {
      final shape = _shapeNamed(imported, name, target);
      if (shape != null) return shape;
    }
  }
  ```
  ```dart
  // port_spec_resolver.dart:448-466
  String? _typeOf(FormalParameter parameter) {
    final name = parameter.name;
    if (name == null) return null;
    final source = parameter.toSource();
    final end = name.offset - parameter.offset;
    ...
    var type = source.substring(0, end).trim();
    for (final modifier in const ['required ', 'covariant ', 'final ', 'const ', 'var ']) {
  ```
- **Concrete failure scenario**:
  1. **Barrel re-exports**: If `abstract interface class MyPort implements ZfaPlatformPort` (or any supertype imported via `package:zuraffa_core/zuraffa_core.dart` or an app barrel with `export 'src/...'`), `_PortScope.resolve` only inspects `imported.declarations` and never follows `ExportDirective`s. `_membersOf` returns `null`, so `zfa make mock:MyPort` silently misclassifies `MyPort` as an entity and generates `MockMyPortDataSource` + synthesizes `entity:MyPort` instead of `FakeMyPort`.
  2. **Function-typed & annotated parameters**: For `Future<Result<void, AppFailure>> run(void onProgress(int count), ZfaContext ctx);`, `_typeOf` slices before `onProgress` and returns `'void'`, dropping `(int count)` and emitting `void onProgress` (compile error). For `Future<Result<void, AppFailure>> send(@deprecated String id, ZfaContext ctx);`, `@deprecated` is not stripped and lands inside `TypeReference` (compile error).
  3. **Operators**: `_ownMembersOf` checks `isGetter` and `isSetter`, but never `member.isOperator`. An `operator [](String key)` becomes `PortMemberKind.method` with `name: '[]'`, causing `FakePortEmitter` to emit syntactically invalid `@override ... [](...)` and `_[]Script`.
- **Single-PR fix**: Follow `ExportDirective` chains (respecting `show`/`hide` combinators and a visited set) in `_PortScope.resolve`. Replace `_typeOf`'s substring slice with AST-based extraction over `SimpleFormalParameter` (`type?.toSource()`), `DefaultFormalParameter` (`parameter`), and `FunctionTypedFormalParameter` (synthesizing `<returnType> Function<typeParams>(<params>)<question>`). Handle or explicitly refuse `member.isOperator` in `_ownMembersOf`.

---

### 8. `pluginFromStep` leaves `browser_rpc` defaults dead (crashing bare `zfa make browser_rpc`), silently discards `theme`/`form` specs, omits `_relativePath` on `entity.path`, rejects nullable `VpcIntent.resultType`, truncates fractional `frameBudget` to `0`, and throws raw `TypeError` on mistyped specs
- **Location**:
  - `lib/src/make/plugin_from_step_wiring.dart:123-128, 159-221, 270-282` (`pluginFromStep`, `_browserRpcSpec`, `_browserRpcArguments`, `defaultSpecFor`)
  - `lib/src/make/plugin_from_step_entities.dart:177-186` (`_outputPath`)
  - `lib/src/make/plugin_from_step_ui_specs.dart:263-264, 418-420` (`_positiveInt`, `_typeName`)
  - `lib/src/make/plugin_from_step_agents.dart:85-165` (`_intentsFrom`, `_agentToolPack`, `_useCaseSpec`)
- **Quoted code**:
  ```dart
  // plugin_from_step_wiring.dart:123-128, 159-164
  case 'form':
    return FormPlugin(spec: FormSpec(entity: _requireTarget(step)));
  ...
  case 'theme':
    return ThemePlugin(spec: const ThemeSpec());
  ...
  BrowserRpcSpec _browserRpcSpec(MakeStep step) {
    final capability = step.target ?? _trimmed(step.spec['capability']) ?? 'Example';
    final rawMethods = step.spec['methods']; // never calls _mergeDefaults(step)!
  ```
  ```dart
  // plugin_from_step_entities.dart:177-186
  String? _outputPath(Object? raw, MakeStep step) {
    if (raw == null) return null;
    final path = '$raw';
    if (!path.endsWith('.dart')) { throw CliUsageException(...); }
    return path; // no _relativePath check!
  }
  ```
  ```dart
  // plugin_from_step_ui_specs.dart:263-264, 418-420
  int _positiveInt(MakeStep step, String key, Object? raw, int fallback) =>
      _positiveNumber(step, key, raw, fallback.toDouble()).toInt();
  final RegExp _typeName = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*(<[A-Za-z0-9_,<>? ]+>)?$');
  ```
- **Concrete failure scenario**:
  1. `zfa make browser_rpc:MyBrowser` (no `--spec`) ignores `defaultSpecFor`'s `'browser_rpc'` entry (lines 270-282) because `_browserRpcSpec` reads `step.spec` instead of `_mergeDefaults(step)` -> fails immediately with `ZfaMisuseError: the declaration names no methods`. Non-List `methods`/`arguments` are silently dropped.
  2. `zfa make theme --spec '{"tokens": {"primary": "int"}}'` silently drops `tokens` and always emits an empty `$ZfaThemeSpec` with zero fields; `zfa make form:Order --spec '{"debounceMs": 500}'` silently drops debounce.
  3. `zfa make entity:Product --spec '{"path": "../../outside.dart"}'` bypasses `_relativePath` (unlike every other path field in `plugin_from_step`), allowing path traversal and unnormalized Windows backslashes. (`entityPath` and `goldenDirectory` also skip `_relativePath`.)
  4. `zfa make state:Product --spec '{"intents": [{"name": "FindProduct", "resultType": "Product?"}]}'` fails with exit 2 because `_typeName` disallows trailing `?` on top-level nullable types.
  5. `zfa make test:Home --spec '{"screenPath":"a.json","registryPath":"b.dart","frameBudget":0.5}'` silently truncates `0.5` to `frameBudget = 0`.
  6. Passing mistyped JSON values (`{"kind": 123}`, `{"version": "2"}`, `{"replaySafe": "true"}`, `{"tools": {}}`) in `usecase`, `entity`, or `agent_tools` crashes with uncaught `TypeError` (exit 1 + stack trace) instead of `CliUsageException` (exit 2), and `usecase` accepts `version: 0` / `-1`.
- **Single-PR fix**: Call `_mergeDefaults(step)` in `_browserRpcSpec` and reject non-List `methods`/`arguments`; wire `tokens` into `ThemePlugin` and `debounceMs` into `FormPlugin`; route `_outputPath`, `entityPath`, and `goldenDirectory` through `_relativePath`; allow trailing `\??` in `_typeName`; require `raw is int && raw > 0` in `_positiveInt`; replace raw `as` casts with typed helpers throwing `CliUsageException` and enforce `version >= 1`.

---

### 9. `runMake` capability closure drops `principalKey`/`fields` when synthesizing `entity:` steps, drops `force` from `GenerationContext`, and `declaredEntityPayload` falls back to an unrelated entity and misses `FieldDeclaration`s
- **Location**: `lib/src/make/make_runner.dart:89-92, 351-372` (`runMake`, `_withCapabilityClosure`), `lib/src/make/plugin_from_step_entities.dart:124-160` (`declaredEntityPayload`, `_specGetterFields`)
- **Quoted code**:
  ```dart
  // make_runner.dart:89-92
  final context = GenerationContext.create(
    root: root,
    options: GenerationOptions(dryRun: dryRun), // missing force: force
  );
  // make_runner.dart:351-372
  final carried = <String, Object?>{
    for (final key in const ['outputRoot', 'feature', 'entityPath', 'intentsPath', 'usecaseRoot'])
      if (step.spec.containsKey(key)) key: step.spec[key],
    if (provider == 'state' && step.spec.containsKey('intents'))
      'intents': step.spec['intents'],
  };
  ```
  ```dart
  // plugin_from_step_entities.dart:124-130, 152-157
  final info = resolved.firstWhere(
    (candidate) => candidate.entityName == target,
    orElse: () => resolved.first, // grabs UNRELATED entity in same file!
  );
  ...
  for (final member in declaration.body.members) {
    if (member is MethodDeclaration && member.isGetter) { ... } // misses FieldDeclaration!
  }
  ```
- **Concrete failure scenario**:
  1. Running `zfa make repository:Order --spec '{"store": true, "sync": true, "principalKey": "sku", "fields": {"sku": "int"}}'` (or a composite key `["sellerId", "sku"]`) in a fresh project synthesizes `entity:Order` with default `id: String` because `carried` does not forward `principalKey`/`fields` to `provider == 'entity'`. The emitted `OrderRepository`/`OrderDataSource` (`int` or `OrderKey`) does not compile against the synthesized `Order` (`String id`, no `OrderKey` typedef).
  2. Running `runMake(..., force: true)` leaves `context.force == false`, so plugins checking `context.force` (`BuildPipeline.plan` via `DdaMakePlugin`) never see `--force` (and non-create operations do not inherit `force`).
  3. If a library defines `@ZorphyEntity() abstract class $Order` alongside a non-Zorphy class `class OrderSummary`, `declaredEntityPayload(..., 'OrderSummary')` falls back via `orElse: () => resolved.first` and returns `Order`'s `principalKey`/`fields` as if they belonged to `OrderSummary`. And if `$Order` declares `final String sku;` fields (as Zorphy archetypes in this repo do) and its `.zorphy.dart` part isn't generated yet, `_specGetterFields` ignores `FieldDeclaration`s (and `part` units) and returns `{}`.
- **Single-PR fix**: Pass `force: force` in `GenerationOptions`; forward `principalKey` and `fields` in `carried` when `provider == 'entity'` and `declaredPayload` is empty; in `declaredEntityPayload`, return `const {}` if no `EntityIntrospection` matches `target`, and inspect both `MethodDeclaration.isGetter` and non-static `FieldDeclaration` across the library and its `part` units in `_specGetterFields`.

---

### 10. Catalog / Registry / `pluginFromStep` drift: `dda.durable` is dispatchable from `zfa make` but absent from `zfaDefaultRegistry()` / `zfa catalog`, while `skin.composite` and `skin.vocabulary` are completely orphaned
- **Location**: `lib/src/core/plugin_system/default_registry.dart:49-91` (`zfaDefaultRegistry`), `lib/src/make/plugin_from_step_wiring.dart:131-145` (`pluginFromStep`), `lib/src/plugins/skin/vocabulary/composite_scaffolder.dart:18`, `lib/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart:23`
- **Quoted code**:
  ```dart
  // plugin_from_step_wiring.dart:131, 145
  case 'dda.durable':
    ...
    return DdaMakePlugin(plugin: DurableDdaPlugin());
  ```
  *(Absent from `zfaDefaultRegistry()` in `default_registry.dart:49-91`, along with `CompositeScaffolder` (`skin.composite`) and `VocabularySchemaExporter` (`skin.vocabulary`).)*
- **Concrete failure scenario**: `zfa catalog --json` and the `zuraffa_catalog` MCP tool build exclusively from `zfaDefaultRegistry()`. An agent inspecting the catalog never discovers `dda.durable`, even though `zfa make dda.durable` is the official consumer route (`dda_make_plugin.dart`), and `make_runner._order` assigns `dda.durable` the unranked fallback `1 << 20`. Meanwhile, `CompositeScaffolder` and `VocabularySchemaExporter` are concrete `ZuraffaCodegenPlugin` subclasses that cannot be discovered in the catalog or invoked via `zfa make`.
- **Single-PR fix**: Register `DdaMakePlugin(plugin: DurableDdaPlugin())` in `zfaDefaultRegistry()`, decide and wire (or remove) `skin.composite` and `skin.vocabulary`, and add a contract test asserting `zfaDefaultRegistry().plugins.map((p) => p.id)` matches the wired cases in `pluginFromStep`.

---

### 11. `mergeAppPubspec` misplaces dependencies under the next section's leading comment, rejects `dependencies: {} # comment` / `dependencies: null`, and corrupts YAML with leading `---` or spaced/quoted keys
- **Location**: `lib/src/app/pubspec_merge.dart:53, 86, 104-119, 146-188` (`mergeAppPubspec`, `_sections`)
- **Quoted code**:
  ```dart
  // pubspec_merge.dart:86, 104-118
  lines.insert(0, 'name: $composedName');
  ...
  final header = lines[section.header];
  final rest = header.substring(header.indexOf(':') + 1).trim();
  final inline = rest.startsWith('#') ? '' : rest;
  if (inline == '{}') {
    lines[section.header] = '${section.key}:';
  } else if (inline.isNotEmpty) {
    throw FormatException('cannot merge into the inline "${section.key}: $inline" section');
  }
  var at = section.end;
  while (at > section.header + 1 && lines[at - 1].trim().isEmpty) {
    at--;
  }
  lines.insertAll(at, additions);
  ```
- **Concrete failure scenario**:
  1. On a standard Flutter `pubspec.yaml` (`dependencies:\n  flutter:\n    sdk: flutter\n\n# Dev dependencies\ndev_dependencies:`), `section.end` is the `dev_dependencies:` line; the `while` loop stops at `# Dev dependencies` (non-empty) and inserts all new production `dependencies:` **under `# Dev dependencies`**, detaching the comment from `dev_dependencies:`.
  2. `dependencies: {} # none yet` or `dependencies: null` / `dependencies: ~` throws `FormatException('cannot merge into the inline "dependencies: {} # none yet" section')`.
  3. A `pubspec.yaml` beginning with `---` and lacking `name:` gets `name: my_app` inserted before `---`, producing invalid YAML.
  4. Valid YAML with `dependencies :` or `"dependencies":` misses `_topLevelKey`, so `mergeAppPubspec` appends a duplicate `dependencies:` section (`YamlException: Duplicate mapping key`).
- **Single-PR fix**: Walk `at` back over both blank lines and column-0 `#` comments immediately preceding the next section (stopping after the last actual entry); strip trailing `#` comments from `rest` and accept `''`, `'{}'`, `'null'`, `'~'` as empty sections (preserving trailing comment); insert missing `name:` after any leading `---` document marker; match quoted/spaced top-level keys (or parse spans via `loadYamlNode` like `check_sandbox.dart` already does).

---

### 12. `AppManifest` parsing accepts blank `fieldName`, empty `"UseCase"` stems, duplicate derived bootstrap field names, and empty expression values — emitting uncompilable bootstrap code
- **Location**: `lib/src/app/app_manifest_parsing.dart:23-40, 84-93` (`_task`, `_reaction`), `lib/src/app/app_manifest.dart:59-67, 125-131, 320-328`, `lib/src/app/app_composition_factory.dart:414-421` (`_dartString`)
- **Quoted code**:
  ```dart
  // app_manifest_parsing.dart:23-40
  for (final entry in rawArgs.entries) {
    final value = entry.value;
    if (value is! String) { throw FormatException(...); }
    constructorArgs['${entry.key}'] = value; // accepts "" or whitespace!
  }
  final fieldName = task['fieldName'];
  if (fieldName != null && fieldName is! String) { throw FormatException(...); } // accepts ""!
  ```
  ```dart
  // app_manifest.dart:59-65
  String get resolvedFieldName =>
      fieldName ?? _lowerCamel(_stripSuffix(useCase));
  String _stripSuffix(String value) => value.endsWith('UseCase')
      ? value.substring(0, value.length - 'UseCase'.length) : value;
  ```
- **Concrete failure scenario**:
  1. `"fieldName": ""` (or `"   "`), or `"useCase": "UseCase"` (strips to `""`), passes `AppManifest.parse` and emits `final UseCase ;` in `ZuraffaBootstrap` (syntax error).
  2. Two tasks with distinct `name`s (`SyncA`, `SyncB`) sharing `useCase: "SyncUseCase"` without distinct `fieldName`s pass `seenTasks` and emit duplicate `final SyncUseCase sync;` fields in `ZuraffaBootstrap`.
  3. `"constructorArgs": {"repo": ""}` or `"arguments": {"id": "   "}` emits `SyncUseCase(repo: )` / `MyIntent(id: )` (syntax error).
  4. `AppCompositionFactory._dartString` (`app_composition_factory.dart:414-421`) omits `\r` escaping (unlike `code_builder`'s `literalString`), producing an unterminated string literal if a manifest string contains CR.
- **Single-PR fix**: Trim and validate non-empty Dart identifiers for `fieldName`, `resolvedFieldName`, and argument keys; reject blank expression values in `constructorArgs` / `run.arguments`; deduplicate `task.resolvedFieldName` alongside `task.name`; replace `_dartString` with `literalString(value)` (or escape `\r` / `\t`).

---

### 13. `DartToolchainPaths.resolveSdkPath` fails to locate the Dart SDK from Flutter's `bin/dart` wrapper on `PATH` when running as an AOT `zfa` binary without `FLUTTER_ROOT`
- **Location**: `lib/src/make/dart_toolchain_paths.dart:58-84` (`DartToolchainPaths.resolveSdkPath`)
- **Quoted code**:
  ```dart
  // dart_toolchain_paths.dart:73-83
  final pathVariable = _environment['PATH'] ?? '';
  for (final dir in pathVariable.split(Platform.isWindows ? ';' : ':')) {
    if (dir.isEmpty) continue;
    final dart = resolvedIfExists(
      p.join(dir, Platform.isWindows ? 'dart.exe' : 'dart'),
    );
    if (dart == null) continue;
    final candidate = p.dirname(p.dirname(dart));
    if (isDartSdk(candidate)) return candidate;
  }
  return null;
  ```
- **Concrete failure scenario**: On standard macOS/Linux Flutter installs (where `PATH` includes `<flutter>/bin`, `FLUTTER_ROOT` is unset, and `<flutter>/bin/dart` is a shell wrapper script rather than a symlink), an AOT-compiled `zfa` binary fails the `Platform.resolvedExecutable` check (basename is `zfa`, not `dart`), finds `<flutter>/bin/dart` on `PATH`, computes `candidate = <flutter>`, sees `isDartSdk(<flutter>) == false`, and **never checks `p.join(candidate, 'bin', 'cache', 'dart-sdk')`**. `resolveSdkPath` returns `null`, causing `TypeLibraryResolver` / `AnalysisContextCollection` to look for `libraries.json` next to the `zfa` binary and crash.
- **Single-PR fix**: In the `PATH` loop (and Windows `dart.bat`), after checking `isDartSdk(candidate)`, also check `final flutterSdk = p.join(candidate, 'bin', 'cache', 'dart-sdk'); if (isDartSdk(flutterSdk)) return flutterSdk;`. Add a unit test in `test/make/dart_toolchain_paths_test.dart` with a fake Flutter checkout on `PATH` and unset `FLUTTER_ROOT`.

---

### 14. `AstModifier.addMethod` breaks idempotency for unnamed constructors (`__ZcgProbe` wrapper), `_headerAnchor` misplaces imports in comment-only files without trailing newline, and `MethodAppendStrategy` conflates getters/setters/methods
- **Location**: `lib/src/core/ast/ast_modifier.dart:170-174, 191-218` (`AstModifier._headerAnchor`, `AstModifier._memberKeys`), `lib/src/core/ast/strategies/method_append_strategy.dart:29-35` (`MethodAppendStrategy.apply`), `lib/src/core/ast/node_finder.dart:21-28` (`NodeFinder.findMethod`)
- **Quoted code**:
  ```dart
  // ast_modifier.dart:170-174
  if (c == '/' && i + 1 < len && source[i + 1] == '/') {
    final newline = source.indexOf('\n', i);
    if (newline < 0) break; // leaves i at START of comment instead of len!
    i = newline + 1;
    continue;
  }
  // ast_modifier.dart:191-193
  static Set<String> _memberKeys(String methodSource) {
    final wrapped = 'class __ZcgProbe { $methodSource }';
  ```
  ```dart
  // method_append_strategy.dart:29-34
  String apply(String source) {
    final cls = NodeFinder.findClass(FileParser.parseString(source), className);
    if (cls != null && NodeFinder.findMethod(cls, methodName) != null) {
      return source;
    }
    return AstModifier.addMethod(source, className, methodSource);
  }
  ```
- **Concrete failure scenario**:
  1. `AstModifier.addMethod('class Foo {\n  Foo();\n}\n', 'Foo', 'Foo();')`: in `class Foo`, `Foo();` parses as `ConstructorDeclaration` (`key: 'ctor:Foo'`). In `_memberKeys`, wrapping inside `class __ZcgProbe { Foo(); }` parses `Foo();` as a `MethodDeclaration` (`key: 'method:Foo'`)! Keys disagree, so `addMethod` **duplicates `Foo();` on every invocation** instead of being idempotent.
  2. `AstModifier.addImport('// Copyright 2026', "import 'a.dart';")`: `source.indexOf('\n', 0)` is `-1`, so `_headerAnchor` breaks with `i == 0` and inserts `import 'a.dart';` **above** the copyright comment.
  3. On a class declaring `int get count => 0;`, `MethodAppendStrategy(className: 'C', methodName: 'count', methodSource: 'set count(int v) {}')` calls `NodeFinder.findMethod(cls, 'count')`, which matches the getter and silently skips adding the setter — contradicting `AstModifier._keysOfMember`'s getter/setter separation. (Also `AstModifier.addImport`/`addExport` checks `NodeFinder.hasImport` by URI only, skipping an unprefixed import when only a prefixed/narrowed import of the same URI exists.)
- **Single-PR fix**: Pass `className` into `_memberKeys(methodSource, className)` and wrap as `'class $className { $methodSource }'`; set `i = len; break;` when `newline < 0` in `_headerAnchor`; delegate `MethodAppendStrategy.apply` directly to `AstModifier.addMethod` (or distinguish method/getter/setter in `NodeFinder`).

---

### 15. `ValidationResult.merge` silently turns a failure with empty `reasons` into `ValidationResult.success`
- **Location**: `lib/src/core/plugin_system/plugin_lifecycle.dart:32-37` (`ValidationResult.merge`)
- **Quoted code**:
  ```dart
  ValidationResult merge(ValidationResult other) {
    final merged = <String>[...reasons, ...other.reasons];
    final summary = message ?? other.message;
    if (merged.isEmpty) return ValidationResult.success(summary);
    return ValidationResult.failure(merged, summary);
  }
  ```
- **Concrete failure scenario**: `ValidationResult.failure(const [], 'invalid config')` is valid to construct (`isValid == false`), yet `PluginRegistry.validateAll` merges it with `ValidationResult.success()`. Because `merge` ignores `isValid && other.isValid` and only inspects `merged.isEmpty`, it returns `ValidationResult.success('invalid config')` (`isValid == true`), silently turning a failed plugin validation into a pass.
- **Single-PR fix**: Check `if (isValid && other.isValid && merged.isEmpty) return ValidationResult.success(summary);` (and consider guarding `ValidationResult.failure` or preserving `isValid: false`). Add a unit test in `test/core/plugin_system/plugin_lifecycle_test.dart`.

