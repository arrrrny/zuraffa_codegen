# AGENTS.md — zuraffa_codegen (Zuraffa v8 Layer 2 — the hand-written generator)

<!-- misfire-rule:begin -->
## ZURAFFA MISFIRE RULE (HARD, NON-NEGOTIABLE — HARDCODED TOP RULE)

**On ANY misfire (test failure, compilation error, runtime crash, unexpected output) related to zuraffa:**

1. **STOP IMMEDIATELY** on the first misfire.
2. **Report the issue** to zuraffa GitHub (`arrrrny/zuraffa`) with: the command that failed, expected vs actual output, and root cause.
3. **Continue with a workaround** to make the task pass (e.g., skip the failing test, use an alternative approach, or mock the failing component).
4. **Track the workaround rigidly** in the git-tracked `.workarounds/<slug>/workaround.md` folder (prefer `/skill:speckit-workaround-record`) with **why** (the misfire + root cause), **what** (exact files, lines, symbols, or skipped tests changed), the **opened GitHub issue link**, the **proper implementation plan**, and **exit criteria** — AND add an inline `WORKAROUND(<slug>): <issue-url> — .workarounds/<slug>/workaround.md` comment at every workaround site in the code.

**On ANY misfire related to the repo itself (not zuraffa):**

1. **STOP IMMEDIATELY** on the first misfire.
2. **Report the issue** to the repo's GitHub with full details.
3. **Continue with a workaround** to make the task pass.
4. **Track the workaround rigidly** in the git-tracked `.workarounds/<slug>/workaround.md` folder (prefer `/skill:speckit-workaround-record`) with **why**, **what**, the **opened GitHub issue link**, the **proper implementation plan**, and **exit criteria** — AND add an inline `WORKAROUND(<slug>): <issue-url> — .workarounds/<slug>/workaround.md` comment at every workaround site in the code.

When the upstream/tracking issue is resolved, remove the workaround and land the proper implementation with `/skill:workaround-whole <slug>`.

This rule takes precedence over all other rules. Never skip a misfire, rationalize it away, or leave an untracked workaround in code.
<!-- misfire-rule:end -->

> **Authority:** `arrrrny/zuraffa#2259` (epic) defines the three-layer architecture and its hard constraints. This file restates only the rules a contributor must apply when touching THIS package.

## What this package is
The **only hand-written generator** in the Zuraffa v8 stack. It reads `zuraffa_core`'s descriptor types (`ZorphyEntityDescriptor<T>`, `@ZorphyIntent`, `ZfaTypeRegistry`) and emits **all** of `zuraffa`, `zuraffa_flutter` and every plugin as `*.zfa.dart` / `*.zorphy.dart` parts. It is a **dev-time-only** dependency for every consumer and never ships in a runtime import graph.

## Non-negotiable rules
1. **Input contract = kernel descriptors.** Resolve types through the analyzer **from `zuraffa_core`'s public API**; never regex-over-source, never re-declare a kernel type here.
2. **100% `package:code_builder` emission, zero `StringBuffer`** (inherited from the zorphy constitution). Emitted code must pass `dart analyze --fatal-infos` with no `unnecessary_question_mark`, `unused_import`, `unnecessary_cast`.
3. **Deterministic output.** Same input → byte-identical output. No timestamps, no absolute paths, no hash-order iteration. Golden tests pin the bytes.
4. **Every generator ships two tests:** a golden on a checked-in fixture, and a `compiles-clean` test that runs `dart analyze` on the emitted output (`build_test`).
5. **Output is colocated.** Like zorphy v3, a generator writes `<library>.zfa.dart` beside the input library as a plain `build_to: source` part — never a reserved `_br_/` mirror tree.
6. **No hand-written `lib/` in Layer 3.** If a change to a generated package cannot be expressed as a generator change, the change is wrong — fix the generator.
7. **Wire and persistence types are zorphy archetypes.** A type that crosses a wire or persistence boundary — anything declaring `toWire()` / `fromWire()`, anything stored by a `Zfa*Storage` seam — is an **abstract `$<Name>` spec** carrying a `@Zorphy*` annotation in a library with `part '<name>.zorphy.dart';`. Zorphy generates the concrete sibling, and with it the wire codec, `copyWith`, value equality and boundary validation. A hand-written **concrete** class declaring `toWire`/`fromWire` is the drift this rule stops: the codecs diverge from the generated ones, nullable fields lose their clearing `copyWith`, and every field becomes a mutant the gate has to kill by hand. Behaviour-only types (phase bindings holding closures, codecs, conflict strategies, handler typedefs) stay hand-written and must **not** declare wire codecs. Enforced by `ZFA010` in `BoundaryHygieneAuditor`, so `zfa proof check` fails on a violation.
8. **No `Impl` suffix, and no numeration in type or file names.** A class is named for its ROLE, never for WHAT it is mechanically: the `*Impl` suffix (and a bare `class Impl`) describes the mechanism instead of the role — use `ProductRepository` / `DataProductRepository`. Never put an architectural layer number (`Layer2`, `Layer3`) or a version number (`V2`, `V3`) in a class, mixin, extension or file name; name it after the domain role it plays (`DurableStorageFactory`, `DiBootstrapFactory`, `PersistenceMechanism`, `BoundaryHygieneAuditor`). A number in a name couples the symbol to the index that moves the first time a tier splits or collapses, and every reference goes stale with it. Architectural *terms* without digits (`ZfaLayerSpec`) are fine.
9. `dart analyze --fatal-infos` clean, `dart test` green, on every commit.
10. **Commit identity is pinned; trailers are allowed.** GitHub credits a commit
   to an account by its **email**, so the address is part of the package's
   attribution record, not a local preference. Commit as
   `ARRRRNY <ahmettok@gmail.com>` — and, as the review
   bot, as `zuraffa-review[bot] <326983185+zuraffa-review[bot]@users.noreply.github.com>`
   — never under a personal `*@users.noreply.github.com` address. `.mailmap`
   records the addresses that already slipped through, including
   `arcadya@users.noreply.github.com`, which credited the unrelated account
   Arcadya with `5c37db2`.

   A `Co-Authored-By:` trailer is **permitted**. This rule used to forbid one and
   shipped a `commit-msg` hook to reject it; the ban was lifted because it cost
   more than it bought — a violation was silent until a commit already existed,
   the fix was an amend or a force-push, and a workflow that wrote a commit
   message could trip it. Co-authorship is a truthful attribution, and the
   address pinning above is the part that actually protects credit. The hook is
   deleted; `scripts/install_hooks.sh` clears `core.hooksPath` for clones that
   installed it.
11. **Test files are paired 1:1 with hand-written `lib/src/` sources.** Every
   non-generated `lib/src/<path>/<file>.dart` source must have an asserting
   `test/<path>/<file>_test.dart`; for example,
   `lib/src/skew/skew_contract.dart` pairs with
   `test/skew/skew_contract_test.dart`, and `lib/src/version.dart` pairs with
   `test/version_test.dart`. Combined test files do not satisfy the pair.
   Generated `.g.dart`, `.zfa.dart`, and `.zorphy.dart` parts are exempt, and a
   removed source is not a violation — the auditor pairs only sources that still
   exist. The gate is
   `dart run tool/mutation_gate.dart --check-tdd-pairing --all`, which audits
   the whole `lib/src/` tree and is what CI runs; add the source and paired
   test in the same PR. `--check-tdd-pairing` without `--all` stays available
   for a quick local pass over only the files changed against `origin/master`,
   but it is not the merge gate.
12. **Entities and value types are generated by the `zorphy` CLI — never hand-written.** Scaffold an archetype with `zorphy create --archetype <entity|value|union|state|intent> --name <Name> --field <name:type> [--field ...]` (add fields later with `zorphy add-field`, variants with `zorphy enum`), then emit the part with `zorphy build` (or `zorphy watch`); `zorphy list`, `zorphy validate` and `zorphy doctor` are the inspection and health commands. **If the CLI is not installed, install it** — `dart pub global activate zorphy` (or `zorphy self-update` for a new version) — and then run the command you needed. Falling back to hand-writing a `$<Name>` archetype, or hand-editing a `*.zorphy.dart` part, is never the fallback: the CLI is what keeps the generated surface consistent with the current `zorphy` release, and a hand-typed archetype is the drift rule 7 stops. A generated part is regenerated, never patched.

## Mutation gate (`scripts/mutation_gate.sh`)

The fleet has **one gate**, published as `zuraffa_mutation_gate`: scope parsing,
shard partition and manifest emission, report grading, the generated-output
policy, and running `mutation_test` itself. `zorphy`, `zuraffa_core` and this
repo all run it through a thin adapter (`scripts/mutation_gate.sh`) that holds
only their own configuration. Do not fork it, and do not add behaviour to a
repo-side script: a third copy of the gate is how the three repos drifted into
three shard counts and three engines.

This repo converged in `8.0.0-dev.10`: its textual mutant runner, its scope
resolver (`MutationConfig` / `parseMutationConfig` / `resolveScopeFiles`), its
shard maths (`shardScopeFiles` / `renderShardConfig`, `ShardSpec`) and its report
model are deleted. The engine is `mutation_test`; `--run <config>` sweeps and
grades in one step.

What stays here, because it is not a mutation concern:

- `tool/mutation_gate.dart --check-tdd-pairing [--all]` — every hand-written
  `lib/src/**` source needs a paired `test/**_test.dart`. Generated parts
  (`*.zorphy.dart`, `*.g.dart`, `*.zfa.dart`) are exempt, as they are from
  mutation scope: they are builder output, pinned by the contract suite the same
  descriptors emit.
- `mutation-scope.xml` and its two siblings — a declared `<files>` list in
  `mutation_test`'s own schema (`<commands><command group="test">`). Never a
  `<target>` directory: that hides its own contents, so a new file enters the
  sweep without a line changing in any diff.
- `mutation-scope-exempt.txt` — the sources the sweep does not grade, one
  `<path><TAB><reason>` per line. A hand-written `lib/**/*.dart` file must be in
  a manifest or in this file, in the PR that adds it: `test/release/
  mutation_scope_inventory_test.dart` fails otherwise, and fails on an
  unreasoned entry, a ghost entry, or any generated output named in either. The
  reason on each line is what separates a declared exemption from a file nobody
  remembered to list — never add one without the measured mutant count behind it.
- `dart test test/mutation ...` in a `<command group="test">` — the pairing
  module's own suite. `mutation_test` aborts a sweep whose command fails on
  unmodified code, so a command naming a deleted test directory turns the gate
  red before its first mutant (`8.0.0-dev.10` did exactly that).

The pull-request gate sweeps ONE manifest. The other three are swept by
`Mutation secondary sweep` (`.github/workflows/mutation-secondary.yaml`),
nightly, one manifest per night, sharded by file through
`scripts/mutation_secondary.sh`: it runs `mutation_test` on the manifest,
grades the report with the shared gate and files one issue per distinct
survivor (label `mutation-survivor`, deduplicated by a marker in the body, so
a rerun updates nothing and never duplicates). A manifest that no workflow or
script sweeps fails `test/release/mutation_scope_inventory_test.dart`, so a new
scope declaration cannot land where nothing runs it.

## The gate rules that keep CI honest

13. **The backlog only shrinks.** `mutation-scope-exempt.txt` is a to-do list, never a verdict: `mutationBacklogBudget` in `test/release/mutation_scope_inventory_test.dart` is the ceiling the entry count is compared against, and the constant moves DOWN in the PR that promotes a file. Adding an entry without lowering the budget fails CI; raising the number is a reviewed decision that needs a reason in the PR body. The backlog is worked down by `zmutation_gate ratchet` from `zuraffa_mutation_gate` (`.github/workflows/mutation-ratchet.yaml`, every eight hours at :47 UTC), naming this repo's layout with `--registry mutation-scope-exempt.txt --inventory test/release/mutation_scope_inventory_test.dart`: it censuses the registered files with `--measure-weights`, promotes the cheapest batch that fits its budget into `mutation-scope.xml`, sweeps only that batch, and — on zero survivors — lowers this constant in the same commit and opens a PR (when the repository forbids GitHub Actions from creating pull requests, it files the batch as an issue carrying a compare link instead, and the promotion step — `scripts/mutation_ratchet_promote.sh`, gated by `test/release/mutation_ratchet_promote_test.dart` — closes that record by itself as soon as a PR for the batch exists). Survivors revert the batch and open one issue naming the exact mutants, so the next pass knows which assertions are missing instead of re-deriving them. The job stands down while a promotion PR is open, so a faster clock cannot rewrite the batch under review — a promotion counts when it is merged, not when it is opened. The ratchet only ever lowers the number; it never adds an exemption, so a batch that cannot land is a finding about the tests, not a reason to widen the registry. **A file may only be promoted when the scope's `<command>` actually runs its tests.** The command is the suite a mutant is judged by: `mutation-scope.xml` runs `dart test test/mutation test/core test/plugins test/dda …`, and a `lib/src/cli/**` promotion names that file's paired suite (`test/cli/<file>_test.dart`) in the same command. Promoting one of those without widening the command makes every mutant survive, and the report then looks identical to a file with no assertions — which is why the ratchet prints an explicit diagnosis when every mutant in a batch survives. Widen the command to a suite that exercises the files first: the cost is smaller than it looks (`test/core` instead of `test/core/builder` was +12s per mutant and unlocked 29 files; adding `test/dda` was +6s and unlocked 10), and the whole suite is ~3 minutes. Measure the delta before assuming a domain is unaffordable: adding `test/cli/exit_protocol_test.dart` was +7s per mutant, while the whole `test/cli` tree was +148s (152s → 300s, measured on a lane host) — 104s of it the three compile-and-spawn gates (`scaffold_verify_test.dart`, `proof_subprocess_test.dart`, `zfa_executable_test.dart`) that `ci.yaml`'s `dart test -j 2` already runs once. Width is a choice, not a duty: name the suites that grade the files you promote, not the trees that happen to contain them.
14. **An unkillable mutant is a source-shape finding, not an exclusion.** `mutation_test` does not classify equivalent mutants, so a survivor means a missing assertion or code that hides the change — and the answer to both is to change the code or the tests, never the scope. Two observed shapes: `[names].join(', ')` inside an emitter is equivalent to `join(',')` because `dart_style` re-spaces the emitted call, so the fix is a named `callArguments(spec)` seam asserted directly; a `b.directives.add(...)` that `emit()` already produces is deleted, because a call whose removal changes nothing cannot be killed. Excluding a file is only for "this cannot run inside a sweep" (a compiler spawn, a network), and the reason says which.

15. **A compiles-clean gate is mandatory for every emitter, and green means the emitted file compiles against the real dependency.** The per-plugin unit suite asserts what the emitter *says* — substrings, and `parseString(...).errors.isEmpty`, which is syntax, never semantics. That is how `RoutePlugin` shipped `ZfaRoute(path: path, name: name, middleware: [...])` against a kernel decorator that took one positional argument: every generated `<View>Route` in the fleet was uncompilable and the whole suite was green (`#184`). A gate writes the emitter's real output into a throwaway package with a real `pubspec.yaml`, resolves the actual `zuraffa_core` / `zuraffa` version, and runs `dart analyze` over it; when the emitter calls a kernel type, the gate also probes that type by name (`import 'package:zuraffa_core/zuraffa_core.dart'`) with the exact argument shape the emitter passes, so a re-export cannot hide the mismatch. Enforced by `test/release/compiles_clean_inventory_test.dart`: the gate count has a floor, a gate that stops running `analyze` or writing a `pubspec.yaml` fails, and a gate whose plugin is gone fails. Add the gate in the same PR that adds the emitter.

16. **The compiled-consumer gate is mandatory: `scripts/verify_consumer_fixtures.sh`.** Per-emitter gates prove one emitter's output; this one proves the whole emitted *application* compiles and runs, which is the only shape that caught the `zuraffa_agent#220`/`#256` chain of defects (`#637` -> `#639` -> `#643` -> `#648`). It materializes the `zuraffa_ui`- and `zuraffa_agent`-shaped fixtures under `scripts/consumer_fixtures/`, replays each `chain.yaml` through the real `zfa make`, asserts every path in `expected.txt` (a truncated chain can exit 0), and runs `dart pub get`, `dart run build_runner build`, `dart analyze --fatal-infos` and `dart test -j 2` on each consumer package. It is a required job in `.github/workflows/ci.yaml` and runs in `.github/workflows/release.yml` before the publish dry-run — **a release must not publish until it passes** (Oracle Ruling 5). Adding a consumer shape is a new fixture directory, never a weaker chain; `test/release/consumer_fixtures_gate_test.dart` holds the script, both chains and the wiring honest.

## Proof rules (`zfa proof check`)

`BoundaryHygieneAuditor` (`lib/src/proof/boundary_hygiene_auditor.dart`) is the single source of truth: the `BoundaryRule` enum carries each rule's wire code and `fixHint`. **A rule added to the enum is added to this table in the same PR** — `test/proof/proof_rules_doc_test.dart` fails when the two drift. The codes are stable wire tokens; never renumber one. Default grade is `error` unless the row says otherwise; `--strict` changes exactly one row.

| Code | Raised when | Grade | `--> fix:` |
| --- | --- | --- | --- |
| `ZFA000` | a file does not parse (every parser diagnostic is surfaced verbatim: a file that does not parse can be proven by none of the other rules) | `error` | fix the syntax error, then re-run the proof check |
| `ZFA001` | CRUD axis. Directory membership is by path segment: a file under a `repositories/` segment holding an abstract interface whose name does not end `Repository`; a class implementing a `*Repository` while not under a `datasources/` segment; or one that is, but is not named `*DataSource` | `error` | name domain interfaces `<Entity>Repository` and put concrete `<Entity>DataSource` classes in `lib/src/data/datasources/` |
| `ZFA002` | behavioral axis: the same three checks for `services/` / `*Service`, `providers/` and `*Provider`. On a `zuraffa_core` kernel tree the `data/providers` placement check does not apply: the kernel's effect-domain layout (`durable/` + `runtime/`) puts concrete providers beside their ports (#1183) | `error` | name domain interfaces `<Capability>Service` and put concrete `<Capability>Provider` classes in `lib/src/data/providers/` |
| `ZFA003` | a class, mixin, enum, extension type or typedef whose name ends `Impl`, or a file whose stem ends `_impl` | `error` | rename the type or file after the role it plays (Generator, Emitter, Factory) — never an `*Impl` implementation detail |
| `ZFA004` | a file with a `domain` or `presentation` path segment imports `package:flutter` (a Flutter plugin's `presentation/` is exempt from the flutter-import half: it is Flutter widget code by design, #756), a `/data/datasources/` or `/data/providers/` URI, or calls `.fromWire(...)` / `.fromTrusted(...)` — a pure layer takes decoded values, it does not decode; and a `ZfaDurableUseCase.buildTask` body carries hand-written wire plumbing (`.fromWire(...)` / `.toWire(...)`) — durable wire codecs are generated, never hand-written | `error` | move flutter/data/platform code out of domain & presentation; decode external maps at the data boundary with `.fromWire`, not in the pure layer; for a durable task, declare the phase wire types and let the generator derive the codecs |
| `ZFA005` | a `*UseCase` / `*Controller` declares a field typed `*DataSource` or `*Provider` | `error` | depend on the `*Repository` / `*Service` interface, never a concrete `*DataSource` / `*Provider` |
| `ZFA006` | a method on a `*Repository`, `*Service`, `*UseCase` or `*Controller` does not return `Result<...>` and take `ZfaContext` as its last parameter. A `*Controller` is graded only when it extends a Zuraffa base type, and an `@override` of a member declared by an extended Zuraffa base type is exempt (`ZfaUseCase.execute`'s signature is the framework's own, #756). A private method is an implementation detail and is never graded (#858). A `ZfaStreamUseCase`'s declared helpers are never graded: the overridden `execute` is its entry point and the stream's item type carries the per-item outcome, including a typed failure with its identity, which a `Stream<Result<...>>` wrapper would lose (#858). `buildTask` on a class extending `ZfaDurableUseCase` is exempt (the declarative phase-graph factory). A static member is never graded (no instance boundary), and neither is a getter or setter (it cannot take another parameter, #1183). A lifecycle `dispose()` (parameterless, `void` or `Future<void>`) is exempt as well: it releases resources rather than serving a request, matching the kernel's own disposal contracts (`ZfaStoreAdapter.dispose`, `ZfaPlatformPort.dispose`), #1338. On a `zuraffa_core` kernel tree a bodiless declaration on an abstract class is the framework contract it defines (a capability port in `lib/src/runtime/service/` or a base template such as `ZfaUseCase`/`ZfaController`/`ZfaDurableUseCase`, whose `call` is the boundary), and a concrete kernel service's synchronous member (a value read or an in-process mutation) or parameterless `Result`-answering operation is a value accessor, so neither is graded; a concrete kernel member returning `Future`/`Stream`/`FutureOr` without answering `Result` is still graded, and so is a concrete method on an abstract kernel class (#1183). A `@ZorphyValue` archetype is a value model, not a boundary, so none of its members is graded by `ZFA006` (#2753); the framework-canonical `Object` overrides (`==`, `hashCode`, `toString`) are exempt on every class, not only on Zuraffa-base subclasses (#2753) | `error` | return `Result<T, AppFailure>` (or Future/Stream of it) and take `ZfaContext` as the last parameter; on a stream use case model per-item failure in the item type |
| `ZFA007` | a method on a repository, service, use case or controller takes a `bool` parameter (a static member is never graded, #1183; a setter is graded even though ZFA006 exempts it, and a kernel value read's bool is configuration, #1186); on a state model (annotated `@ZorphyState`, or named `*State` and extending a Zuraffa base type) a method takes a `bool` or does not return `AsyncSlice<T>`, or a `bool` field is named `isLoading`, `hasError` or `isSubmitting` | `error` | replace the boolean flag with an `AsyncSlice<T>` / explicit state — behavioral APIs take no lifecycle booleans |
| `ZFA008` | UI ↔ store contract skew, tree-scoped: a `*_screen.json` `UiScreenDocument` whose `bind` / `compareAtBind` URI names an entity, entity field, `@ZorphyState` field or `initialLocalParams` key the tree never declares (or an unknown scheme), a duplicated or missing `contractId`, or a codec registry beside the screen that disagrees with the document's rendered `contractId` set. A source-only audit never raises it. | `error` | align the `UiScreenDocument` binding paths and `contractId` selectors with the `@ZorphyState` / `@ZorphyEntity` fields and `ZfaTypeRegistry` |
| `ZFA009` | `ZfaTask.extractIdentity` reads the wall clock (`DateTime.now` / `DateTime.timestamp`), a random source (`Uuid`, `Ulid`, `Random`, `Stopwatch`), a process-seeded hash (`Object.hash` / `hashAll` / `hashAllUnordered`) or runtime context (`context.traceId` / `spanId` / `deadline` / `clock` / `cancellation` / `budget`) — a durable task identity must derive solely from canonical domain input fields. A bare tear-off (`DateTime.now` with no call) is flagged like the call | `warning`; **`error` under `--strict`** | pass deterministic intent fields (e.g., `input.orderId`) instead of runtime context, wall-clock reads or random generators |
| `ZFA010` | a concrete class declares a wire codec (`toWire` / `fromWire`) without a `<name>.zorphy.dart` part directive (rule 7 above) | `error` | declare the type as an abstract `$<Name>` spec carrying a `@Zorphy*` annotation and add a `<name>.zorphy.dart` part directive — never write a concrete class with a hand-rolled toWire/fromWire |
| `ZFA011` | a `dynamic` type annotation in a project source (builder output is exempt, #1246) | `error` | replace `dynamic` with `Object?` and decode payloads with `<Model>.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()` |
| `ZFA012` | `fromJson` / `toJson` as a declared member, a named-constructor call or an invocation in a project source (builder output is exempt, #1246) | `error` | replace fromJson/toJson with Zorphy `fromWire(..., mode: ZorphyWireMode.strict).getOrThrow()` and `toWire()` |
| `ZFA013` | a `HiveCePersistenceDescriptor` reference or a `ZfaPersistenceDescriptor.hiveCe(...)` call — the Hive backend is permanently out of scope (#79 ruling Q27) | `error` | use `ZfaPersistenceDescriptor.sqlite(...)` or `ZfaPersistenceDescriptor.fileWal(...)` — the Hive backend is out of scope |
| `ZFA014` | a `// ignore:` or `// ignore_for_file:` comment in a project source (builder output is exempt, #1246; a floor-compat `// ignore: deprecated_member_use` is exempt when the tree declares an xml floor below 7.4.0, #2669) — a suppressed warning is an unproven claim | `error` | remove the suppression and fix the underlying analyzer finding |
| `ZFA015` | a hand-written class under `lib/src/data/**`, `lib/src/domain/repositories/**`, `lib/src/domain/usecases/**` or `lib/src/di/**` whose shape matches a generated artifact (implements a `*Repository` / `*Service`, extends `ZfaUseCase` / `ZfaController` / `ZfaDurableUseCase`, or is a `register*` function) without the `GENERATED BY zuraffa_codegen` header — a consumer-app rule (`zfa proof check --app`), never raised on a package tree; a `*Service` implementation under `lib/src/data/providers/` is accepted for a port the app does not declare itself, because `ZFA002` mandates that location and a core port has no generator (#946) | `error` | regenerate with `zfa make`; if the shape cannot be generated, that is a zuraffa_codegen gap — file it, do not hand-write |
| `ZFA016` | a consumer app imports `package:get_it` or `package:provider` (`--app`), or a `ChangeNotifier` / `ValueNotifier` subclass lives outside `presentation/` | `error` | resolve through `ZfaContainer`; reactive state is `ZfaSignal` / `AsyncSlice` |
| `ZFA017` | a consumer app references a `CancelToken` (v7 cancellation), or imports a `package:zuraffa*` package resolved from a 7.x package (read from `.dart_tool/package_config.json`) (`--app`) | `error` | call `ZfaContext.throwIfCancelled()` and return `Result`; bump to the v8 line |
| `ZFA018` | a `DateTime.now()` / `Stopwatch()` / `Random()` / `Uuid()` read inside a phase body of a `ZfaDurableUseCase` (or a `@ZfaDurableTask` class) — `ZFA009` extended beyond `extractIdentity` (`--app`) | `error` | take time from `ZfaContext.clock` / `ZfaPhaseRuntime` and ids from `RandomIdService` |
| `ZFA019` | a federated plugin workspace disagrees with the canonical blueprint: the app-facing Flutter package does not endorse a platform implementation with `flutter.plugin.platforms.<os>.default_package`, the platform interface is not named `<name>_platform_interface` or declares no `verifyToken` / `ZfaPlatformPort`, workspace member versions drift, a member commits `dependency_overrides` or a v7/v2 constraint on the v8 line, the `ZfaModule` that names the platform contract does not dispose it in `stop()`, or the launch CI is missing or not a SHA-pinned, least-privilege caller of `zuraffa_ci` and the mutation gate with its local gate | `error` | endorse every platform implementation with `flutter.plugin.platforms.<os>.default_package`, name the interface `<name>_platform_interface` with a verified token, keep every member version in lockstep, drop `dependency_overrides` and v7 constraints, dispose the platform in `ZfaModule.stop()`, and commit hardened launch CI |
| `ZFA020` | in a consumer app (`--app`): the generated `zfa_xray.dart` calls `registerExtension` for an `ext.zuraffa.*` method, or writes a top-level X-Ray diagnostic field, outside an `assert` / `kDebugMode` guard; or any other file registers an `ext.zuraffa.*` extension (a bypass of the generated seam) | `error` | keep every registration and diagnostic field inside the generated seam's `assert` guard; `zuraffa_ui` attaches its tree/diff hook through `zfaXrayRegisterUiHook` |

`ZFA011`–`ZFA014` are the additive hygiene set. Note for contributors: `ZFA011`/`ZFA012` currently flag this package's own JSON-at-the-edge code (the `--json` report, the MCP stdio server, GraphQL) — tracked in `arrrrny/zuraffa_codegen#143`; do not add `// ignore:` to work around it (that is `ZFA014`).

`ZFA015`–`ZFA018` and `ZFA020` are the **consumer-application** family: `zfa proof check` proves a *generated package* is clean, and `zfa proof check --app <path>` proves a *consumer app* consumes that package completely. They are detected by `AppHygieneAuditor` (`lib/src/proof/app_hygiene_auditor.dart`), their codes and `--> fix:` hints stay on the one `BoundaryRule` enum, and a package-tree run (`audit()`) never raises them — they need the app's `lib/src/{data,domain,di}` layout to mean anything. `ZFA019` is the federated-workspace rule: tree-scoped like the app family, but raised by `BoundaryHygieneAuditor` through `FederatedPluginAudit` (`lib/src/proof/federated_plugin_audit.dart`) whenever a tree is recognized as a federated plugin workspace (a `<name>_platform_interface` member), and silent on every other tree.

The migration window is `.zfa/proof_allowlist.json` at the app root, `{"entries": {"<app-relative path>": {"reason": …, "issue": …, "expires": …}}}`. A **valid** entry (all three fields, non-empty) exempts every finding at its path. An entry missing one is itself a finding under the synthetic code `ZFA_ALLOWLIST_UNPROVEN` and **exempts nothing**, and an allowlist that does not parse is the same finding — a corrupt or unreasoned list can never be a silent exemption. `expires` is presence-checked metadata, not clock-enforced, so the gate's verdict stays deterministic (rule 3); the review reads the date.

The receipt phases (`ProofChainRunner`, `lib/src/proof/proof_chain_runner.dart`) report one synthetic diagnostic per offending artifact, outside the `ZFA0NN` family:

| Code | Meaning | Proof phase exit code |
| --- | --- | --- |
| `ZFA_RECEIPT_DRIFT` | a generated artifact's bytes no longer match its receipt's digest | `1` |
| `ZFA_RECEIPT_SKEW` | receipt metadata disagrees with the tree it describes (version skew) | `4` |
| `ZFA_RECEIPT_MISSING` | a `*.zfa.dart` artifact has no receipt | `3` |

`ProofReport.exitCode` (the `exitCode` field of the `--json` report) is the first failing phase's own code — `0` clean, `1` drift, `2` boundary violation, `3` missing receipt, `4` version skew. It is **not** the process exit code: `bin/zfa.dart` maps the command onto `ExitProtocol` (`0` pass, `1` fail, `2` usage, `3` skew drift, `4` conflict). Read the phase from the report, the verdict from the process.

**`--strict` promotes exactly one rule, `ZFA009`.** `--json` prints the `ProofReport.toJson()` wire form on stdout and nothing on stderr, so a CI log is one `jsonDecode` away from the verdict; `test/cli/proof_subprocess_test.dart` pins that contract through the real `bin/zfa.dart`. The wire form carries `summary` (errors / warnings / total) and `byCode` (per-`ZFA0NN` counts, ordered by code) so a consumer gates on `exitCode == 0` and names what failed without walking the diagnostic list.

## Version policy (prerelease-first)
`zorphy` and `zorphy_annotation` on the current `3.x` line pinned in `pubspec.yaml` (and mirrored by `lib/src/version.dart`), and `zuraffa_core: ^8.0.0-dev.N` only. Never `^2.x` / `^7.x`. Publishes on the `8.0.0-dev.N` line through `arrrrny/zuraffa#2257`, version-locked with `zuraffa_core` and `zuraffa`.
