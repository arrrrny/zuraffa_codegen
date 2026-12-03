The `proof.v2` chain is the Layer 2 generator's **trust verdict engine**: a single pure function over a source tree that answers one question — *is this tree still the tree the generator produced, and does it still obey the architecture?* It composes three narrow seams (a boundary auditor, a receipt digest verifier, and a runner that folds both into one verdict), and it encodes its answer in a five-value exit vocabulary whose **precedence order is deliberately not numeric**. This page documents the receipt format, the digest check, the phase order, and the precedence rules that decide which failure an agent sees first.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L1-L26)

## Three Seams, One Verdict

The architecture is a strict composition: `BoundaryHygieneAuditor` and `ReceiptVerifier` are independent, individually testable pure functions, and `ProofChainRunner` is the only place they meet. Neither seam knows about the other, and neither writes anything — the entire module is **verify-only**. The auditor parses each Dart file with the analyzer AST (never a regex over source, per the repo's first non-negotiable rule) and reports one `BoundaryViolation` per broken rule; the verifier recomputes exactly one artifact's SHA-256 and compares it to the receipt that pins it; the runner reads the tree, calls both, and short-circuits.

```mermaid
flowchart LR
    T["source tree under root"] --> A["BoundaryHygieneAuditor<br/>analyzer AST · ZFA001–ZFA007"]
    T --> R["ReceiptVerifier<br/>SHA-256 recompute · one receipt"]
    T --> G["ProofChainRunner<br/>phase fold + precedence"]
    A -->|"violations[]"| G
    R -->|"ReceiptCheck"| G
    G --> V["ProofChainResult<br/>exitCode + report"]
    V --> C["zfa proof check<br/>zfa doctor"]
```

The single-seam discipline has a practical payoff: `ReceiptVerifier` is documented as *the* single place a digest is recomputed, so tests, the runner, and the `zfa proof` command all answer "does this one receipt still match?" through the same code path rather than three divergent ones.

Sources: [receipt_verifier.dart](lib/src/proof/receipt_verifier.dart#L1-L13), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L74-L99), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L124-L155)

## The Receipt: A Three-Field Pin

A receipt is a small JSON object under `.zfa/receipts/` that pins one generated artifact by path and content digest. `ProofReceipt.fromJson` is deliberately tolerant — every field defaults to empty/null rather than throwing — so a partially written receipt degrades into an actionable verdict instead of a crash.

| Field | Required | Type | Meaning |
|---|---|---|---|
| `artifact` | yes | string | Repo-relative path of the generated file the receipt pins |
| `sha256` | yes | string | Lowercase hex SHA-256 of the artifact's bytes |
| `version` | no | string | Generator version that wrote the receipt; its **major** must match `expectedMajor` |

The runner globs **every** `*.json` file directly under `.zfa/receipts/`, so the file name is advisory rather than load-bearing; the `artifact` field is the identity. Tests nevertheless pin a convention — `lib/generated/product.zfa.dart` becomes `lib__generated__product.zfa.json` (slashes to `__`, `.dart` stripped) — which keeps receipts human-navigable without giving the filename any semantic weight. Receipts are parsed into a map keyed by `artifact`, so two receipts naming the same artifact collapse to the last one read.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L27-L57), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L190-L223), [proof_chain_runner_test.dart](test/proof/proof_chain_runner_test.dart#L30-L43)

## The Digest Check: Six Failure Modes, One Structured Reason

`ReceiptVerifier.check` resolves the receipt path (absolute or root-relative), decodes it, and recomputes `sha256.convert(artifactBytes)`. Every failure returns a `ReceiptCheck` with `ok: false` and a one-line `reason`; success returns an empty reason. The branch structure is a defensive ladder — each malformed input is caught before the digest is ever computed.

| Condition | `reason` | Class of failure |
|---|---|---|
| Receipt file absent | `receipt not found` | evidence missing |
| Body is not JSON | `receipt is not valid JSON` | evidence corrupt |
| Body is not an object | `receipt is not a JSON object` | evidence corrupt |
| No / empty `artifact` | `receipt names no artifact` | evidence incomplete |
| No / empty `sha256` | `receipt has no sha256 digest` | evidence incomplete |
| Pinned artifact absent | `artifact not found` | artifact deleted |
| Digest mismatch | `digest drift (expected …, found …)` | artifact tampered |

Note the type discipline inside the verifier: it uses `is! String` narrowing rather than a cast, so a receipt with a numeric `artifact` is reported as *names no artifact* instead of throwing. The runner's bulk parse is less forgiving — `ProofReceipt.fromJson` performs `as String?` casts and `_readReceipts` catches only `FormatException`, so a receipt whose `artifact` is a non-string JSON value aborts the run rather than producing a drift verdict. That asymmetry is the one sharp edge in an otherwise total function.

Sources: [receipt_verifier.dart](lib/src/proof/receipt_verifier.dart#L42-L107), [receipt_verifier_test.dart](test/proof/receipt_verifier_test.dart#L40-L100), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L206-L223)

## The Chain: Five Phases, Evaluated in a Fixed Order

`run()` is a short-circuit fold: each phase either returns a verdict immediately or falls through to the next. The order is the contract, and it is the same order in every run because every intermediate list is sorted before it is printed.

```mermaid
flowchart TD
    S(["run()"]) --> B{"boundary violations?"}
    B -->|yes| EB["exit 2 · boundary"]
    B -->|no| M{"lib/**/*.zfa.dart<br/>without a well-formed receipt?"}
    M -->|yes| EM["exit 3 · missing receipt"]
    M -->|no| K{"receipt version major<br/>≠ expectedMajor?"}
    K -->|yes| EK["exit 4 · version skew"]
    K -->|no| D{"any receipt digest<br/>mismatch / malformed?"}
    D -->|yes| ED["exit 1 · drift"]
    D -->|no| EC["exit 0 · clean"]
```

The **missing** phase is scoped to generated artifacts only: it walks `lib/` recursively for `*.zfa.dart` files and demands a receipt for each. The **skew** phase reads the optional `version` field and compares only its first dot-segment against `expectedMajor` (default `'8'`); a receipt with no `version` passes. The **drift** phase iterates the receipt files themselves through `ReceiptVerifier`, which is why a malformed receipt surfaces here — as drift, never as an unhandled throw.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L100-L188), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L225-L241)

## Verdict Precedence: Structural Failure Wins

The precedence is **boundary > missing > skew > drift > clean**, and the runner's own library doc states the rationale: the most *actionable structural* failure wins. A tree whose domain layer violates the two-axis rule is told about the axis violation, not about a stale digest three directories away — the structural defect is the cause, the digest drift is a symptom. Because the fold short-circuits, precedence is not a ranking applied after the fact; it is the evaluation order itself.

| Phase | Trigger | `ProofChainRunner` code | `zfa proof check` | `zfa doctor` |
|---|---|---|---|---|
| boundary | any `ZFA001`–`ZFA007` violation | `2` | `1` failure | `1` failure |
| missing | `lib/**/*.zfa.dart` with no well-formed receipt | `3` | `1` failure | `1` failure |
| skew | receipt `version` major ≠ `expectedMajor` | `4` | `1` failure | `1` failure |
| drift | digest mismatch, malformed or orphan receipt | `1` | `1` failure | `1` failure |
| clean | none of the above | `0` | `0` success | `0` success (skew also clean) |

Two consequences follow directly from the order. First, **masking**: a malformed receipt that is the *only* receipt for an artifact is invisible to `_readReceipts`, so the artifact counts as missing and the verdict is `3`, not `1` — the drift-phase diagnosis only applies when a well-formed receipt also covers the artifact (or the receipt names no artifact at all). Second, **vocabulary divergence**: the runner's `0`–`4` is an in-process verdict API, not the process exit protocol. `zfa proof check` collapses every non-clean verdict to `ExitProtocol.failure` (`1`), while `zfa doctor` preserves a coarser version of the distinction — `1` for any proof failure, `3` (drift) for a three-layer skew — and `zfa proof skew` returns `3` on a contract refusal. An unknown proof subcommand is a usage error (`2`).

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L136-L182), [proof_command.dart](lib/src/commands/proof_command.dart#L18-L54), [doctor_command.dart](lib/src/commands/doctor_command.dart#L18-L39), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49)

## The Report Contract: Deterministic, Sorted, Self-Prescribing

Every verdict is a pure function of the tree, which is what makes the chain usable as a gate rather than a suggestion. Violations are sorted by `(path, code, message)`; missing artifacts, skewed artifacts and drifted artifacts are each sorted lexicographically; the clean report is a fixed string. There are no timestamps and no absolute paths in any report — the same tree yields byte-identical output, the property the repo's provenance workflow exists to protect.

Every non-clean report ends with a machine-actionable `--> fix:` line, and the prescription is phase-specific: regenerate the artifact so its `.zfa/receipts` entry is written (missing), regenerate with the matching `zuraffa_codegen 8.x` line (skew), regenerate the artifact to restore its digest (drift). Boundary violations carry a per-rule hint instead, appended to each `ZFA0NN <path>: <message>` line. This is the same `--> fix:` discipline the global exit protocol mandates for every non-zero exit, applied one level up the stack.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L96-L122), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L132-L155), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L117-L187), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L39-L48)

## Scope Boundaries Worth Knowing

Three boundaries define what the chain does *not* claim. The **auditor skips generated files** — any path ending in `.zfa.dart` or `.zorphy.dart` is excluded from the boundary pass, so the rules govern hand-written source only. The **receipt obligation covers `lib/**/*.zfa.dart` alone**; `.zorphy.dart` parts are audited-out and receipt-free. And the **module writes no receipts**: the only SHA-256 producers under `lib/` are the verifier and the self-host verifier, so the chain is a consumer of evidence produced by the emission path, which is exactly why its most common verdict is the `--> fix: regenerate …` family.

One naming caveat for readers arriving from the diagnostics layer: `BoundaryRule.contractSkew` (`ZFA008`) exists in the auditor's enum with a fix hint, but the auditor emits only `ZFA001`–`ZFA007`; the enforced `ZFA008` semantics check lives in the separate diagnostics audit. The boundary phase of the proof chain therefore means the seven structural rules, not the UI-contract one.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L136-L146), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L58-L93), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L225-L236), [semantics_audit.dart](lib/src/core/diagnostics/semantics_audit.dart#L1-L23)

## Running the Chain

Both entry points are registered on the single `zfa` runner, and both take the standard `-C <dir>` override, which the runner extracts before dispatch and exposes as `CliRunContext.cwd`.

| Command | Scope | Output stream | Failure code |
|---|---|---|---|
| `zfa proof check` | boundary + receipts (full chain) | stdout | `1` |
| `zfa proof boundary` | auditor only | stderr | `1` |
| `zfa proof skew` | three-layer contract only | stdout | `3` |
| `zfa doctor` | chain + contract, combined | stdout | `1` / `3` |
| `tools/proof_smoke.sh [project]` | wrapper over `proof check` | inherits | inherits |

A divergence to keep in mind when wiring the smoke script into CI: its header comment advertises propagation of the runner's `0/1/2/3/4` vocabulary, but the command it invokes (`zfa proof check`) maps every non-clean verdict to `ExitProtocol.failure`, so in practice the wrapper exits `0` or `1`. Code that needs the five-way distinction must call `ProofChainRunner` in-process and read `ProofChainResult.exitCode` — which is precisely what the runner's test suite pins, one temp tree per exit code.

Sources: [proof_command.dart](lib/src/commands/proof_command.dart#L18-L54), [doctor_command.dart](lib/src/commands/doctor_command.dart#L18-L39), [cli_runner.dart](lib/src/cli/cli_runner.dart#L89-L107), [proof_smoke.sh](tools/proof_smoke.sh#L1-L15), [proof_chain_runner_test.dart](test/proof/proof_chain_runner_test.dart#L47-L133)

## Where to Go Next

The boundary phase is specified rule by rule in [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes); the receipt chain's sibling gate — byte-exact re-emission of Layer 3 — is [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3); the `version` field's three-layer meaning is [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors). For the process-level code mapping and the `--> fix:` contract, see [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line); for the agent-facing `zfa_proof_verify` tool that reports a `proof.v2`-style verdict over a planned stack, see [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server).