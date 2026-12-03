A generation run touches many files at once — an entity plugin alone can emit a model, a repository, a service, and a migration in one pass. If the fifth write fails after the first four landed, the tree is left in a state no generator produced and no compiler can check. The transaction kernel in `lib/src/core/transaction` exists to make that impossible: it stages every mutation, validates the whole batch against the live tree, formats every Dart payload, and only then writes — rolling back the already-written files if any write fails. This page dissects that kernel for developers who need to extend it, reason about its guarantees, or write plugins that stage operations correctly.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## The Atomicity Contract: Four Phases, Three Abort Points

The kernel is deliberately small and dependency-free: it owns *when* bytes reach the disk, not *how* they are produced. That separation is the whole design. Plugins and emitters produce `FileOperation` values — inert descriptions of a mutation plus the evidence needed to detect staleness — and the transaction alone decides the moment of write. Because nothing touches the filesystem during planning, a plugin is testable against an in-memory tree with no temp directory, and a batch can be validated, formatted, and abandoned without leaving debris.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L9)

The commit protocol is a strict sequence in which each phase can abort the batch before the next begins, and only the final phase can leave partial state — which is exactly why the final phase carries a rollback.

```mermaid
flowchart TD
    A[stage FileOperations] --> B{dryRun?}
    B -- yes --> R1[return success, write nothing]
    B -- no --> C[validate: duplicates + tree drift]
    C -- conflicts --> R2[return success:false with conflicts]
    C -- clean --> D[format every .dart payload]
    D -- parse error --> R3[return success:false, nothing written]
    D -- formatted --> E[apply operations in plan order]
    E -- all applied --> R4[return success:true]
    E -- write throws --> F[rollback applied ops in reverse order]
    F --> R5[return success:false with errors]
```

The ordering matters more than any single phase. Formatting is hoisted ahead of the first write so a syntax error costs nothing; validation is hoisted ahead of formatting so a stale plan costs nothing; and the dry-run short-circuit sits ahead of both so a rehearsal costs nothing at all. Note the precise consequence of that short-circuit: `commit` returns `success: true` for a dry run *before* validation runs, so a caller that wants a real answer in dry-run mode must call `validate` explicitly rather than trusting `commit`.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L117), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L112-L124)

## Anatomy of a Staged Operation

`FileOperation` is the unit of staging, and it comes in four flavours — `create`, `update`, `append`, `delete` — each constructed through a named factory that captures different evidence. The evidence fields are what make conflict detection and rollback possible: `previousContent` is the text the planner read, `expectedHash` is its digest, `existedAtPlan` records whether the path was present, and `force` opts a single operation out of drift protection. `create` is the only type that carries no evidence, because there is no prior state to preserve.

Sources: [file_operation.dart](lib/src/core/transaction/file_operation.dart#L16-L91)

| Type | Payload | Evidence captured | Conflict shape | Rollback action |
|---|---|---|---|---|
| `create` | `content` | none (`existedAtPlan: false`) | fails if path exists | delete the file it wrote |
| `update` | `content` | `previousContent` + hash | fails if missing or drifted | rewrite `previousContent` |
| `append` | fragment `content` | `previousContent` + hash | same as `update` | rewrite `previousContent` |
| `delete` | none | `previousContent` + hash | fails if missing or drifted | rewrite `previousContent` |

Two methods carry the behavioural weight. `resolvedContent(current)` computes the bytes an operation leaves on disk given the file's current text — identity for `create`/`update`, concatenation for `append`, empty for `delete` — and is used both by `apply` and by the transaction when it formats and hashes what it is about to write. `withContent(newContent)` produces a copy that swaps only the payload while preserving every evidence field, which is how a formatted payload re-enters the batch without desynchronising conflict detection or rollback from what was actually read.

Sources: [file_operation.dart](lib/src/core/transaction/file_operation.dart#L114-L133), [file_operation_test.dart](test/core/transaction/file_operation_test.dart#L45-L93)

`apply` and `rollback` are the only two methods that touch the filesystem, and they are near-mirror images: `apply` writes the payload (or resolves an append against a fresh read, or deletes), while `rollback` deletes what a `create` wrote and restores `previousContent` for the other three types. A `create` rollback is a no-op when the file is already gone, which keeps recovery idempotent under partial failure.

Sources: [file_operation.dart](lib/src/core/transaction/file_operation.dart#L140-L168), [file_operation_test.dart](test/core/transaction/file_operation_test.dart#L128-L141)

## Conflict Detection: Plan-Time Evidence Versus Tree Drift

`ConflictDetector` answers exactly one question per operation: *has the file on disk moved since the plan was made?* It compares a 31-multiplier rolling digest of the current text against the `expectedHash` pinned at plan time. The digest is masked to 31 bits and is explicitly **not** a hostile-input-resistant checksum — it guards against accidental drift inside a single run, and the source says so.

Sources: [conflict_detector.dart](lib/src/core/transaction/conflict_detector.dart#L13-L26)

| Condition | Detected reason | Bypassed by per-op `force`? |
|---|---|---|
| `create` on an existing path | `File already exists` | yes |
| `update`/`append`/`delete` on a missing path | `File missing` | **no** — the existence check precedes the `force` return |
| `update`/`append`/`delete` with a changed digest | `File modified since planning` | yes |
| two operations on one path in one batch | `duplicate operation in one batch` | no — unresolvable by any policy |

The asymmetry in that table is intentional and worth internalising: `force` means "I accept that the content moved", not "I accept that the file vanished". A forced `delete` of a missing file still conflicts. Duplicate detection lives in the transaction rather than the detector because it is a *plan* incoherence, not tree drift — no policy can resolve two operations competing for one path, and N operations on one path report as one conflict rather than N−1.

Sources: [conflict_detector.dart](lib/src/core/transaction/conflict_detector.dart#L30-L53), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L53-L77), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L60-L76)

`ConflictPolicy` operates at batch granularity and interacts with the per-operation `force` flag in a way that surprises people once: under `ConflictPolicy.force` the transaction skips *all* tree checks, but duplicate detection still runs, because a self-contradictory batch is not something a policy should paper over.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L19-L26), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L78-L96)

## Formatting as a Pre-Commit Gate

Generated Dart is never written unformatted. The transaction formats every `.dart` payload through a `SourceFormatter` seam before the first byte lands, and a payload that cannot be parsed aborts the whole batch. `DartFormatterSeam` is the only implementation the kernel ships, backed by `package:dart_style` at the latest language version; tests substitute a fake so they never pay for a real format. Non-Dart payloads and `delete` operations pass through untouched.

Sources: [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L27), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L166-L194)

The subtle case is `append`. Its payload is a *fragment* — a lone `}` closing a class body is a perfectly good append but not a valid Dart program on its own, so formatting the fragment in isolation would abort a legitimate batch. The transaction therefore resolves the append against the file's current text first, formats the resolved whole, and re-enters it as an `update` carrying the formatted content while retaining the original `previousContent`, `expectedHash`, and `existedAtPlan`. The plan evidence still describes the file as it was read, so rollback remains correct even though the applied type changed.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L159-L194), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L232-L272)

Because `_formatAll` performs those reads before any write, a fragment that never parses leaves the tree byte-identical — the test asserts the original file content survives an aborted append.

Sources: [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L253-L272)

## The Commit Protocol and Rollback Semantics

When a write fails mid-batch, the transaction walks the already-applied operations in **reverse plan order** and calls `rollback` on each. Reverse order is the natural unwind for a batch whose later operations may depend on earlier ones. A rollback that itself throws is swallowed rather than propagated: the kernel cannot un-write a file whose restore failed, so the batch-level error is the single report the caller acts on. That is a documented limitation, not an oversight.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L119-L146)

```mermaid
sequenceDiagram
    participant T as GenerationTransaction
    participant FS as FileSystem
    T->>FS: validate (exists + read for hashing)
    T->>T: format all .dart payloads
    loop each pending operation
        T->>FS: apply(op)
    end
    Note over T,FS: write #3 throws
    T->>FS: rollback(op2)
    T->>FS: rollback(op1)
    T-->>T: TransactionResult(success:false, errors)
```

The failure-mode matrix below is the practical contract a caller can rely on, and each row is pinned by a test.

| Failure | Writes performed | Rollback needed | Result carries |
|---|---|---|---|
| `dryRun: true` | none | no | `success: true`, `dryRun: true` |
| validation conflict | none | no | `success: false`, populated `conflicts` |
| format/parse error | none | no | `success: false`, `errors` begins `Format failed:` |
| write error on operation *k* | operations `1..k-1` | yes, reverse order | `success: false`, `errors` begins `Commit failed:` |
| clean batch | all | no | `success: true`, empty `conflicts` |

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L94-L147), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L140-L206)

The rollback guarantee is verified with a `ThrowingFileSystem` wrapper that fails one chosen write and records every attempt, so the test can assert both that the `create` was removed and that the `update` was restored to its original text.

Sources: [throwing_file_system.dart](test/support/throwing_file_system.dart#L1-L27), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L158-L186)

## The Filesystem Seam That Makes Rollback Testable

None of this would be verifiable if the kernel wrote through `dart:io` directly. Every mutation goes through the `FileSystem` abstraction, whose production implementation is `DefaultFileSystem` — optionally confined to a `root`, resolving relative paths against it — and whose test double is `InMemoryFileSystem`, a map with a `seed` helper for one-line arrange steps. Swapping the seam is the only difference between a test asserting rollback and a run rewriting a real tree.

Sources: [file_system.dart](lib/src/core/context/file_system.dart#L1-L16), [file_system.dart](lib/src/core/context/file_system.dart#L49-L61), [file_system.dart](lib/src/core/context/file_system.dart#L121-L131)

## Who Stages, Who Commits

The plugin contract makes the division explicit: a plugin's `plan` is pure — it reads the tree through the session's `FileSystem` and returns a `GenerationPlan` of operations, but never writes — and the transaction owns the write. `generate` runs only after the atomic commit, for work that must observe the committed tree, and `verify` runs last. Emitter plugins honour this by construction: the shared helper that produces a generated file returns a bare `FileOperation.create` with content from `CodeBuilderFactory.emit`, and nothing else.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L60), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L22-L25)

The DDA build pipeline is the canonical consumer. Its `plan` stage scans, discovers, dispatches, and assembles one `code_builder` library per output file, then stages a `create` per output — writing nothing — while `run` feeds those operations into a `GenerationTransaction` and commits them as one batch. The `transactionFactory` injection point exists so tests can observe the commit without a real formatter or a real tree.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L104)

Not every writer in the repository is transactional, and the contrast is instructive: the self-host emit command writes its staged operations straight to disk through `dart:io`, bypassing validation, formatting, and rollback entirely. That path is acceptable only because its inputs are the kernel's own previously verified output, and it is the reason byte-determinism for self-hosting is proven by a separate verifier rather than by the transaction.

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L103-L113)

## Reporting: The Result Is the Whole Story

`TransactionResult` is the caller's only interface to what happened, and its invariant is that `success: false` always carries at least one entry in either `conflicts` or `errors`, so a caller can print the reason without re-deriving it. `conflicts` holds path-prefixed validation reasons; `errors` holds format- and commit-time failures, and a non-empty `errors` after a commit means the batch was rolled back. `operations` is always the staged batch in plan order, which makes the result usable as a dry-run report of intended writes.

Sources: [transaction_result.dart](lib/src/core/transaction/transaction_result.dart#L6-L34)

## Where This Sits, and Where It Stops

The transaction is the write half of a two-part contract whose read half is the plugin interface and session bag — see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) and [Generation Sessions and the Context Bag](7-generation-sessions-and-the-context-bag). Its formatting gate is the enforcement point for the emission discipline described in [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting), and the DDA pipeline that drives it is decomposed in [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline). The guarantees here are what make the repository-wide conformance scans in [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans) and the byte-for-byte reproducibility work in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline) and [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification) meaningful: a run either produces a fully formatted, fully validated tree or produces nothing at all.