The **self-host byte-determinism verifier** (ZCG-011 / issue #45) is the mechanism by which `zuraffa_codegen` proves that the two Layer 3 packages it owns — `zuraffa` and `zuraffa_flutter` — are *pure generator output* and contain no hand-written drift. It re-emits both packages from `zuraffa_core`'s public-surface allowlist into a private temp tree, hashes every emitted file with SHA-256, and diffs those hashes against the target checkouts. Any missing file or manual edit to an **emitted** path makes the verdict fail and names the offender, which the `zfa self-host verify` command turns into the repository's non-zero **drift** exit code. This page documents the full pipeline: the manifest reader that forms the input contract, the two deterministic emitters, the verifier's byte-exact diff, the CLI surface, and how the whole gate is wired into CI. It is the enforcement arm of the "no hand-written `lib/` in Layer 3" rule and the runtime companion to the [proof.v2 provenance header](23-the-proof-chain-and-receipt-verification).

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12), [AGENTS.md](AGENTS.md#L14-L14)

## The Verification Pipeline at a Glance

The subsystem is a linear, side-effect-free pipeline: a **reader** turns a source barrel into a value-object **manifest**, two **emitters** turn that manifest into a deterministic file set, and the **verifier** re-runs the emitters and compares bytes against the on-disk checkouts. Because every stage is a pure function of its input, the entire verdict is reproducible — running verification twice on the same tree yields an equal result, a property the tests pin explicitly.

```mermaid
flowchart LR
    A["zuraffa_core allowlist barrel"] -->|"analyzer AST walk"| B["Layer3ManifestReader"]
    B --> C["Layer3Manifest (value object)"]
    C --> D["ZuraffaPackageEmitter"]
    C --> E["ZuraffaFlutterPackageEmitter"]
    D --> F["SelfHostVerifier"]
    E --> F
    F -->|"SHA-256 diff vs checkouts"| G["VerifyResult(ok, drifted)"]
    G -->|"exit 0 / exit 3"| H["zfa self-host verify"]
```

The manifest is the single contract seam: it carries the sorted, de-duplicated core `publicSurface`, the nine capability descriptors, and the five Flutter-bridge descriptors, and it is a value object whose equality is what the determinism gate pins. The emitters never touch the network or the clock; the verifier never normalizes whitespace. This separation is what lets the same code path serve both `emit` (write the packages) and `verify` (prove they are unchanged).

Sources: [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L73-L146), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L91-L101)

## The Layer 3 Manifest: The Input Contract

The `Layer3ManifestReader` resolves `zuraffa_core`'s allowlist barrel through the **analyzer AST**, never a regex over source, so prose inside a comment can never be mistaken for an export (AGENTS.md rule 1). It walks each `export` directive recursively with a `visited` set that terminates re-export cycles, honors `show`/`hide` combinators, and also collects a library's own top-level declarations so a leaf source file is read directly. The result is a `Layer3Manifest` whose `publicSurface` is sorted and de-duplicated, alongside the fixed capability and bridge catalogs the three-layer split (`arrrrny/zuraffa#2259`) requires. A `part`/`part of` split is deliberately **not** traversed — sound for an export-only allowlist like `zuraffa_core`'s, and out of scope for a barrel that relies on `part` files.

Sources: [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L148-L239), [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L258-L275)

The manifest also enforces the **zero-symbol-collision invariant** (BUG-1173 / spec 014): its `collisions` getter reports any symbol that appears in more than one emitted namespace — the core surface, the adapter symbols, or the bridge symbols — and is empty on a well-formed manifest. This is the structural guarantee that the two barrels Layer 3 emits never re-declare the same name.

| Manifest field | Type | Role in verification |
|---|---|---|
| `coreVersion` | `String` | Stamped into every `proof.v2` header and both pubspecs; changing it changes the bytes. |
| `publicSurface` | `List<String>` | Sorted core symbols the `zuraffa` barrel re-exports. |
| `capabilities` | `List<CapabilityDescriptor>` | Nine adapters, one typed class + module per capability. |
| `bridges` | `List<WidgetBridgeDescriptor>` | Five Flutter widgets, disjoint from the core surface. |
| `collisions` | `List<String>` (derived) | Must be empty; a non-empty list violates the two-barrel invariant. |

Sources: [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L80-L121)

The two catalogs are fixed constants. The capability list drives the `zuraffa` adapters; the bridge list drives the `zuraffa_flutter` widgets.

| Capabilities (9) → `Zfa<Name>Adapter` | Bridges (5) → Flutter widget |
|---|---|
| `session`, `secure_storage`, `biometrics`, `share`, `clipboard` | `CleanView`, `ControlledWidget`, `ZfaSignalBuilder` |
| `app_update`, `device`, `i18n`, `mcp` | `ZuraffaAppRunner`, `FlutterUncaughtErrorBridge` |

Sources: [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L172-L192)

## The Two Deterministic Emitters

Each emitter is a **pure function** of a `Layer3Manifest` to an ordered list of `FileOperation`s, and each is 100% `package:code_builder` for Dart with zero `StringBuffer`. `ZuraffaPackageEmitter` produces the `zuraffa` runtime facade — a pubspec depending strictly on `zuraffa_core` plus runtime-only adapters (`get_it`, `go_router`, `hive_ce`) and **no tool-time package**, a barrel re-exporting the core surface and each adapter module, and one typed adapter class per capability. `ZuraffaFlutterPackageEmitter` produces the `zuraffa_flutter` facade — a pubspec depending on Flutter and the sibling `zuraffa` (again no tool-time package), a barrel re-exporting `zuraffa` plus each bridge, and one `StatelessWidget` per bridge.

Sources: [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L1-L47), [zuraffa_flutter_package_emitter.dart](lib/src/self_host/zuraffa_flutter_package_emitter.dart#L1-L50)

Determinism is engineered at three points. First, both emitters collect files into a map and emit them in **sorted path order**, so iteration order never leaks into output. Second, all Dart is built through `CodeBuilderFactory`, whose `emit` runs the spec through `DartEmitter` and `DartFormatter` — the single place a spec becomes text, byte-identical for an identical spec. Third, every Dart file is prefixed with a two-line **`proof.v2` provenance header** that names the package, layer, and source `zuraffa_core@<version>`, and no timestamp or absolute path ever appears.

Sources: [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L32-L47), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L120-L128)

The golden tests pin the exact bytes of a representative adapter and bridge, so any accidental change to formatting, header text, or emitted structure fails the build before the verifier even runs.

| Package | Pubspec depends on | Barrel re-exports | Per-item file |
|---|---|---|---|
| `zuraffa` | `zuraffa_core` + `get_it`/`go_router`/`hive_ce` | core surface + adapter modules | `lib/src/capabilities/<stem>_adapter.dart` |
| `zuraffa_flutter` | `flutter` + `zuraffa` + `go_router` | `zuraffa` + bridge modules | `lib/src/bridges/<stem>.dart` |

Sources: [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L49-L83), [zuraffa_flutter_package_emitter.dart](lib/src/self_host/zuraffa_flutter_package_emitter.dart#L52-L87)

## The Byte-Exact Diff Algorithm

`SelfHostVerifier.verify` is the heart of the gate. It first materializes the full emission of both packages into a fresh `Directory.systemTemp` tree — exercising the *real* file-write path rather than comparing in-memory strings — then, for each emitted `<package>/<path>`, it computes the SHA-256 of the emitted bytes and compares it to the SHA-256 of the corresponding file in the target checkout. A missing target file is recorded as drift; a hash mismatch is recorded as drift. The drifted list is sorted and returned inside a `VerifyResult`, and the temp tree is always removed in a `finally` block.

```mermaid
flowchart TD
    S["verify(manifest, zuraffaDir, flutterDir)"] --> T["create temp tree"]
    T --> W["write every emitted file as UTF-8 bytes"]
    W --> L{"for each emitted entry"}
    L -->|"target file missing"| D["record drift"]
    L -->|"SHA-256 differs"| D
    L -->|"SHA-256 matches"| K["no drift"]
    D --> R["sort drifted, build VerifyResult"]
    K --> R
    R --> C["delete temp tree (finally)"]
```

Two properties define the gate's strictness. Hashing is over **raw bytes**, so the check is byte-exact and never normalizes whitespace — a single trailing newline is drift. And the check covers **emitted paths only**: a file hand-added to a target checkout that the emitter never produces is *not* flagged, because the verifier iterates the emission, not the target directory. This keeps the gate focused on "did a generated file change?" rather than "does the checkout contain extra files?".

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L52-L89), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L103-L104)

`VerifyResult` is a value object with value equality, so `VerifyResult(ok: true, drifted: [])` from one run equals the next — the property the "verification is deterministic" test asserts by running the verifier twice and comparing both `ok` and `drifted`.

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L24-L45), [self_host_verifier_test.dart](test/self_host/self_host_verifier_test.dart#L104-L118)

## The `zfa self-host` Command Surface

The `self-host` command is registered in the `zfa` runner and exposes two subcommands. `emit` writes both packages to their target directories; `verify` re-emits and diffs them. Both take explicit target directories so the command is a **pure function of its arguments and the resolved manifest**, which is what lets the tests drive it end-to-end against temp directories. When `--core-barrel` is omitted, the command resolves the `zuraffa_core` allowlist barrel from the run context's `.dart_tool/package_config.json`, correctly resolving a relative `rootUri` against the config file's own directory rather than the process CWD.

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L24-L101), [self_host_command.dart](lib/src/commands/self_host_command.dart#L167-L205), [zfa.dart](bin/zfa.dart#L20-L30)

| Option | Applies to | Meaning |
|---|---|---|
| `--zuraffa <dir>` | emit, verify | Target directory for the `zuraffa` package (defaults to `./zuraffa`). |
| `--zuraffa-flutter <dir>` | emit, verify | Target directory for `zuraffa_flutter` (defaults to `./zuraffa_flutter`). |
| `--core-barrel <path>` | emit, verify | Overrides the resolved `zuraffa_core` allowlist barrel. |
| `--flag=value` form | emit, verify | Accepted equivalently to `--flag value`; a stray positional is rejected. |

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L115-L164)

The command maps its outcome onto the ratified **exit-code protocol**. A clean verify prints `self-host verify: OK (byte-identical)` and returns `success` (0); drift prints each offending `<package>/<path>` followed by a machine-actionable `--> fix:` line and returns `drift` (3). Note that `verify` is **unconditionally strict** in this implementation: any drift yields the drift code, so no separate `--strict` flag is required to make the gate fail the build.

| Code | Name | When `self-host` returns it |
|---|---|---|
| 0 | success | `emit` wrote both packages, or `verify` found zero drift. |
| 2 | usage | Unknown subcommand, stray positional, missing option value, or barrel not found. |
| 3 | drift | `verify` found one or more missing or drifted emitted files. |

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L72-L99), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L48)

## How the Gate Is Wired and Tested

The verifier's correctness rests on four test files that run under the standard `dart test` invocation CI uses. The verifier test seeds a "good" tree from the real emitters and then proves three drift shapes — a clean tree verifies, a deleted file is drift, and a hand-appended comment is drift — plus determinism. The command test drives `emit` then `verify` through `CliRunContext`, asserting `success` on a fresh tree and `drift` after a manual edit, and covers option-grammar edge cases and `package_config.json` barrel resolution. The two emitter tests pin sorted file sets, the no-tool-time-dependency invariant, the `proof.v2` header, and byte-for-byte golden output.

Sources: [self_host_verifier_test.dart](test/self_host/self_host_verifier_test.dart#L54-L118), [self_host_command_test.dart](test/commands/self_host_command_test.dart#L45-L176), [zuraffa_package_emitter_test.dart](test/self_host/zuraffa_package_emitter_test.dart#L100-L121)

CI runs the whole suite via `dart test -j 2` in the main `verify` job, so every self-host and command test executes on each push and PR; the separate `conformance` job runs the architecture scans (dependency boundary, code_builder purity, role naming, AOT spawn) that the emitters must also satisfy. Together these make the byte-determinism gate a mechanical, per-commit guarantee rather than a manual review step.

Sources: [ci.yaml](.github/workflows/ci.yaml#L12-L44), [conformance.yml](.github/workflows/conformance.yml#L23-L49)

## Where to Go Next

The self-host verifier is the runtime enforcement of Layer 3 purity; to understand the provenance vocabulary it stamps into every file, read [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification). For the cross-package version alignment that keeps `coreVersion` consistent across all three layers, continue to [The Three-Layer Skew Contract and Version Alignment](25-the-three-layer-skew-contract-and-version-alignment). To see the broader determinism discipline the golden tests here exemplify, read [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline) and [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting). For the full `zfa` command grammar and exit-code conventions, see [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface).