The proof chain is zuraffa_codegen's **runtime trust layer**: a deterministic, tree-only audit that answers one question an advanced engineer actually cares about — *can I trust that the code in this repository is the code the generator produced, structured the way the architecture demands?* It is not a linter and not a test runner; it is a **pure function of a source tree** that composes two independent gates — a structural boundary auditor and a cryptographic receipt verifier — into a single verdict with a machine-parseable exit code. This page dissects that verdict pipeline, the receipt digest contract, the `ZFA001`–`ZFA008` rule family, and how the whole thing surfaces through the `zfa proof` and `zfa doctor` commands and the CI smoke gate.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [proof_command.dart](lib/src/commands/proof_command.dart#L1-L9)

## The Two Gates and the Verdict They Compose

The architecture rests on a deliberate separation of concerns. The **BoundaryHygieneAuditor** reasons about *structure* — where types live, how they are named, what they import, and the shape of their method contracts. The **ReceiptVerifier** reasons about *integrity* — whether a generated artifact's bytes still hash to the digest recorded when it was emitted. The **ProofChainRunner** is the conductor: it runs the boundary auditor first, then reconciles the set of generated artifacts against the set of receipts, and finally recomputes each receipt's digest. Each gate is independently usable, which is why the auditor and verifier each carry their own focused test suites while the runner is exercised end-to-end against temporary trees.

```mermaid
flowchart TD
    A["ProofChainRunner.run()"] --> B["BoundaryHygieneAuditor.audit()"]
    B -->|violations found| X2["exit 2 · boundary"]
    B -->|clean| C["_readReceipts() + _generatedArtifacts()"]
    C --> D{"every .zfa.dart has a receipt?"}
    D -->|no| X3["exit 3 · missing receipt"]
    D -->|yes| E{"every receipt major == expectedMajor?"}
    E -->|no| X4["exit 4 · version skew"]
    E -->|yes| F["ReceiptVerifier.check() per receipt"]
    F --> G{"all digests match?"}
    G -->|no| X1["exit 1 · drift"]
    G -->|yes| X0["exit 0 · clean"]
```

The ordering is not incidental. The runner enforces a strict **precedence — boundary > missing > skew > drift > clean** — so that the most actionable *structural* failure always wins over a downstream symptom. A tree riddled with axis violations reports the boundary failure even if its receipts also happen to have drifted, because fixing the architecture is the higher-order concern. Every non-clean verdict terminates with a `--> fix:` line, honoring the repository-wide contract that exit codes are an API agents parse rather than prose they read.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L100-L188), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L124-L155)

## The Receipt Digest Contract

A receipt is a small JSON document under `.zfa/receipts/` that pins three fields: the repo-relative `artifact` path it guards, the lowercase hex `sha256` of that artifact's bytes at emission time, and an optional `version` recording the generator version that wrote it. The **ReceiptVerifier** is the single place a digest is recomputed and compared; it returns a structured `ReceiptCheck` that distinguishes every failure mode — receipt not found, invalid JSON, non-object JSON, no artifact named, no digest present, artifact missing, and outright digest drift — each with a one-line `reason`. This granularity matters because the runner treats a *malformed* receipt differently from a *missing* one: a corrupt receipt is not a parse failure in the collection phase but surfaces as actionable drift in the final phase, so a single bad file never crashes the run.

| Receipt field | Type | Role in verification |
|---|---|---|
| `artifact` | string | Repo-relative path of the guarded `.zfa.dart` file |
| `sha256` | string | Lowercase hex digest of the artifact's bytes at emission |
| `version` | string? | Generator version; its **major** must match `expectedMajor` |

The verifier resolves the artifact path against `root`, reads its bytes, and compares `sha256.convert(bytes).toString()` to the recorded digest. A mismatch yields a `digest drift (expected …, found …)` reason that names both hashes, giving an operator the exact evidence needed to decide whether to regenerate or investigate tampering.

Sources: [receipt_verifier.dart](lib/src/proof/receipt_verifier.dart#L34-L107), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L201-L223)

## The Boundary Rule Family (ZFA001–ZFA008)

The auditor is a **pure function of the tree** that parses each Dart file with the analyzer AST — never a regex over source, per the repository's first hard constraint — and emits one `BoundaryViolation` per broken rule. It walks `lib/` recursively, skips generated `*.zfa.dart` and `*.zorphy.dart` files, and sorts every violation by `(path, code, message)` so the same tree always produces a byte-identical report. The rules encode the two-axis architecture (CRUD vs. behavioral), the zero-`*Impl` naming law, layer purity, dependency inversion, the trusted-boundary method contract, and the prohibition on lifecycle booleans.

| Code | Axis / concern | What it rejects |
|---|---|---|
| `ZFA001` | CRUD axis | Domain `*Repository` interfaces not ending in `Repository`; concrete repos outside `data/datasources/`; datasources not ending in `DataSource` |
| `ZFA002` | Behavioral axis | Domain `*Service` interfaces not ending in `Service`; concrete services outside `data/providers/`; providers not ending in `Provider` |
| `ZFA003` | Naming | Any class, mixin, typedef, or file stem using an `*Impl` / `_impl` name |
| `ZFA004` | Purity | `package:flutter` or data-layer imports and `.fromWire`/`.fromTrusted` calls inside `domain`/`presentation` |
| `ZFA005` | Dependency inversion | A `UseCase`/`Controller` field typed as a concrete `*DataSource`/`*Provider` |
| `ZFA006` | Trusted boundary | Repository/Service/UseCase methods that don't take `ZfaContext` last and return `Result` |
| `ZFA007` | No lifecycle booleans | `bool` params on behavioral methods; `isLoading`/`hasError`/`isSubmitting` fields on `@ZorphyState` models |
| `ZFA008` | Contract skew | UI/store binding paths and `contractId` selectors misaligned with `@ZorphyState`/`@ZorphyEntity` fields |

Each `BoundaryRule` carries a `fixHint`, and every `BoundaryViolation.reportLine` renders as `ZFA0NN <path>: <message>` followed by a `--> fix:` prescription. One subtlety worth flagging for advanced readers: the state-model detector uses `@ZorphyState` as its primary signal but falls back to a `*State` name suffix for legacy annotation-free sources — a deliberately accepted blast radius so older models stay covered, documented inline where the heuristic lives.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L35-L122), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L157-L251), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L454-L490)

## Exit Codes: The Runner's Verdict vs. the Canonical Protocol

A precise reading reveals a two-tier exit-code model that an advanced integrator must internalize. The **ProofChainRunner** defines its own five-value vocabulary (`exitClean`=0, `exitDrift`=1, `exitBoundary`=2, `exitMissingReceipt`=3, `exitVersionSkew`=4) tuned to the *semantics of proof failures*. The repository's **ExitProtocol**, by contrast, is the canonical process contract (`success`=0, `failure`=1, `usage`=2, `drift`=3, `conflict`=4). The `zfa proof check` command bridges the two by collapsing the runner's rich verdict onto the coarse process contract: a clean runner result maps to `ExitProtocol.success`, and *any* non-clean result maps to `ExitProtocol.failure`, while still printing the runner's detailed report and `--> fix:` line verbatim.

```mermaid
flowchart LR
    subgraph Runner["ProofChainRunner verdict (rich)"]
      R0["0 clean"] 
      R1["1 drift"]
      R2["2 boundary"]
      R3["3 missing"]
      R4["4 skew"]
    end
    subgraph Protocol["ExitProtocol (process API)"]
      P0["0 success"]
      P1["1 failure"]
      P2["2 usage"]
      P3["3 drift"]
    end
    R0 -->|proof check| P0
    R1 -->|proof check| P1
    R2 -->|proof check| P1
    R3 -->|proof check| P1
    R4 -->|proof check| P1
    R0 -->|proof skew / doctor| P0
    R4 -.->|proof skew| P3
```

The `boundary` subcommand returns `success`/`failure` directly from the auditor's emptiness, the `skew` subcommand returns `ExitProtocol.drift` (3) when a layer is missing, and an unknown subcommand returns `ExitProtocol.usage` (2). `zfa doctor` composes the proof chain and the skew contract, exiting `failure` on a proof problem and `drift` on a layer skew — the same codes the underlying gates use, so an agent parses one protocol across every entry point.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L85-L98), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L16-L48), [proof_command.dart](lib/src/commands/proof_command.dart#L22-L53), [doctor_command.dart](lib/src/commands/doctor_command.dart#L18-L38)

## Running the Chain: Commands and the CI Smoke Gate

The proof chain is reached three ways, all pure functions of the tree. The `zfa proof` command exposes `check` (the full chain), `boundary` (auditor only), and `skew` (three-layer contract), defaulting to `check` when no subcommand is given and accepting `-C <project>` to target a directory. The `zfa doctor` command is the operator's one-shot health check, running the proof chain and the skew contract together. For continuous integration, `tools/proof_smoke.sh` wraps `zfa proof check` and propagates the runner's exit code, adding only an invocation header — the `--> fix:` remediation already rides along on any non-zero exit, so the wrapper stays minimal.

| Entry point | Scope | Clean exit | Failure exit |
|---|---|---|---|
| `zfa proof check` | Boundary + receipts | `0` | `1` |
| `zfa proof boundary` | Auditor only | `0` | `1` |
| `zfa proof skew` | Three-layer contract | `0` | `3` (drift) |
| `zfa doctor` | Proof chain + skew | `0` | `1` / `3` |
| `tools/proof_smoke.sh` | `proof check` wrapper | `0` | runner's code |

Because every command is a pure function of its arguments and the tree, the test suite drives them end-to-end against temp directories — pinning the grammar, the exit-code mapping, and the guarantee that a malformed receipt is reported as drift rather than an unhandled throw. This determinism is the same discipline the [provenance gate](.github/workflows/provenance.yaml) enforces upstream: identical input must yield byte-identical verdicts.

Sources: [proof_command.dart](lib/src/commands/proof_command.dart#L17-L54), [proof_smoke.sh](tools/proof_smoke.sh#L1-L15), [proof_command_test.dart](test/commands/proof_command_test.dart#L50-L88), [proof_chain_runner_test.dart](test/proof/proof_chain_runner_test.dart#L124-L133)

## Where This Fits Next

The proof chain is the runtime half of the assurance story; the build-time half lives in the mutation and TDD gates. To see how the two relate, continue to [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate). The proof chain's version-skew exit code is one of three skew surfaces — read the full contract in [The Three-Layer Skew Contract and Version Alignment](25-the-three-layer-skew-contract-and-version-alignment). For the byte-determinism discipline that receipts ultimately protect, see [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification) and [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline). The `ZFA0NN` boundary rules are enforced in tandem with the repository's other conformance scans, catalogued in [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans).