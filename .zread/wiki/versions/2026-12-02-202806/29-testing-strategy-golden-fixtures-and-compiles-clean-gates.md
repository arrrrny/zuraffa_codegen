The zuraffa_codegen test suite is not a single pyramid but a **layered set of fail-closed gates**, each answering a different question about emitted code: *are the bytes stable, does the output parse, does it type-check, and is the generator itself conformant?* This page explains how those gates fit together, why the golden-plus-compiles-clean pairing is non-negotiable, and how the repository turns its own source tree into a test subject. It is written for contributors who need to add a plugin, modify an emitter, or understand why a green substring assertion is not trusted as proof of correctness.

## The Two-Test Contract

The foundational rule is stated in one line of the contributor constitution: **every generator ships two tests** — a golden on a checked-in fixture, and a `compiles-clean` test that runs `dart analyze` on the emitted output. This pairing exists because the per-plugin suites only assert substrings and `parseString(...).errors.isEmpty`, which verify *syntax, never semantics*. That gap is precisely how five emitted-code compile blockers (super-call ordering, `Result.success<…>`, nullable `sliceFor`, non-required `RouteParams`, a self-recursive view getter) all passed CI while the suite stayed green.

Sources: [AGENTS.md](AGENTS.md#L8-L15), [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L11-L27)

The two tests are complementary rather than redundant. The golden test pins **determinism** — same input must yield byte-identical output, with no timestamps, absolute paths, or hash-order iteration. The compiles-clean test pins **validity** — the output must survive a real analyzer. Neither alone is sufficient: a golden can pin bytes that do not compile, and a compiles-clean run can pass on output that drifts between runs.

Sources: [AGENTS.md](AGENTS.md#L11-L12), [skin_plugin_test.dart](test/plugins/skin/skin_plugin_test.dart#L11-L22)

```mermaid
flowchart TD
    A[Plugin.emit / plan] --> B{Gate Applied}
    B -->|Syntax| C["parseString(...).errors.isEmpty"]
    B -->|Determinism| D[Golden Fixture Byte Diff]
    B -->|Semantics| E["Compiles-Clean: dart analyze"]
    B -->|Structure| F[AST Invariant Checks]
    C --> G[Fast, in-process, per-plugin]
    D --> G
    F --> G
    E --> H[Slower: temp package + pub get + analyze]
    style D fill:#e8f0ff,stroke:#3366cc
    style E fill:#e8f0ff,stroke:#3366cc
```

## Golden Fixtures: Pinning Determinism Byte-for-Byte

Golden fixtures live under `test/fixtures/` and come in two flavors: **artifact goldens** that pin emitted source, and **evidence goldens** that pin a deterministic report. The skin emitter is the canonical artifact example. Its fixture directory contains the input (`pubspec.yaml` declaring assets and fonts), the asset tree the scanner walks, and the pinned output `app_assets.golden.dart`. The test scans the fixture pubspec, emits `AppAssets`, and asserts the result equals the checked-in golden file exactly.

Sources: [skin_plugin_test.dart](test/plugins/skin/skin_plugin_test.dart#L100-L125), [app_assets.golden.dart](test/fixtures/skin/app_assets.golden.dart#L1-L15)

The fixture pubspec is deliberately richer than the inline test cases — it declares a directory asset, two font families, and multiple files — so the golden exercises the full expansion-and-sort logic in one pinned artifact. Because the emitted constant set is a pure function of the scanned spec, any drift in ordering, naming, or formatting shows up as a byte diff against the golden rather than a silent behavioral change.

Sources: [pubspec.yaml](test/fixtures/skin/pubspec.yaml#L1-L16), [pubspec_asset_scanner_test.dart](test/plugins/skin/pubspec_asset_scanner_test.dart#L57-L80)

The second flavor is the **evidence golden** used by the TDD verification auditor. The `sample-feature` fixture is a self-contained mini-repository: a `spec.md` with acceptance criteria, a `tdd/test-list.md` mapping behaviors to tests, a `tdd/cycle-log.md` recording red-green-refactor cycles, and the referenced test files. The auditor runs over a *copy* of this fixture in a temp workspace with no `.git`, so git history is empty and every DONE behavior deterministically classifies as LIKELY. The test then asserts the generated `verification.md` is byte-identical to the checked-in `golden-verification.md`.

Sources: [tdd_verify_test.dart](test/tdd_verify_test.dart#L7-L53), [golden-verification.md](test/fixtures/golden-verification.md#L1-L17)

| Fixture | Type | Pins | Consumed By |
| ------- | ---- | ---- | ----------- |
| `skin/pubspec.yaml` + `app_assets.golden.dart` | Artifact | Emitted `AppAssets` bytes | `skin_plugin_test.dart` |
| `sample-feature/` + `golden-verification.md` | Evidence | Auditor `verification.md` bytes | `tdd_verify_test.dart` |
| `.specify/memory/tdd-profile.md` | Config | Detected test-runner profile | `tdd_verify_test.dart` |
| `sample_external_plugin.dart` | Executable | stdio JSON-RPC plugin behavior | external loader test |

Sources: [tdd-profile.md](test/fixtures/.specify/memory/tdd-profile.md#L1-L20), [sample_external_plugin.dart](test/fixtures/sample_external_plugin.dart#L1-L29)

## Compiles-Clean Gates: From Syntax to Semantics

The compiles-clean gate is the semantic half of the two-test contract. Its mechanism is uniform across emitters: write the emitted source into a throwaway package on disk, run `dart pub get`, then run `dart analyze`, and assert both exit with code 0. The gate is organized into several files by domain, each covering the emitters that produce pure-Dart output. The core file covers state, controller, view, route-params, and route; the ecosystem file covers module, package, skeleton, composite, and vocabulary; and dedicated files cover skin, form, theme, and i18n.

Sources: [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L28-L78), [ecosystem_compiles_clean_test.dart](test/plugins/ecosystem_compiles_clean_test.dart#L29-L98)

```mermaid
flowchart LR
    A[Plugin.emit output] --> B[Create temp package]
    B --> C[Write pubspec + lib file]
    C --> D["dart pub get"]
    D --> E["dart analyze"]
    E --> F{exit code == 0?}
    F -->|yes| G[GATE PASS]
    F -->|no| H["GATE FAIL: emitted output does not compile"]
    style G fill:#e6f4ea,stroke:#34a853
    style H fill:#fce8e6,stroke:#ea4335
```

A subtle but critical design point is **dependency resolution**. The emitted units reference framework symbols from the real `zuraffa` package, so the gate must locate that package root from the resolved `package_config.json`. The resolver handles two layouts: a hosted `zuraffa` dependency (its own config entry) and the monorepo git checkout where `zuraffa` is the *parent* of `zuraffa_core`. When neither resolves, the gate does not silently pass — it either skips with an explicit reason or fails, on the principle that the gate must hold in CI and never skip quietly.

Sources: [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L173-L200), [ecosystem_compiles_clean_test.dart](test/plugins/ecosystem_compiles_clean_test.dart#L100-L159)

The gates also encode **scope exclusions with justification**. The router emitter is excluded from the core compiles-clean file because a `GoRoute` builder must return a Flutter `Widget`, which cannot be analyzed in a pure-Dart package with no Flutter SDK. `TuiPlugin` is excluded from the ecosystem file because its output imports `package:zuraffa_tui`, an unresolved dependency that would report an error unrelated to the defect under test. These exclusions are documented in the test docstrings so a reader knows the gap is deliberate, not an oversight.

Sources: [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L24-L27), [ecosystem_compiles_clean_test.dart](test/plugins/ecosystem_compiles_clean_test.dart#L22-L28)

The skin compiles-clean gate adds **collision coverage** beyond the happy path: it proves the emitter deduplicates constant names when two font families share a `family:`, and when two asset paths (`arrow_left.svg` and `arrow-left.svg`) derive the same constant name. Both are real review findings that a substring test could never catch, because the emitted text looks correct until the analyzer reports a `duplicate_definition`.

Sources: [skin_compiles_clean_test.dart](test/plugins/skin/skin_compiles_clean_test.dart#L31-L55)

## Structural Validity: The AST Fallback

Not every emitter can be run through a live analyzer. The v8 data-layer plugins (mock, di, cache, sync, sqlite, strategy, usecase, service) emit files that import `package:zuraffa/zuraffa.dart` and reference app-level types like `Product` and `PricingService` that exist only in the consumer's Layer 3 package. A real analyzer run there would fail on unresolved imports rather than on the defects under test. The `emitted_dart_validity_test.dart` gate is the documented fallback: it parses each emitted file and asserts the **structural invariants** whose violation makes output uncompilable.

Sources: [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L35)

The gate checks exactly three bug classes, each a real review finding. First, no top-level function or method may appear (catches an instance member emitted at library scope, such as a top-level `return this;`). Second, every non-late `final` instance field must be initialized by a constructor or inline (catches a `final` field no constructor sets). Third, every index target `x[...]` must name a declared field, parameter, or local (catches a column accessor reading an undeclared `row`). Each invariant is verified against the AST, not by substring.

Sources: [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L153-L212)

| Invariant | Bug Class It Catches | Detection |
| --------- | -------------------- | --------- |
| No top-level `FunctionDeclaration` | Instance member at library scope | AST declaration walk |
| Initialized non-late `final` fields | Uninitialized final field | Constructor + initializer scan |
| Declared index targets | Undefined `row` accessor | Scope-set + `IndexExpression` walk |

Sources: [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L234-L317)

## Conformance Scans: The Repository Auditing Itself

A distinct family of tests turns the repository into its own test subject. These **conformance scans** walk `lib/` and `bin/` and fail the build when a source file violates an architectural rule. They are AST-based rather than regex-based precisely so that prose documenting a rule (comments, doc comments) is never mistaken for a usage. The dependency-direction scan asserts no file under `lib/` imports `package:zuraffa/`, because Layer 3 depends on Layer 2 and never the reverse; the guard matches `import`, `export`, deferred, and conditional directives alike.

Sources: [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L5-L11), [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L43-L81)

The code_builder conformance scan enforces the "zero `StringBuffer`" rule across all of `lib/` and `bin/`. It matches on *behaviour* — any `StringBuffer` instantiation, whether written as `new StringBuffer()` or a bare `StringBuffer()` (which the analyzer parses as a method invocation) — rather than on a class-name suffix, because an emitter can take many shapes. The one documented exemption is `lib/tdd_verify.dart`, the hand-written gate runner that emits no Zuraffa code and is out of scope by construction.

Sources: [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L188-L208)

The role-descriptive naming scan rejects any class or file whose name ends in `Impl` (or `_impl` for snake_case file stems), because the generator names every type after the role it plays — `FooGenerator`, `FooEmitter`, `BarFactory`. Each scan also carries a **detector self-test** that feeds it known-good and known-bad inputs, so the gate cannot pass by being silently broken (for example, a detector that flags nothing would fail its own `must reject` assertions).

Sources: [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L7-L12), [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L62-L94)

## The Mutation Gate and TDD Pairing

The mutation gate is the deepest layer: it proves the tests themselves are strong enough to catch injected faults. It combines two fail-closed capabilities — **TDD file-pairing** (every `lib/src/**.dart` must have a paired `test/**_test.dart` that actually asserts) and a **bounded, deterministic mutation runner** driven by `mutation-scope.xml`. The gate's own config pins a 100% kill-rate threshold: the strict gate exits non-zero unless `survivedCount == 0` and `timeoutCount == 0`, because a timeout is not a kill.

Sources: [mutation_gate_test.dart](test/mutation/mutation_gate_test.dart#L7-L12), [mutation-test.config.xml](mutation-test.config.xml#L1-L33)

The `enumerateMutants` tests are a masterclass in edge-case rigor. They prove the mutator flips boolean literals and swaps equality operators, but never mutates a token inside a line comment, block comment, string, raw string, or triple-quoted string — and that a raw string ending at its quote leaves the *following* code mutable. This matters because a naive mutator that corrupts comments or strings produces false survivors that erode trust in the gate.

Sources: [mutation_gate_test.dart](test/mutation/mutation_gate_test.dart#L85-L200)

The runner and reporter tests validate the gate's grading logic against seeded strong, weak, and timeout reports. They confirm a strict pass only at a 100% kill rate, that an empty report fails closed, that a `<error type="not covered by tests">` is counted as a blocked non-kill rather than a kill, and that counts accumulate across multiple `<testsuite>` blocks instead of being overwritten. The reporter test pins the exact survivor diagnostic and summary-line shape.

Sources: [mutation_gate_runner_test.dart](test/tdd/mutation_gate/mutation_gate_runner_test.dart#L35-L89), [mutation_gate_report_test.dart](test/tdd/mutation_gate/mutation_gate_report_test.dart#L8-L23)

```mermaid
flowchart TD
    A[mutation_test XML report] --> B{Shape?}
    B -->|compact mutant| C[parseReport mutant branch]
    B -->|xunit testsuite| D[parseReport xunit branch]
    C --> E{killed == total AND timeout == 0?}
    D --> E
    E -->|yes| F[strictPass: PASS]
    E -->|no| G[strictPass: FAIL]
    G --> H[Render survivor file:line:operator]
    style F fill:#e6f4ea,stroke:#34a853
    style G fill:#fce8e6,stroke:#ea4335
```

The pairing auditor has its own dedicated suite that classifies each case exactly: a paired source with an asserting test passes, a source with no paired test is a HIGH finding, a paired test with no `test()`/`group()` assertion is a HIGH finding, and every generated extension (`.g.dart`, `.zfa.dart`, `.zorphy.dart`) is skipped. It also verifies `--all` mode scans the whole tree while the default scans only changed files.

Sources: [tdd_pairing_auditor_test.dart](test/tdd/mutation_gate/tdd_pairing_auditor_test.dart#L7-L11), [tdd_pairing_auditor_test.dart](test/tdd/mutation_gate/tdd_pairing_auditor_test.dart#L29-L93)

## The TDD Verification Auditor

The `zfa tdd verify` auditor is itself tested with the golden approach described above, but its API surface is also pinned by focused tests. The auditor is **deterministic and fail-closed**: it reads a feature's `tdd/` evidence and git history, then emits a verdict from the `Verdict` enum (`PASS`, `PASS_WITH_GAPS`, `FAIL`, `BLOCKED`) and a per-behavior classification from the `Evidence` enum (`PROVEN`, `LIKELY`, `TEST_AFTER`, `NO_TEST`, `NOT_APPLICABLE`). Missing evidence is always a gap, never a silent pass.

Sources: [tdd_verify.dart](lib/tdd_verify.dart#L1-L45), [tdd_verify_test.dart](test/tdd_verify_test.dart#L31-L53)

Beyond the byte-identical golden, the suite proves three fail-closed behaviors: the `quick` modifier skips mutation and records it unmeasured; a DONE behavior with no red-phase entry fails the audit with every behavior classified `TEST_AFTER`; and criteria coverage ignores trace labels that are not real acceptance-criteria IDs, so a bogus `N/A` trace cannot inflate coverage past `criteria_total`. A separate test confirms `dartTestAsserts` is AST-based, distinguishing a real `expect(...)` from a `print('expect')` string.

Sources: [tdd_verify_test.dart](test/tdd_verify_test.dart#L55-L110)

## Test Support and Determinism

Two support utilities underpin the suite's determinism and fault-injection needs. `InMemoryFileSystem` is re-exported through a one-line support file so tests share a single in-memory file system implementation without importing internal paths directly. `ThrowingFileSystem` wraps it to make one specific write fail inside a transaction, letting a test observe the rollback and assert on the files left behind — the mechanism behind the atomic-commit guarantees.

Sources: [in_memory_file_system.dart](test/support/in_memory_file_system.dart#L1-L3), [throwing_file_system.dart](test/support/throwing_file_system.dart#L3-L27)

Determinism is enforced at the runner level too. `dart_test.yaml` caps concurrency at 2 to mirror the shared-host fleet limit, and notes that the mutation gate's own commands already run serially per `<command>` and are therefore unaffected. This keeps golden and byte-diff tests stable under parallel execution, since a golden that depends on filesystem or ordering state must not race with another test mutating shared resources.

Sources: [dart_test.yaml](dart_test.yaml#L1-L6)

The suite spans roughly 155 test files across `test/`, organized to mirror `lib/src/` so the file-pairing rule holds by construction. The scale is the point: the gates are cheap individually (in-process parse and analyze) but collectively exhaustive, and the slower compiles-clean gates are isolated to the emitters that need a real analyzer.

Sources: [AGENTS.md](AGENTS.md#L12-L15)

## Where to Go Next

The testing strategy is the enforcement arm of the architecture described elsewhere in this wiki. To understand the emission contract these gates protect, read [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam) and [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out). The mutation gate and TDD pairing rules are expanded in [The Mutation Gate and TDD File-Pairing Enforcement](27-the-mutation-gate-and-tdd-file-pairing-enforcement), while the auditor's fail-closed verdict model connects to the trust chain in [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence). Finally, to see how these gates are wired into automated pipelines, continue to [CI Workflows, Conformance Scans, and Prerelease Version Locking](30-ci-workflows-conformance-scans-and-prerelease-version-locking).