# Slice A Architectural & Codegen Audit (`/Users/arrrrny/Developer/zuraffa_codegen`)

Audited all 29 hand-written files across the 16 plugin directories plus `emitter_support.dart` and `entity_descriptor.dart`, cross-checked against `zuraffa_core@8.0.0-dev.69`, `zuraffa@8.0.0-dev.66`, `zorphy_annotation@3.11.7`, `code_builder@4.13.0`, `AppHygieneAuditor` (`ZFA015`–`ZFA020`), `BoundaryHygieneAuditor` (`ZFA000`–`ZFA014`), and `scripts/consumer_fixtures/analysis_options.yaml`. Excluded all findings covered by open issues #2068, #2064, #2083, #2099, #2075, and #2054.

---

## 1. Architectural Strengths & Design Weaknesses (Slice A SWOT Input)

### Strengths
- **Pure-function plugin contract (`Spec -> GenerationPlan`)**: Every plugin in Slice A keeps I/O out of emission and emits staged `FileOperation`s into `GenerationTransaction`, making deterministic output and rollback structurally feasible.
- **Strong v8 proof-aligned core emitters**: `EntityPlugin`, `RepositoryPlugin` (store-bound path), `UseCasePlugin`, `PlatformPlugin`, and `FakePortEmitter` are mature, feature-rich emitters with analyzer-backed `TypeLibraryResolver` integration, paired test emitters (`EntityTestEmitter`, `IntentTestEmitter`, `UseCaseTestEmitter`), and `coreVersion`-aware `zorphy_annotation` umbrella routing (`kernelReexportsZorphyAnnotation`).
- **Shared `MockScript` driver coordination**: `MockPlugin._driverOperation` properly coordinates shared-file updates across multi-step `make` runs via `plannedOutputPathsKey` and `FileOperation.update`.

### Design Weaknesses
- **Two-tier quality split across Slice A**: The "actively exercised in consumer fixtures" plugins (`Entity`, `Repository` store path, `UseCase`, `Platform`, `FakePortEmitter`) have real analyzer-backed type resolution and `coreVersion` threading; the older/secondary plugins (`Mock` entity/capability paths, `Di` capability path, `DataSource`, `Service`, `Provider`, `Sync`, `Sqlite`, `Strategy`, `Module`) still emit unimported types, stale pre-v8 kernel APIs (`ZfaBackend`, `ZfaStore.backend`/`watch`/`get`, 3-arg `ZfaReactionBus.onSuccess`, raw `Entity.fromWire`), and omit `generatedFileHeader` (`ZFA015`) or `coreVersion` (`unnecessary_import` on `dev.68+`).
- **Fragmented naming and type-parsing primitives**: Four separate naive `_snake()` helpers exist alongside `naming.dart`'s `snakeCase()` (breaking acronym entity/capability paths across plugins), and raw string type references (`refer(outputType, typeImports[outputType])`) bypass `UseCasePatterns.typeReference`/`namedTypesIn`, causing generic/nullable/record types to fail across both `UseCasePlugin` and `FakePortEmitter`.
- **Bypassed `validate()` / missing fail-closed invariants**: Unlike `UseCasePlugin`, most plugins (`EntityPlugin`, `RepositoryPlugin`, `DiPlugin`, `DataSourcePlugin`, `ServicePlugin`, `ProviderPlugin`, `SqlitePlugin`) do not validate spec invariants at `plan()` time—allowing empty lists, member collisions, invalid composite-key+sync pairings, and `ZFA005`/`ZFA007`/`ZFA015` violations to produce raw `StateError`/`RangeError` crashes or silently uncompilable Dart.
- **Unescaped `code_builder` string literals**: `code_builder`'s `literalString(v)` defaults to `raw: false`, which escapes only `'` and `\n`—never `$`, `\`, or `\r`. Multiple Slice A emitters interpolate user/spec strings through `literalString(v)` (without `raw: true`) or directly into `Code("...'$x'...")`, breaking whenever inputs contain `$` or `\`.

---

## 2. Verified, High-Confidence NEW Gaps

### 1. `MockPlugin._mockDataSource` emits completely uncompilable Dart against non-existent `zuraffa_core` APIs (`ZfaBackend`, `ZfaStore.backend`/`watch`/`get`), unused `zfa` import, and missing entity import
- **Location**: `lib/src/plugins/mock/mock_plugin.dart:119-211`, `MockPlugin._mockDataSource`
- **Defective code**:
```dart
    final backendType = TypeReference(
      (b) => b
        ..symbol = 'ZfaBackend'
        ..types.add(refer(entity.name)),
    );
    ...
      body:
          'return _store.watch<${entity.name}>(key, () {}).map((_) => '
          '_store.get<${entity.name}>(key)!);',
    ...
      body: '_backend.seed(${entity.mockDataName}.list(count: 10));',
    ...
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
    ...
              c.initializers.add(
                Code('_backend = _store.backend<${entity.name}>()'),
              );
```
- **Concrete failure**: Verified against `zuraffa_core@8.0.0-dev.69/lib/src/durable/store/zfa_store.dart` and `zuraffa@8.0.0-dev.66`: `ZfaBackend<T>` does not exist anywhere in the fleet, and `ZfaStore` declares no `.backend<T>()`, `.watch<T>(key, () {})`, or `.get<T>(key)` methods (`ZfaStore` exposes `read`, `upsert`, `query`, `watchDocument`, `watchAll`, `watchQuery`). Furthermore, `entity.name` and `${entity.mockDataName}` are never imported, and `import 'package:zuraffa/zuraffa.dart' as zfa;` is an unused import (`--fatal-infos` error). `mock_compiles_clean_test.dart` explicitly skips `_mockDataSource`, leaving every generated `Mock<Entity>DataSource` uncompilable.
- **Fix approach**: Rewrite `_mockDataSource` over real `InMemoryZfaStore<Entity>` / `ZfaStore` (`_store.upsert<Entity>(Entity.descriptor, value)`, `_store.read<Entity>(Entity.descriptor, key)`, `_store.query<Entity>(Entity.descriptor)`, `InMemoryZfaStore.seedMocks(EntityMockData.single)`), drop the unused `as zfa` import, and import `../../domain/entities/${entity.snakeName}/${entity.snakeName}.dart`.

### 2. `MockPlugin._mockProvider` omits `<Capability>Service` import (uncompilable outside hand-patched test)
- **Location**: `lib/src/plugins/mock/mock_plugin.dart:213-343` (directives at lines 302–305, `implements` at line 315), `MockPlugin._mockProvider`
- **Defective code**:
```dart
    return Library((b) {
      b.directives.add(Directive.import(SpecUrls.zuraffa));
      b.directives.add(Directive.import(SpecUrls.zuraffaCoreTesting));
      b.body.add(
        finalClass(
          name: 'Mock${capability}Provider',
          ...
          implements: [refer(service)],
```
- **Concrete failure**: Every `Mock<Capability>Provider` declares `implements ${capability}Service` without importing `../../domain/services/${snakeCase(capability)}_service.dart`, causing guaranteed `undefined_class` on `dart analyze`. (`test/plugins/mock/mock_compiles_clean_test.dart:73-75` masked this by manually appending `'abstract interface class PricingService {}\n'` directly onto the emitted file.)
- **Fix approach**: Add `Directive.import('../../domain/services/${snakeCase(capability)}_service.dart')` (or accept a resolved `serviceImportUri`), and stop appending inline stub declarations in `mock_compiles_clean_test.dart`.

### 3. `DiPlugin._capabilityModule` emits an invalid `ZfaReactionBus.onSuccess` call (wrong type-arg arity & non-existent named parameter), 4 unimported types, and an unused `as zfa` import
- **Location**: `lib/src/plugins/di/di_plugin.dart:186-232`, `DiPlugin._capabilityModule`
- **Defective code**:
```dart
    final reactionBody =
        'bus.onSuccess<${capability.name}Intent, ${capability.name}Result, '
        '${capability.name}Intent>('
        'reactionId: \'${capability.snakeName}_then\', '
        'toIntent: (intent, result) => intent);';
    ...
    return Library((b) {
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
```
- **Concrete failure**: Against `zuraffa_core@8.0.0-dev.69/lib/src/runtime/pipeline/zfa_reaction_bus.dart:317-324`, `ZfaReactionBus.onSuccess` is:
  `ZfaReaction<I, O> onSuccess<I extends Object, O extends Object>(Object? Function(I input, O output) toIntent, {String? reactionId, ...})`.
  The emitted call fails with 3 compile errors (`wrong_number_of_type_arguments`: 3 vs 2; `not_enough_positional_arguments`; `undefined_named_parameter: toIntent`), plus `undefined_class` for `${capability.name}Service`, `$provider`, `${capability.name}Intent`, and `${capability.name}Result` (none imported), plus `unused_import` for `import 'package:zuraffa/zuraffa.dart' as zfa;`. At runtime, `(intent, result) => intent` also immediately triggers `reaction.cycle`.
- **Fix approach**: Emit `bus.onSuccess<I, O>((intent, result) => ..., reactionId: '...')` with 2 type args and positional callback (or accept typed reaction specs on `CapabilityBinding`), remove the unused `as zfa` import, and import the capability's service and provider libraries.

### 4. `DiPlugin.plan` breaks multi-entity composition and transaction conflict contracts on the shared `lib/src/di/app_composition.dart`
- **Location**: `lib/src/plugins/di/di_plugin.dart:99-116`, `DiPlugin.plan` (and `DiPlugin._appComposition` at lines 238–360)
- **Defective code**:
```dart
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/di/${entity.snakeName}_module.dart',
          spec: _entityModule(entity),
        ),
      for (final capability in capabilities)
        generatedFile(
          path: 'lib/src/di/${capability.snakeName}_module.dart',
          spec: _capabilityModule(capability),
        ),
      generatedFile(
        path: 'lib/src/di/app_composition.dart',
        spec: _appComposition(context),
      ),
    ];
```
- **Concrete failure**:
  1. `zfa make di:Product di:Order` invokes `DiPlugin` once per step (`plugin_from_step_wiring.dart:45`), staging two `FileOperation.create` operations for `lib/src/di/app_composition.dart`—rejected by `GenerationTransaction` as a duplicate path.
  2. Sequential runs (`zfa make di:Product` then `zfa make di:Order`) fail with `File already exists` conflict, and `--force` overwrites `app_composition.dart` with ONLY `OrderModule`, silently deleting `ProductModule` and `ProductRepository`.
  3. Passing an entity and capability with the same name (`EntityDescriptor(name: 'Auth')` + `CapabilityBinding(name: 'Auth')`) stages duplicate `lib/src/di/auth_module.dart` and emits duplicate `authModule` fields/parameters in `AppComposition`.
- **Fix approach**: Follow `MockPlugin._driverOperation`'s shared-artifact pattern: scan existing `lib/src/di/*_module.dart` plus `plannedOutputPathsKey` to compose all modules cumulatively, emit `FileOperation.update` when `app_composition.dart` already exists (or skip if already planned in the same run), and reject entity/capability name collisions with `ZfaMisuseError`.

### 5. `DataSourcePlugin` + `RepositoryFactory.dataSource` emit uncompilable Dart (unwrapped `ZorphyBoundaryResult` from `fromWire`, missing imports) and violate `ZFA015` (missing `generatedFileHeader`)
- **Location**: `lib/src/plugins/datasource/datasource_plugin.dart:45-64` (`DataSourcePlugin.plan`); `lib/src/core/builder/factories/repository_factory.dart:62-105, 169-186` (`RepositoryFactory.dataSource`, `_streamOverride`)
- **Defective code**:
```dart
// datasource_plugin.dart:49-60
        FileOperation.create(
          path:
              'lib/src/data/datasources/'
              '${snakeCase('${spec.mechanism}${spec.entityType}DataSource')}.dart',
          content: CodeBuilderFactory.emit(
            RepositoryFactory.dataSource(
              spec.entityType,
              spec.mechanism,
              coreVersion: coreVersion,
            ),
          ),
        ),
// repository_factory.dart:68, 73, 95
        "final raw = await backend.read('/$path/\$id');\n"
        'return Result.ok($entityType.fromWire(raw));',
        ...
        'return Result.ok(rows.map($entityType.fromWire).toList());',
```
- **Concrete failure**:
  1. In Zorphy v3 (`product.zorphy.dart:51`), `<Entity>.fromWire(raw)` returns `ZorphyBoundaryResult<Entity>`, not `Entity`. All 6 decoding methods (`getById`, `query`, `watch`, `save`, `patch`, `compareAndSet`) fail static type checking (`Result<ZorphyBoundaryResult<Entity>, AppFailure>` is not assignable to `Result<Entity, AppFailure>`). (`emitted_factory_golden_test.dart:295` masked this with a fake `static User fromWire(Object? raw) => User(...)`.)
  2. `DataSourcePlugin` passes a bare `Class` to `CodeBuilderFactory.emit` without importing `../../domain/entities/<snake>/<snake>.dart`, `../../domain/repositories/<snake>_repository.dart`, or `<Mechanism>Backend` (`undefined_class`).
  3. Uses raw `FileOperation.create` instead of `generatedFile(...)` (omitting `// GENERATED BY zuraffa_codegen — DO NOT EDIT`). Because it emits a `*Repository` implementation under `lib/src/data/datasources/`, `zfa proof check --app` immediately flags its own output with **`ZFA015` (`handWrittenGlue`)** (`app_hygiene_auditor.dart:65, 173`).
  4. `_streamOverride` (`repository_factory.dart:169-186`) neither checks `ctx.abortFailure` before subscribing to `backend.watch(query)` nor wraps the stream in `try / on Object catch`, allowing backend throws to escape raw instead of yielding `Result.err`.
- **Fix approach**: Use `generatedFile(...)` with `coreVersion` wrapping a `Library` that imports the entity, repository, and backend; decode via `<Entity>.fromWire(raw).fold(Result.ok, (err) => Result.err(AppFailure.boundaryViolation(...)))` (and per-row folding for `query`/`watch`); add pre-loop `ctx.abortFailure` and `try/on Object` guard in `_streamOverride`.

### 6. `ProviderPlugin` & `ServicePlugin` + `ServiceFactory` emit uncompilable Dart (missing imports, dead `_failure` on empty methods), violate `ZFA015` and `ZFA007`, and leak uncaught `ZfaContextAbortedException` out of `Result`-returning methods
- **Location**: `lib/src/plugins/provider/provider_plugin.dart:49-64` (`ProviderPlugin.plan`); `lib/src/plugins/service/service_plugin.dart:41-57` (`ServicePlugin.plan`); `lib/src/core/builder/factories/service_factory.dart:31-40, 77-115` (`ServiceFactory.provider`, `_providerMethod`)
- **Defective code**:
```dart
// provider_plugin.dart:51-60
        FileOperation.create(
          path:
              'lib/src/data/providers/'
              '${snakeCase('${spec.driver}${spec.capability}Provider')}.dart',
          content: CodeBuilderFactory.emit(
            ServiceFactory.provider(spec.driver, spec.capability, spec.methods),
          ),
        ),
// service_factory.dart:84-110
          ..body = Code(
            'ctx.throwIfCancelled();\n'
            'try {\n'
            '  return backend.${spec.name}($callArgs);\n'
            '} on Object catch (error, stackTrace) {\n'
            '  return Stream.error(_failure(error, stackTrace));\n'
            '}',
          ),
...
          ..body = Code(
            'ctx.throwIfCancelled();\n'
            'try {\n'
            '  final value = await backend.${spec.name}($callArgs);\n'
            '  return Result.ok(value);\n'
            '} on Object catch (error, stackTrace) {\n'
            '  return Result.err(_failure(error, stackTrace));\n'
            '}',
          ),
```
- **Concrete failure**:
  1. `ProviderPlugin` uses `FileOperation.create` without `generatedFileHeader`. When paired with `ServicePlugin` (which declares `<Capability>Service` in `lib/src/domain/services/`), `AppHygieneAuditor` flags the emitted provider in `lib/src/data/providers/` as **`ZFA015` (`handWrittenGlue`)** (`app_hygiene_auditor.dart:323-354`).
  2. `ProviderPlugin` emits `implements ${capability}Service` with no import for `../../domain/services/${snakeCase(capability)}_service.dart` (`undefined_class`), and neither `ServicePlugin` nor `ProviderPlugin` resolves/imports non-core input/output types (`Photo` in `service_plugin_test.dart:20`).
  3. On empty `methods` (the default of `zfa make provider:Camera` via `plugin_from_step_specs.dart:54-63`), `ServiceFactory.provider` unconditionally emits private `AppFailure _failure(...)` that is never called -> **`unused_element` error under `dart analyze --fatal-infos`**.
  4. In `_providerMethod`, `ctx.throwIfCancelled();` is placed **outside** the `try` block: a cancelled `ZfaContext` throws `ZfaContextAbortedException` out of `Future<Result<O, AppFailure>>` and synchronously out of `Stream<Result<O, AppFailure>>` instead of returning `Result.err(abort)` / `Stream.value(Result.err(abort))`. Also, the `stream` catch returns `Stream.error(...)` instead of `Stream.value(Result.err(...))`.
  5. Neither plugin validates `ServiceMethodSpec.inputs` against `bool` parameters (`ZFA007`).
- **Fix approach**: Switch both plugins to `generatedFile(...)`, import `<Capability>Service` in `ProviderPlugin`, resolve domain method types via `TypeLibraryResolver` (accepting `root`), omit `_failure` when `methods.isEmpty`, check `ctx.abortFailure` returning `Result.err(abort)` / `Stream.value(Result.err(abort))` and yield `Stream.value(Result.err(...))` in stream catch, and reject `bool` inputs with `ZfaMisuseError`.

### 7. `UseCasePlugin._library` nests a `Library` inside `Library.body` for durable use cases with `shell.imports`/`shell.parts` (emitting duplicate imports & `import`-after-`part` syntax errors) and silently drops `shell.fields`
- **Location**: `lib/src/plugins/usecase/usecase_plugin.dart:205-253` (`UseCasePlugin._library`); `lib/src/plugins/usecase/usecase_spec.dart:322-380` (`UseCaseSpec.problems`)
- **Defective code**:
```dart
// usecase_plugin.dart:211-252
    final Spec useCase = spec.durable
        ? UseCaseFactory.durableUseCase(...) // returns Library!
        : UseCaseFactory.useCase(...);       // returns Class!
    final extraImports = shell?.imports ?? const <String>[];
    final extraParts = shell?.parts ?? const <String>[];
    if (!spec.bodyExtension && extraImports.isEmpty && extraParts.isEmpty) {
      return useCase;
    }
    return Library(
      (b) => b
        ..directives.addAll([
          for (final uri in extraImports) Directive.import(uri),
        ])
        ..directives.addAll([
          if (spec.bodyExtension)
            Directive.part('${_fileStem(spec.resolvedOutputPath)}.body.dart'),
          for (final part in extraParts) Directive.part(part),
        ])
        ..body.add(useCase),
    );
```
- **Concrete failure**: `UseCaseSpec.problems` permits `shell.imports`, `shell.parts`, and `shell.fields` when `durable: true` (only rejecting `shell.entry`). Because `UseCaseFactory.durableUseCase` returns a `Library` (`durable_usecase_factory.dart:354-359`), `..body.add(useCase)` nests a `Library` inside a `Library`. In `code_builder@4.13.0/lib/src/emitter.dart:490-555`, `DartEmitter.visitLibrary` visits the inner `Library` into the outer `body` buffer (emitting all allocated `import` directives there), then emits the outer `directives` (including `allocator.imports` and `part '...'`) before `body`—producing **duplicate imports** on every durable use case with `shell.imports`, and **illegal `import` directives after `part` directives** (`directive_after_declaration` syntax error) whenever `shell.parts` is non-empty. Meanwhile `shell.fields` on durable specs are silently ignored.
- **Fix approach**: Unwrap `if (useCase is Library)` by copying `useCase.directives` and `useCase.body` onto the merged `Library` instead of `..body.add(useCase)`, and either thread `shell.fields` into `DurableUseCaseFactory.durableUseCase` or reject `shell.fields` on durable specs in `UseCaseSpec.problems`.

### 8. `UseCasePlugin`, `UseCasePatterns`, and `UseCaseTestEmitter` do not parse generic/nullable `outputType`/`intentType`/phase types (`List<Product>`, `Product?`, even `List<String>`/`String?`), causing `UnresolvedTypeException` crashes or missing imports; and `UseCasePatterns._referenceOf` breaks Dart 3 records and generic function types
- **Location**:
  - `lib/src/plugins/usecase/usecase_plugin.dart:410-427` (`UseCasePlugin._referencedTypeNames`)
  - `lib/src/plugins/usecase/usecase_test_emitter.dart:193-199` (`UseCaseTestEmitter._archetypeTest`)
  - `lib/src/core/builder/patterns/usecase_patterns.dart:54-113, 160-194, 217-271` (`returnType`, `baseType`, `executeMethod`, `namedTypesIn`, `_referenceOf`)
- **Defective code**:
```dart
// usecase_plugin.dart:410-416
  Set<String> _referencedTypeNames() => <String>{
    for (final spec in usecases) ...[
      spec.intentType,
      spec.outputType,
      for (final phase in spec.phases) ...[phase.inputType, phase.outputType],
      ...spec.dependencies,
// usecase_patterns.dart:59, 86-87
    final output = refer(outputType, typeImports[outputType]);
    ...
        ..types.addAll([
          refer(intentType, typeImports[intentType]),
          refer(outputType, typeImports[outputType]),
        ]),
// usecase_test_emitter.dart:197-198
          refer(useCase.intentType, typeImports[useCase.intentType]),
          refer(useCase.outputType, typeImports[useCase.outputType]),
```
- **Concrete failure**:
  1. Any use case with `outputType: 'List<Product>'`, `'Product?'`, `'Map<String, Price>'`, or even core generic/nullable types `'List<String>'` / `'String?'` (none of which are in `TypeLibraryResolver._coreTypeNames`) puts the raw string into `_referencedTypeNames()`. `TypeLibraryResolver.resolve` searches `lib/` for a class literally named `'List<Product>'` / `'List<String>'` and **throws `UnresolvedTypeException`**, aborting `UseCasePlugin.plan()`.
  2. When `root == null` or `shell.typeImports` maps `'Product'`, `typeImports['List<Product>']` is `null` in `UseCasePatterns` and `UseCaseTestEmitter`, emitting `ZfaUseCase<SearchIntent, List<Product>>` with **no import for `Product`** (`undefined_class`).
  3. In `UseCasePatterns._referenceOf` (also used by `FakePortEmitter`), `RecordTypeAnnotation` hits `default:` and throws `ZfaMisuseError` (breaking any port or shell using Dart 3 records like `Future<Result<(String, int), AppFailure>>`); `GenericFunctionType` drops `annotation.typeParameters` (`T Function<T>(T)` emits invalid `T Function(T)`); and untyped function parameters (`parameter.type == null`) are silently dropped, changing arity.
- **Fix approach**: Parse `spec.intentType`, `spec.outputType`, `phase.inputType`, `phase.outputType`, and `storeType` via `UseCasePatterns.namedTypesIn(...)` in `_referencedTypeNames()` and construct references via `UseCasePatterns.typeReference(..., typeImports)` in `UseCasePatterns` and `UseCaseTestEmitter`. In `UseCasePatterns._referenceOf` and `namedTypesIn`, handle `RecordTypeAnnotation` via `code_builder`'s `RecordType`, preserve `GenericFunctionType.typeParameters` on `FunctionType.types`, and emit `refer('Object?')` / `dynamic` instead of dropping untyped function params.

### 9. `IntentFieldAudit` falsely rejects intents declaring `hashCode`/`copyWith`/private getters, and its `_referencesWhole` regex is bypassed by `intent?.field`, `foo.intent`, or string literals
- **Location**: `lib/src/plugins/usecase/intent_field_audit.dart:43-47` (`_frameworkGetters`), `186-198` (`_fieldsOf`), `203-204` (`_referencesWhole`)
- **Defective code**:
```dart
  static const Set<String> _frameworkGetters = {
    'intentName',
    'replaySafe',
    'kind',
  };
  ...
        if (member is FieldDeclaration && !member.isStatic) {
          for (final variable in member.fields.variables) {
            final field = variable.name.lexeme;
            if (!_frameworkGetters.contains(field)) fields.add(field);
          }
        } else if (member is MethodDeclaration &&
            member.isGetter &&
            !member.isStatic) {
          final getter = member.name.lexeme;
          if (!_frameworkGetters.contains(getter)) fields.add(getter);
        }
  ...
  static bool _referencesWhole(String expression, String scope) =>
      RegExp('\\b$scope\\b(?![.\\w])').hasMatch(expression);
```
- **Concrete failure**:
  1. Any intent class implementing value equality (`@override int get hashCode => ...`, explicitly recommended by `ZfaReactionBus`), a Zorphy value/entity carrying `copyWith` / `principalKey`, or any private helper field/getter (`_cached`) is harvested as a required payload field. `UseCasePlugin.plan()` then **refuses valid specs** with `ZfaMisuseError: accepts ... field no phase reads: hashCode`.
  2. `_referencesWhole('intent?.cartId', 'intent')` returns `true` (because `?` is not in `[.\w]`), as do `'foo.intent'` and `"'missing intent'"`—silently setting `wholeIntent = true` and disabling the unread-field audit even when other fields are dropped.
- **Fix approach**: Exclude `hashCode`, `copyWith`, `runtimeType`, `principalKey`, and private (`startsWith('_')`) fields/getters (plus the class's declared `@ZorphyIntent(discriminator: ...)` value) in `_fieldsOf`; parse `expression` with `parseString` (matching `UseCasePatterns`) instead of regex to detect bare `SimpleIdentifier` vs `PropertyAccess`/`PrefixedIdentifier` reads on `intent`/`stepInput`.

### 10. `RepositoryPlugin` (`_EntityImports.entityDirective`) discards resolved package URIs for in-package entities at custom paths, emitting broken `uri_does_not_exist` imports
- **Location**: `lib/src/plugins/repository/repository_plugin.dart:337-346`, `_EntityImports.entityDirective`
- **Defective code**:
```dart
  String entityDirective(String local, {required String? rootPackage}) {
    final uri = imports[entity];
    if (uri == null) return local;
    if (rootPackage == null) return uri;
    return uri.startsWith('package:$rootPackage/') ? local : uri;
  }
```
- **Concrete failure**: `EntityPlugin` explicitly supports custom output paths via `EntitySpec.path` (e.g. `lib/src/models/listing.dart` or `lib/src/ast/ui_screen_document.dart`). `TypeLibraryResolver` resolves the entity to `package:my_app/src/models/listing.dart`, but `entityDirective` sees `uri.startsWith('package:my_app/')` and **throws away the resolved URI**, substituting the hardcoded `local` path `'../entities/listing/listing.dart'` (and `'../../domain/entities/listing/listing.dart'`). All 4 generated files (`*_repository.dart`, `store_*_data_source.dart`, `*_outbox_codec.dart`, `*_registration.dart`) fail `dart analyze` with `uri_does_not_exist`.
- **Fix approach**: Return `local` ONLY when `uri == 'package:$rootPackage/src/domain/entities/$path/$path.dart'` (matching the default layout); for any other in-package URI, return `uri` (or compute the relative path from the emitted file to the resolved library path).

### 11. `RepositoryPlugin` + `StoreBindingFactory`: (a) `sync: true` with composite `EntityKey` crashes at runtime with `TypeError` (`Map as <Entity>Key`) and `key.unsupported`; (b) `save` and `patch` omit `ctx.abortFailure` checks and `save(sync: true)` lets `zfaPrincipalKeyOf` throw uncaught
- **Location**:
  - `lib/src/plugins/repository/repository_plugin.dart:37-51, 83-101` (`RepositoryPlugin.plan`)
  - `lib/src/core/builder/factories/store_binding_write_emitters.dart:28-36, 76-88` (`save`), `128-132, 196-208` (`patch`)
- **Defective code**:
```dart
// store_binding_write_emitters.dart:77, 30-35 (save)
'${sync ? 'final key = $entityType.descriptor.zfaPrincipalKeyOf(entity);\n' : ''}'
...
'      await outbox.enqueue(\n'
'        key as ${key.type},\n'
// store_binding_write_emitters.dart:129-131 (patch)
'    final key = '
'$entityType.descriptor.zfaPrincipalKeyOf(prior ?? value) '
'as ${key.type};\n'
```
- **Concrete failure**:
  1. Verified against `zuraffa_core@8.0.0-dev.69/lib/src/runtime/descriptor/zfa_descriptor_key.dart:46-54`: for composite-key entities (`@ZorphyEntity(principalKey: [#sellerId, #sku])`), `descriptor.zfaPrincipalKeyOf(entity)` returns `Map<String, Object?>`, whereas `key.type` is the record typedef `ListingKey = ({String sellerId, String sku})`. `RepositoryPlugin` has no validation rejecting `sync: true` + `key.composite` (only the CLI adapter checks `_requireWireExactKey`). The generated `StoreListingDataSource` compiles cleanly and **100% throws `TypeError` at runtime** on `key as ListingKey` in both `save()` and `patch()`. Even if `entity.principalKey` were used, `zfaEncodePrincipalKey` (`zfa_principal_key.dart:192-194`) rejects Record keys with `AppFailure(code: 'key.unsupported')`.
  2. Unlike `pointRead`, `query`, `watch`, `compareAndSet`, and `_delete` in the same class, **neither `save()` nor `patch()` checks `ctx.abortFailure`** before mutating `adapter`. Calling `save(entity, cancelledCtx)` or `patch(id, delta, cancelledCtx)` mutates the local store on a cancelled/expired/over-budget context (returning `Ok` when `!sync`, or performing an unnecessary write-then-rollback when `sync`).
  3. In `save(sync: true)`, `zfaPrincipalKeyOf(entity)` runs outside any `try/catch`; if the entity has a null/absent key, `zfaPrincipalKeyOf` throws `AppFailure(code: 'key.absent')` uncaught instead of returning `Result.err`.
- **Fix approach**: Validate in `RepositoryPlugin.plan()` (throwing `ZfaMisuseError` when `sync && key.composite` until composite outbox key encoding supports records); add `final abort = ctx.abortFailure; if (abort != null) return Result.err(abort);` at the top of `save` and `patch`; wrap `zfaPrincipalKeyOf(entity)` in `try / on AppFailure catch (failure) { return Result.err(failure); }`.

### 12. `SyncPlugin` omits `coreVersion` (guaranteed `unnecessary_import` on `zuraffa_core >= 8.0.0-dev.68`), and `EntityDescriptor.fromIntrospection` collapses composite keys breaking `ZfaSyncOutbox<T, K>` bounds
- **Location**: `lib/src/plugins/sync/sync_plugin.dart:43-51, 124-139` (`SyncPlugin.plan`, `_syncAdapter`); `lib/src/plugins/entity_descriptor.dart:24-31` (`EntityDescriptor.fromIntrospection`)
- **Defective code**:
```dart
// sync_plugin.dart:45-49, 125-131
        generatedFile(
          path: 'lib/src/sync/${entity.snakeName}_sync_adapter.dart',
          spec: _syncAdapter(entity),
        ),
...
      b.directives.addAll([
        Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
        Directive.import('package:zuraffa_core/zuraffa_core.dart'),
// entity_descriptor.dart:26-30
    return EntityDescriptor(
      name: info.entityName,
      principalKey: info.principalKey ?? 'id',
      fields: List<ResolvedField>.unmodifiable(info.fields),
    );
```
- **Concrete failure**:
  1. `zuraffa_core >= 8.0.0-dev.68` (the current pinned `^8.0.0-dev.69` line) re-exports `package:zorphy_annotation/zorphy_annotation.dart` (`zuraffa_core.dart:21`). Because `SyncPlugin.plan` never forwards `coreVersion: context.lockedCoreVersion` to `generatedFile(...)`, `CodeBuilderFactory.emit` leaves both imports in place, causing **`unnecessary_import` failure under `dart analyze --fatal-infos`** on every current consumer. (Same `coreVersion` omission affects `StrategyPlugin.plan` on consumers without a direct `zorphy_annotation` dependency under `depend_on_referenced_packages`.)
  2. `EntityDescriptor.fromIntrospection` collapses `info.principalKeyComponents` (e.g. `['sellerId', 'sku']`) to `info.principalKey` (`'sellerId'`). `SyncPlugin` then resolves field `sellerId` (`String`) and emits `ZfaSyncOutbox<Listing, String>`, which **fails `dart analyze` with `type_argument_not_matching_bounds`** because `ZfaSyncOutbox<T extends ZorphyEntityBase<K>, K>` requires `K = ListingKey` (since `Listing implements ZorphyEntityBase<ListingKey>`).
  3. Custom non-core principal-key types (`keyField.valueType` declared in another library) are also never imported by `SyncPlugin`.
- **Fix approach**: Pass `coreVersion: context.lockedCoreVersion` to `generatedFile(...)` in `SyncPlugin` (and `StrategyPlugin`); carry `principalKeyComponents` on `EntityDescriptor` and fail closed with `ZfaMisuseError` in `SyncPlugin` for composite keys (or resolve `<Entity>Key` when supported by `ZfaSyncOutbox`); resolve custom `keyType` imports via `TypeLibraryResolver`.

### 13. Four duplicated `_snake()` implementations (`EntityDescriptor`, `CapabilityBinding`, `MockPlugin`, `SkeletonPlugin`) disagree with canonical `naming.dart`'s `snakeCase()` on acronyms (and hyphens), breaking cross-plugin imports and `_artifactExists`
- **Location**:
  - `lib/src/plugins/entity_descriptor.dart:65-75` (`EntityDescriptor._snake`)
  - `lib/src/plugins/di/di_plugin.dart:53-62` (`CapabilityBinding._snake`)
  - `lib/src/plugins/mock/mock_plugin.dart:345-354` (`MockPlugin._snake`)
  - `lib/src/plugins/skeleton/skeleton_plugin.dart:94-103` (`SkeletonPlugin._snake`)
- **Defective code**:
```dart
  static String _snake(String pascal) {
    final chars = <String>[];
    for (var i = 0; i < pascal.length; i++) {
      final char = pascal[i];
      final code = char.codeUnitAt(0);
      final isUpper = code >= 0x41 && code <= 0x5A;
      if (i > 0 && isUpper) chars.add('_');
      chars.add(char.toLowerCase());
    }
    return chars.join();
  }
```
- **Concrete failure**:
  1. For any acronym-named entity (`APIKey`, `HTTPRequest`, `UserID`, `URLRecord`), `EntityPlugin` and `RepositoryPlugin` use `naming.dart`'s `snakeCase()` -> `api_key`, `http_request`, `user_id`, `url_record`. `EntityDescriptor._snake()` emits `a_p_i_key`, `h_t_t_p_request`, `user_i_d`, `u_r_l_record`. Consequently, `DiPlugin`, `SyncPlugin`, `SqlitePlugin`, `StrategyPlugin`, `MockPlugin`, and `CachePlugin` emit broken imports (`import '../domain/entities/a_p_i_key/a_p_i_key.dart';` -> `uri_does_not_exist`), and `DiPlugin._appComposition`'s `_artifactExists('lib/src/domain/repositories/a_p_i_key_repository.dart')` returns `false`, silently dropping `APIKeyRepository` from `AppComposition`.
  2. `SkeletonPlugin._snake('api-feature')` does not normalize `-` to `_` (unlike its own `_pascal` and `PackagePlugin`/`PlatformPlugin`), writing `lib/src/skeleton/api-feature_skeleton.dart` (invalid hyphenated Dart filename).
- **Fix approach**: Replace all four `_snake` helpers with `snakeCase(...)` from `lib/src/core/builder/shared/naming.dart` (normalizing `[-]+` to `_` in `SkeletonPlugin` first, matching `PackagePlugin`).

### 14. `FakePortEmitter` has 5 distinct emitted-code bugs: sync `Result` methods bypass `MockScenarioPolicy` & trigger `unused_field` (`_driver`), `ZfaContext` check matches generic/function wrappers, getter fields omit `@override`, member/param collisions (`policy`/`calls`/`abort`/`step`), and non-`AppFailure` `Result<T, E>` type errors
- **Location**: `lib/src/plugins/mock/port_fake_emitter.dart:112-229` (`FakePortEmitter.fakeLibrary`), `325-407` (`FakePortEmitter._scriptedMethod`)
- **Defective code**:
```dart
// lines 121-131 (missing @override on getter fields)
      fields.add(
        Field((f) {
          f.name = getter.name;
          if (getter.returnType != null) {
            f.type = _reference(getter.returnType!);
          }
          if (!mutable) f.modifier = FieldModifier.final$;
        }),
      );
// lines 142-155, 214-220 (unconditional calls, _driver, policy)
      ..name = 'calls' ...
      ..name = '_driver' ...
      ..name = 'policy' ...
// lines 338-346 (over-broad ZfaContext match)
    for (final parameter in member.parameters) {
      if (parameter.type == null) continue;
      if (!_namedTypesIn(parameter.type!).contains('ZfaContext')) continue;
// lines 391-405 (sync Result branch ignores _driver)
      } else {
        m.body = Code(
          '${_abortGuard(context, contextNullable, 'return $resultSource.err(abort);')}'
          '$record\n'
          'final step = $scriptField.next();\n' ...
```
- **Concrete failure**:
  1. **Sync/generic-only port compile error & ignored policy**: Synchronous `Result`-returning methods ignore `_driver` / `policy`. If a port has only sync `Result` methods or only generic `Result<T, AppFailure> foo<T>()` methods (unscripted), `final MockScenarioDriver _driver;` is never read -> **`unused_field` error under `dart analyze --fatal-infos`**.
  2. **False `ZfaContext` match**: A parameter typed `List<ZfaContext>` or `void Function(ZfaContext)` satisfies `_namedTypesIn(...).contains('ZfaContext')` -> emits `contexts.abortFailure` -> **`undefined_getter` compile error**.
  3. **Missing `@override` on getter fields**: Under `package:lints/recommended.yaml` (enabled by `scripts/consumer_fixtures/analysis_options.yaml`), every port with a getter fails `dart analyze --fatal-infos` with **`annotate_overrides`**.
  4. **Identifier collisions**: A port getter/method named `policy` emits duplicate constructor parameter `policy` (`duplicate_definition`); a member named `calls` emits duplicate class member `calls`; a method parameter named `abort`, `calls`, or `step` collides with or shadows emitted locals/fields (`duplicate_definition` / wrong target for `calls.add(...)`).
  5. **Non-`AppFailure` `Result<T, E>`**: `_resultOf` matches any `Result<T, E>` (e.g. `Result<int, ConflictFailure>`), then emits `$resultSource.err(failure)` where `failure` is `AppFailure` -> **`argument_type_not_assignable`**.
- **Fix approach**: Add a synchronous `runSync` to `MockScenarioDriver` (and emit `_driver` only when at least one scripted method uses it); check `reference is TypeReference && reference.symbol == 'ZfaContext'` (not `_namedTypesIn`); add `f.annotations.add(refer('override'))` to getter fields; require `result.types.length == 2 && _render(result.types[1]) == 'AppFailure'` in `_isScripted`; disambiguate colliding param/local names (`_abort`, `_step`, `this.calls`, `scenarioPolicy`).

### 15. Widespread unescaped `literalString(..., raw: false)` causes Dart string-interpolation compile errors / injection on `$` and `\` across 7 Slice A emitters
- **Location**:
  - `lib/src/plugins/entity/entity_plugin_specs.dart:54` (`discriminator`), `111` (`preset`)
  - `lib/src/plugins/entity/intent_test_emitter.dart:200, 205, 244, 265, 273, 291, 340` (`effectiveIntentName`, `discriminator`, `'not-${first.effectiveIntentName}'`)
  - `lib/src/plugins/entity/entity_test_emitter.dart:180, 186, 190, 271, 281, 285, 353` (field names / pointers)
  - `lib/src/plugins/platform/platform_method_channel.dart:102` (`literalString(channel).code`)
  - `lib/src/plugins/module/module_plugin.dart:95, 105, 119` (`features`, `resolvedId`, `dependsOn`)
  - `lib/src/plugins/package/package_plugin.dart:62` (`package.mode`)
  - `lib/src/plugins/skeleton/skeleton_plugin.dart:59` (`bones`)
- **Defective code**:
```dart
// entity_plugin_specs.dart:51-54 (line 51 uses raw: true, line 54 forgot it!)
        if (entity.intentName != null)
          'name': literalString(entity.intentName!, raw: true),
      },
      if (entity.discriminator != null)
        'discriminator': literalString(entity.discriminator!),
// intent_test_emitter.dart:244, 340 (breaks on the very intentName line 51 escaped!)
        _expect(value.property('intentName'), literalString(leaf.effectiveIntentName)),
        ...
        literalString('not-${first.effectiveIntentName}'),
// platform_method_channel.dart:102
        'const MethodChannel(${literalString(channel).code})',
```
- **Concrete failure**: Verified in `code_builder@4.13.0/lib/src/specs/expression/literal.dart:49-53`: when `raw: false` (default), `literalString` ONLY replaces `'` and `\n`—it leaves `$`, `\`, and `\r` unescaped.
  - An intent with `intentName: r'billing$charge'` (explicitly supported by `entity_plugin_specs.dart:51`'s `raw: true`) produces a valid entity file, then **fails to compile its paired tests** (`expect(value.intentName, 'billing$charge')` -> `undefined_identifier: charge`).
  - Any archetype with `discriminator: r'$type'` (standard JSON-LD / Mongo / .NET discriminator) emits `discriminator: '$type'` -> `undefined_identifier: type`.
  - Any `PlatformSpec(channel: r'com.acme/chan$1')`, `ModuleSpec(id: r'a$b')`, `PackageSpec(mode: r'zfa.$m')`, or Windows-style `SkeletonSpec(bones: [r'lib\a'])` emits broken Dart string literals.
- **Fix approach**: Pass `raw: true` to every `literalString(...)` call on spec/user data (and use `literalConstSet([for (final d in module.dependsOn.toSet()) literalString(d, raw: true)])` in `ModulePlugin.dependsOnGetter`).

### 16. `EntitySpec(principalKey: const [])` crashes `EntityTestEmitter` with raw `StateError: No element`, and `IntentTestEmitter.codecTestLibrary` emits `unused_import` when a root has no local leaves
- **Location**:
  - `lib/src/plugins/entity/entity_plugin_specs.dart:39-41, 72-75` (`_archetypeAnnotation`, `_principalKeyExpression`)
  - `lib/src/plugins/entity/entity_test_emitter.dart:152, 167-192` (`_group`, `_principalKeyTest`)
  - `lib/src/plugins/entity/intent_test_emitter.dart:129-158, 308-357` (`codecTestLibrary`, `_codecTests`)
- **Defective code**:
```dart
// entity_plugin_specs.dart:39-41, 72-75
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.principalKey != null)
        'principalKey': _principalKeyExpression(entity.principalKey!),
...
  Expression _principalKeyExpression(List<String> components) =>
      components.length == 1
      ? refer('#${components.single}')
      : literalList([for (final component in components) refer('#$component')]);
// entity_test_emitter.dart:152, 182-187
      if (entity.principalKey != null) _principalKeyTest(entity),
      ...
      if (keys.length == 1) ...
      else ...[
        _expect(fields.property('length'), literalNum(keys.length)),
        _expect(fields.property('first').property('name'), literalString(keys.first)),
```
- **Concrete failure**:
  1. Passing `EntitySpec(name: 'Order', principalKey: const [], fields: [...])` bypasses `!= null`: `_principalKeyExpression([])` emits invalid `principalKey: []`, and `EntityTestEmitter._principalKeyTest` enters the `else` branch and **crashes `EntityPlugin.plan()` with raw `StateError: No element`** on `keys.first` (instead of `ZfaMisuseError`).
  2. When a `@ZorphyIntent` root declares `explicitSubTypes: ['ExternalLeaf']` whose leaves are not in the same `EntityPlugin` batch, `_leavesOf(nodes)` is empty, `_codecTests(root, [])` returns `[]`, and `codecTestLibrary` emits a test file importing both `codecImport` and `intentImport` with zero references -> **two `unused_import` errors under `--fatal-infos`**.
- **Fix approach**: Validate `EntitySpec` in `EntityPlugin.plan()` (rejecting empty `principalKey` with `ZfaMisuseError`), guard `entity.principalKey != null && entity.principalKey!.isNotEmpty` in `EntityTestEmitter`, and emit a baseline constructibility/invalid-wire assertion in `_codecTests` when `leaves.isEmpty` (referencing the codec and root type so neither import is unused, or skip emitting `intentImport` when unused).

### 17. `ModulePlugin` emits uncompilable `registerDescriptors` with zero imports for declared descriptor types (`lifecycle: true` + non-empty `descriptors`)
- **Location**: `lib/src/plugins/module/module_plugin.dart:124-142, 232-233`, `ModulePlugin.registerDescriptorsMethod` & `emit`
- **Defective code**:
```dart
      ..body = Block.of([
        for (final descriptor in module.descriptors)
          Code('registry.register($descriptor);'),
      ]),
  ...
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(moduleClass())));
```
- **Concrete failure**: `ecosystem_compiles_clean_test.dart:64-72` only tested `ModuleSpec(..., lifecycle: true)` with `descriptors: const []`. Passing `descriptors: ['Product.descriptor']` (as tested syntactically in `module_plugin_test.dart:44` and wired in `plugin_from_step_wiring.dart:59`) emits `registry.register(Product.descriptor);` with **no import for `Product`** -> guaranteed `undefined_identifier: Product` on `dart analyze`.
- **Fix approach**: Add `imports` (and/or `root`-based `TypeLibraryResolver` resolution for the receiver type of each `<Type>.descriptor` entry) to `ModuleSpec`/`ModulePlugin` and attach the `Directive.import`s on the emitted `Library`.

### 18. `SqlitePlugin` emits `duplicate_definition` on fields named `row`/`get`/`upsert`, emits `unnecessary_cast` (`--fatal-infos` failure) on `Object?` fields, interpolates `$` in field names, and omits imports for non-core field types
- **Location**: `lib/src/plugins/sqlite/sqlite_plugin.dart:52-107`, `SqlitePlugin._sqliteDataSource`
- **Defective code**:
```dart
    final columnMethods = <Method>[
      for (final field in entity.fields)
        method(
          name: field.name,
          returns: refer(field.valueType),
          body: "return row['${field.name}'] as ${field.valueType};",
        ),
    ];
    ...
          fields: [
            finalField(name: '_store', type: core('ZfaStore')),
            finalField(name: 'row', type: refer('Map<String, Object?>')),
          ],
          methods: [...columnMethods, upsertMethod, getMethod],
```
- **Concrete failure**:
  1. Any entity declaring a field named `row`, `get`, or `upsert` produces a **compile error (`duplicate_definition`)** colliding with `final Map<String, Object?> row`, `get(Object key)`, or `upsert(Entity value)`.
  2. Any field typed `Object?` emits `return row['payload'] as Object?;` -> **`unnecessary_cast` under `dart analyze --fatal-infos`** (explicitly forbidden by AGENTS.md rule 2).
  3. Any field with a `$` in its Dart identifier (`price$cents`) interpolates inside `"return row['${field.name}']..."` -> **`undefined_identifier`**.
  4. Non-core field types imported from sibling libraries (e.g. `Currency`, `Address`) are never imported -> **`undefined_class`**.
- **Fix approach**: Rename the internal row holder or prefix column accessors (`column<Pascal>` or guard/rename `row`/`get`/`upsert`), omit `as ${field.valueType}` when `field.valueType == 'Object?'`, escape `field.name` with `literalString(field.name, raw: true)`, and resolve/import non-core field types via `TypeLibraryResolver`.

### 19. `UseCasePlugin` input-validation, `outputPath` slicing, `coreVersion` forwarding, and `ZFA005` enforcement gaps
- **Location**:
  - `lib/src/plugins/usecase/usecase_plugin.dart:146-156` (`plan`: missing `coreVersion` on `generatedFile`), `369-373` (`_resolveTypeImports`: unchecked `substring('lib/'.length)`)
  - `lib/src/plugins/usecase/usecase_spec.dart:171-382` (`UseCaseSpec.problems`)
- **Defective code**:
```dart
// usecase_plugin.dart:146-156
        generatedFile(
          path: spec.resolvedOutputPath,
          spec: _library(
            spec,
            typeImports: typeImports,
            coreVersion: coreVersion,
          ),
        ), // <-- omits coreVersion: coreVersion
// usecase_plugin.dart:369-373
    final ownLibraries = <String>{
      if (packageName != null)
        for (final spec in usecases)
          'package:$packageName/${spec.resolvedOutputPath.substring('lib/'.length)}',
    };
```
- **Concrete failure**:
  1. **Corrupted `ownLibraries` for non-`lib/` `outputPath`**: `_pathProblems()` allows `outputPath: 'bin/fetch.dart'`, and line 371 unconditionally slices `.substring(4)` without `startsWith('lib/')` (unlike `UseCaseTestEmitter:102`), producing `'package:app/fetch.dart'` and mistakenly dropping real imports of `lib/fetch.dart`.
  2. **Raw `RangeError` on empty dependency**: `UseCaseSpec.problems` accepts `dependencies: ['']`; `dependencyFieldName('')` (`naming.dart:38`) crashes with raw `RangeError (index): Invalid value: Valid value range is empty: 0` instead of `ZfaMisuseError`.
  3. **Empty `name`**: `UseCaseSpec(name: '', ...)` passes `problems` and emits `lib/src/domain/usecases/.dart`.
  4. **Silent `ZFA005` violation**: `UseCaseSpec.problems` accepts concrete `*DataSource`/`*Provider` entries in `dependencies` (e.g. `'RemoteUserDataSource'`), emitting a `*UseCase` that immediately fails `zfa proof check` with **`ZFA005` (`dependencyInversion`)**, contradicting `UseCaseFactory`'s own contract.
  5. **Dropped `coreVersion` on `generatedFile`**: If an ephemeral use case's `shell.imports`/`shell.typeImports` references `zorphy_annotation` alongside `zuraffa_core` on `dev.68+`, `CodeBuilderFactory.emit` never remaps/strips it because `coreVersion: coreVersion` was omitted on line 146.
- **Fix approach**: Pass `coreVersion: coreVersion` to `generatedFile(...)` at line 146; guard line 371 with `if (spec.resolvedOutputPath.startsWith('lib/'))`; validate in `UseCaseSpec.problems` that `name.trim().isNotEmpty`, every dependency is non-empty and does not end with `DataSource` or `Provider` (`ZFA005`).

