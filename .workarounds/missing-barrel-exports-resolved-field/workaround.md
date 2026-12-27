# Workaround: missing-barrel-exports-resolved-field

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/1960
- **Source**: `EXAMPLE_PLAN.md` (`REQ-08: Built-in Emitter Plugins — Domain, Data & Infrastructure`), `zuraffa_codegen@8.0.0-dev.68` (`d6493ad5`)
- **Status**: active

## Why
`lib/zuraffa_codegen.dart` exports `EntityDescriptor` and `SyncPlugin`, but does not export `ResolvedField` (or `EntityIntrospection`, `EntityFieldResolver`, `ZorphyArchetype`, `PatternField`, `ServiceMethodSpec`, `ServiceReturnKind`, `StorePersistence`). `SyncPlugin.plan()` calls `entity.fields.firstWhere((field) => field.name == entity.principalKey)` and throws raw `StateError: Bad state: No element` when `fields` is empty. Importing `package:zuraffa_codegen/src/...` in `example/` would trigger `implementation_imports` under `dart analyze --fatal-infos` (and `// ignore:` is forbidden by `ZFA014`).

## What
- `example/bin/scenarios/req_06_10.dart`: In `verifyReq08DomainDataInfraPlugins()`, runs the other 10 domain/data/infra plugins normally and records `SyncPlugin` as a tracked workaround after verifying it fails with `StateError` when `EntityDescriptor.fields` is empty (cannot construct `ResolvedField` via public barrel).
- `EXAMPLE_PLAN.md`: Marks `REQ-08` as `WORKAROUND(#1960)` and logs the row in Section 6.

## Proper implementation plan
1. Export `ResolvedField`, `EntityIntrospection`, `EntityFieldResolver`, `ZorphyArchetype`, `PatternField`, `ServiceMethodSpec`, `ServiceReturnKind`, and `StorePersistence` from `lib/zuraffa_codegen.dart` (or re-export from the owning plugin libraries).
2. Update `SyncPlugin._syncAdapter` to throw a typed `ZfaMisuseError` with a `fixHint` when `entity.principalKey` is absent from `entity.fields`.
3. Add a regression test importing only `package:zuraffa_codegen/zuraffa_codegen.dart`.

## Exit criteria
- `example/bin/scenarios/req_06_10.dart` constructs `ResolvedField` from `package:zuraffa_codegen/zuraffa_codegen.dart` and asserts deterministic `SyncPlugin.plan()` output with zero workaround comment.
- Issue `#1960` is closed.
