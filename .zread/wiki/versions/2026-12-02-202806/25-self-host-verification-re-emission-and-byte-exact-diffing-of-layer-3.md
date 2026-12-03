Layer 3 of the Zuraffa v8 split — `package:zuraffa` and `package:zuraffa_flutter` — is **generated, not authored**. The repo states the obligation flatly: *no hand-written `lib/` in Layer 3*, and if a change to a generated package cannot be expressed as a generator change, the change itself is wrong. Self-host verification is the enforcement mechanism for that rule. It answers one question with mechanical certainty: *if Layer 2 re-emitted Layer 3 right now, would the bytes on disk be identical?* The answer is produced by re-running the emitters into a throwaway tree, hashing every output file with SHA-256, and diffing those hashes against the real checkouts. There is no normalization, no whitespace tolerance, and no human judgement in the loop.

Sources: [AGENTS.md](AGENTS.md#L8-L15), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12)

## The Verification Loop

The pipeline has a strict data dependency order that must be understood before the individual components make sense: a **manifest** is read from Layer 1's allowlist barrel, that manifest is fed to **two emitters** which produce an in-memory path→content map, the map is materialized into a **private temp tree** so the real filesystem write path is exercised, and only then are **per-file SHA-256 digests** compared against the target checkouts. The temp tree exists for one reason — fidelity. Hashing strings that were never written to disk would not prove the write path is deterministic; writing them first means the gate covers encoding and I/O as well as formatting.

```mermaid
flowchart TD
    A["zuraffa_core allowlist barrel"] --> B["Layer3ManifestReader.read()"]
    B --> C["Layer3Manifest<br/>surface + capabilities + bridges"]
    C --> D["ZuraffaPackageEmitter.emit()"]
    C --> E["ZuraffaFlutterPackageEmitter.emit()"]
    D --> F["Map: package/path to content"]
    E --> F
    F --> G["Private temp tree<br/>writeAsBytes(utf8.encode)"]
    G --> H["SHA-256 of emitted bytes"]
    I["Target checkout file"] --> J["SHA-256 of raw bytes"]
    H --> K{"digests equal?"}
    J --> K
    K -- "yes" --> L["not drifted"]
    K -- "no or file missing" --> M["drifted: package/path"]
    M --> N["VerifyResult(ok: false)"]
    L --> O["VerifyResult(ok: true)"]
```

The verifier is a `const` value object with a single method, and the whole verdict is one immutable `VerifyResult` carrying a boolean plus a sorted list of offending `<package>/<path>` keys. `finally` guarantees the temp tree is deleted on both the success and the throw path, so a crashed verification never leaks state into the next run.

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L25-L89)

## The Manifest as the Single Input Contract

Everything downstream is a pure function of `Layer3Manifest`, which makes the manifest the **only** place where nondeterminism could enter the system. It is deliberately a value object with element-wise equality, and the reader is documented as deterministic: the same barrel yields an equal manifest. Three symbol groups live on it — `publicSurface` (the sorted, de-duplicated core exports Layer 3 re-exports), `capabilities` (nine typed adapters), and `bridges` (five Flutter widgets) — and the manifest can compute its own `collisions` across those groups, which is the zero-symbol-collision invariant that keeps the two barrels disjoint.

The reader resolves the allowlist through the **analyzer AST**, never a regex over source. That is a direct application of the repo's first non-negotiable rule, and it has a concrete consequence: prose inside a comment that happens to look like an export can never be mistaken for one. The walk follows only `export` directives, guards re-export cycles with a canonical-path visited set, honours `show` (keep only listed names) and `hide` (drop listed names), and additionally harvests the target library's own top-level declarations so a leaf source file can be read directly. The documented blind spot is equally precise: `part` / `part of` are not traversed, so an export-only allowlist is sound while a barrel that exposes its surface through `part` files is out of scope.

| Manifest field | Type | Determinism lever |
|---|---|---|
| `coreVersion` | `String` | Defaults to `defaultCoreVersion` (`8.0.0-dev.1`); recorded verbatim into every `proof.v2` header |
| `publicSurface` | `List<String>` | Collected into a `Set`, then `..sort()` before storage |
| `capabilities` | `List<CapabilityDescriptor>` | Built from the frozen `kCapabilities` list, `growable: false` |
| `bridges` | `List<WidgetBridgeDescriptor>` | Built from the frozen `kBridges` list, `growable: false` |

Sources: [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L1-L9), [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L80-L146), [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L162-L239), [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L260-L275)

## Re-Emission: Two Emitters as Pure Functions

Each emitter is a `const final class` with one `emit(manifest)` method returning `List<FileOperation>` — the same staged-mutation type the transactional commit path uses, which means the self-host path and the normal generation path share one file-write abstraction rather than diverging into a bespoke writer. Both emitters build a `{path: content}` map, **sort the keys**, and only then project to operations, so iteration order is a function of the path strings and never of hash-bucket layout.

The `zuraffa` emitter produces a pubspec pinning `zuraffa_core` plus three runtime-only adapters, a barrel re-exporting the core surface and each adapter module, and one `final class Zfa<Name>Adapter` per capability holding a `ZfaContext`. The `zuraffa_flutter` emitter produces a pubspec depending on Flutter and the sibling `zuraffa` facade, a barrel re-exporting `zuraffa` plus each bridge, and one `StatelessWidget` subclass per bridge. Every Dart file is prefixed with a two-line provenance header — a `GENERATED BY … DO NOT EDIT` banner and a `proof.v2 | package:… | layer:3 | source:zuraffa_core@<version>` line — which is why a version bump on Layer 1 propagates into a byte diff on Layer 3 and shows up as drift.

| Property | `zuraffa` emitter | `zuraffa_flutter` emitter |
|---|---|---|
| Non-core dependencies | `get_it`, `go_router`, `hive_ce` | `go_router` (+ `flutter` SDK) |
| Per-item file path | `lib/src/capabilities/<stem>_adapter.dart` | `lib/src/bridges/<stem>.dart` |
| Emitted class shape | `final class` + `ZfaContext` field | `final class` extends `StatelessWidget` |
| Tool-time packages in pubspec | none | none |
| Ordering guarantee | `files.keys.toList()..sort()` | `files.keys.toList()..sort()` |

Sources: [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L1-L47), [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L51-L128), [zuraffa_flutter_package_emitter.dart](lib/src/self_host/zuraffa_flutter_package_emitter.dart#L1-L50), [zuraffa_flutter_package_emitter.dart](lib/src/self_host/zuraffa_flutter_package_emitter.dart#L54-L149), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L44)

## Byte-Exact Diffing

The diff loop is where the gate earns its name. For each emitted entry the verifier splits the key into package and relative path, selects the corresponding target directory, hashes the **emitted** value, and hashes the **raw bytes** of the target file. Two conditions produce drift: the target file does not exist, or the two digests differ. Digests are lowercase hex SHA-256 over unnormalized bytes, so a trailing newline, a reordering of two export lines, or a single reindented character is sufficient to fail the gate. The accumulated list is sorted before it becomes the verdict, which makes the failure output itself deterministic and therefore diffable between runs.

The scope boundary is explicit in the library documentation and must not be overstated: the check covers **emitted paths only**. A file hand-added to a target checkout that no emitter produces is not flagged, because the verifier iterates the emission and never enumerates the target tree. The gate is a one-directional equality assertion — *everything the generator produces must match* — not a full-tree equivalence check.

```mermaid
classDiagram
    class SelfHostVerifier {
        +verify(manifest, zuraffaDir, zuraffaFlutterDir) Future~VerifyResult~
        -_emit(manifest) Map~String,String~
        -_sha256(bytes) String
    }
    class Layer3ManifestReader {
        +coreBarrelPath String
        +coreVersion String
        +read() Layer3Manifest
        -_follow(file, out, visited) void
    }
    class Layer3Manifest {
        +coreVersion String
        +publicSurface List~String~
        +capabilities List~CapabilityDescriptor~
        +bridges List~WidgetBridgeDescriptor~
        +collisions List~String~
    }
    class ZuraffaPackageEmitter {
        +emit(manifest) List~FileOperation~
    }
    class ZuraffaFlutterPackageEmitter {
        +emit(manifest) List~FileOperation~
    }
    class VerifyResult {
        +ok bool
        +drifted List~String~
    }
    Layer3ManifestReader ..> Layer3Manifest : produces
    SelfHostVerifier ..> Layer3Manifest : consumes
    SelfHostVerifier ..> ZuraffaPackageEmitter : re-emits
    SelfHostVerifier ..> ZuraffaFlutterPackageEmitter : re-emits
    SelfHostVerifier ..> VerifyResult : returns
```

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L57-L104), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12)

## Exit Codes and the Operator Contract

`zfa self-host` is registered in the CLI runner alongside the other subcommands and exposes exactly two subcommands. `emit` writes both packages and returns success; `verify` runs the diff and returns `ExitProtocol.drift` — **code 3**, the contract/manifest/traceability drift slot — on any mismatch, after printing one offending path per line and a machine-actionable `--> fix: run \`zfa self-host emit\` to regenerate` trailer. An unknown subcommand, a stray positional, a missing flag value, or an unresolvable core barrel all collapse to `ExitProtocol.usage` (code 2). Because the command takes explicit target directories and an injectable barrel path, it is a pure function of its arguments and is exercised end-to-end against temp directories rather than mocked.

One precision note for anyone reading the source docs: the verifier's library comment refers to `zfa self-host verify --strict`, but the implemented option grammar accepts only `--zuraffa`, `--zuraffa-flutter`, and `--core-barrel`, and rejects anything else as an unknown option. In the shipped code there is no strict mode to opt into — drift is unconditionally fatal with exit 3.

| Invocation outcome | Exit code | Last line |
|---|---|---|
| Both packages byte-identical | `0` | `self-host verify: OK (byte-identical)` |
| Missing or edited emitted file | `3` | `--> fix: run \`zfa self-host emit\` to regenerate` |
| Unknown subcommand / stray positional / bad flag | `2` | usage text |
| Core barrel not found | `2` | `--> fix: pass --core-barrel <path> or run from a resolved package` |

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L1-L9), [self_host_command.dart](lib/src/commands/self_host_command.dart#L30-L101), [self_host_command.dart](lib/src/commands/self_host_command.dart#L128-L164), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49), [zfa.dart](bin/zfa.dart#L20-L30)

## Resolving the Layer 1 Barrel

Before any of this can run, the command must locate `zuraffa_core`'s allowlist barrel. With no `--core-barrel` override it reads `<cwd>/.dart_tool/package_config.json`, finds the `zuraffa_core` entry, and resolves its `rootUri` **against the config file's own directory** — not the process CWD. The comment records why this matters: a path dependency's `rootUri` is written relative to `package_config.json` (typically `../../zuraffa_core`), so a CWD-relative join from the package root lands two levels too high and the barrel silently fails to resolve. `file://` URIs are percent-decoded and converted to filesystem paths; relative URIs are joined; absolute paths pass through.

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L38-L51), [self_host_command.dart](lib/src/commands/self_host_command.dart#L169-L205)

## Why Byte-Exactness Is Achievable

A byte-exact gate is only sound if the emission has no degrees of freedom left. The repo closes them one at a time, and each closure is independently testable — which is why the emitters can be pinned against golden strings rather than merely compared to themselves.

| Nondeterminism source | Closure |
|---|---|
| Hash-map iteration order | Keys sorted before projection to `FileOperation`s in both emitters |
| Dependency ordering in pubspec | Dependency names sorted; `runtimeDependencies` is a `const` map |
| Symbol discovery order | Manifest collects into a `Set` then sorts `publicSurface` |
| Hand-rolled string assembly | 100% `package:code_builder` via `CodeBuilderFactory`; zero `StringBuffer` under `lib/` and `bin/`, enforced by an AST scan |
| Formatting drift | `CodeBuilderFactory.emit` runs output through `DartFormatter` as the single formatting seam |
| Timestamps / absolute paths | Absent by construction; the `proof.v2` header carries only package, layer and core version |

Sources: [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L32-L69), [zuraffa_flutter_package_emitter.dart](lib/src/self_host/zuraffa_flutter_package_emitter.dart#L35-L75), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L13), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29)

## How the Gate Is Tested

The test suite pins each link in the chain separately, then composes them. The verifier tests seed a "good tree" by running the real emitters, then perturb exactly one variable per case; the command tests drive the full `emit` → `verify` cycle through `CliRunContext` with in-memory stdout/stderr; the emitter tests assert sorted path order, the absence of tool-time dependencies, header presence, and a byte-for-byte golden of one adapter and one bridge. Determinism is asserted directly by comparing two independent runs rather than inferred from a single snapshot.

| Test file | What it pins |
|---|---|
| `self_host_verifier_test.dart` | clean tree passes; deleted file is drift; appended comment is drift; two runs agree |
| `self_host_command_test.dart` | emit writes both packages; verify passes on fresh emit; manual edit yields exit 3; unknown subcommand and stray positional yield exit 2; `--flag=value` form; relative `rootUri` resolution |
| `zuraffa_package_emitter_test.dart` | sorted file set; core + runtime deps only; `proof.v2` header on every Dart file; barrel exports; byte-determinism; golden session adapter |
| `zuraffa_flutter_package_emitter_test.dart` | sorted file set; flutter + zuraffa deps only; header; barrel exports; zero symbol collisions across both packages; golden `CleanView` |
| `layer3_manifest_reader_test.dart` | `show` / follow / `hide` resolution; nine capabilities; five bridges; read determinism; v8 prerelease default |

Sources: [self_host_verifier_test.dart](test/self_host/self_host_verifier_test.dart#L9-L119), [self_host_command_test.dart](test/commands/self_host_command_test.dart#L8-L177), [zuraffa_package_emitter_test.dart](test/self_host/zuraffa_package_emitter_test.dart#L26-L121), [zuraffa_flutter_package_emitter_test.dart](test/self_host/zuraffa_flutter_package_emitter_test.dart#L28-L142), [layer3_manifest_reader_test.dart](test/self_host/layer3_manifest_reader_test.dart#L45-L105)

## Where This Sits in the Trust Chain

Self-host verification is the **narrowest and strongest** of the Layer 3 trust checks: it asserts byte identity on emitted paths, and nothing else. It is complementary to, not a replacement for, the surrounding gates. The [Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors) checks that the resolved Layer 1 and Layer 3 packages sit on the expected major line and clear their surface floors — a version-axis question, not a byte-axis one. [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence) generalizes hashing into an evidence chain with precedence rules. [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam) explains the formatting machinery that makes byte-exactness attainable in the first place. Read self-host verification as the concrete, runnable instance of the determinism promise the rest of the system depends on.

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12), [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L9)

## Suggested Reading Order

From here, the most useful progression is: [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam) for the mechanism that guarantees reproducibility, then [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors) for the version-axis counterpart to this byte-axis gate, then [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence) to see hashing generalized into evidence, and finally [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line) for the full drift-code contract that `zfa self-host verify` plugs into.