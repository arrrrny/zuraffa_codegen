A generation run touches many files at once — an entity plugin emits a contract, a repository plugin emits a repository, a DI plugin wires them together. If the ninth write fails after the first eight landed, the tree is left half-generated and unusable. The transaction kernel in `lib/src/core/transaction/` exists to make that impossible: every file mutation is **staged** as a `FileOperation`, validated against the live tree, formatted, and then committed **all-or-nothing**, with a rollback path that restores the pre-plan state when a write fails mid-batch. This page dissects that kernel — the operation model, the conflict detector, the two conflict policies, the formatting seam, and the rollback mechanics — and shows how the DDA build pipeline and the plugin contract consume it.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## The Atomicity Contract: Plan, Validate, Format, Commit

The kernel is deliberately small and dependency-free. It owns **when** bytes reach the disk, not **how** they are produced — a generator stages `FileOperation`s, and the transaction is the only component that calls `write` or `delete`. That separation is what makes a plugin testable without a temp directory and a run atomic. The lifecycle has four distinct phases, and each phase has a different failure mode with a different blast radius.

```mermaid
flowchart TD
    A["Plugin.plan() returns GenerationPlan"] --> B["transaction.add(FileOperation)"]
    B --> C{"dryRun?"}
    C -- yes --> Z["Return success, write nothing"]
    C -- no --> D["validate(): duplicate + tree-drift check"]
    D -- conflict --> E["Return success:false with conflicts[]"]
    D -- clean --> F["_formatAll(): format every .dart payload"]
    F -- parse error --> G["Return success:false, nothing written"]
    F -- formatted --> H["apply() each op in plan order"]
    H -- all succeed --> I["Return success:true"]
    H -- write throws --> J["rollback() applied ops in reverse"]
    J --> K["Return success:false with errors[]"]
```

The critical ordering decision is that **formatting happens before the first write**. A `.dart` payload that cannot be parsed aborts the batch while the tree is still untouched — there is nothing to roll back. Only a failure during the write loop itself triggers rollback, because only then has a byte reached disk.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L53-L147), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L95-L104)

## The `FileOperation` Model: Four Mutation Types, One Evidence Bundle

A `FileOperation` is a *planned* mutation of one file. It records the content it wants to write plus enough evidence to detect a conflict later. Nothing touches disk until `apply` runs. The four factory constructors encode the intent of each mutation type and what evidence each one carries.

| Type | Factory | Payload (`content`) | Evidence (`previousContent` / `expectedHash`) | `apply` behavior | `rollback` behavior |
|------|---------|---------------------|-----------------------------------------------|------------------|---------------------|
| `create` | `FileOperation.create` | new file body | none (`expectedHash` null) | writes `content` | deletes the file if it exists |
| `update` | `FileOperation.update` | replacement body | `previousContent` + its hash | writes `content` | restores `previousContent` |
| `append` | `FileOperation.append` | fragment to concatenate | `previousContent` + its hash | writes `current + content` | restores `previousContent` |
| `delete` | `FileOperation.delete` | null | `previousContent` + its hash | deletes the file | restores `previousContent` |

The evidence bundle is the heart of conflict detection. `expectedHash` is computed at plan time from `previousContent` via `ConflictDetector.hashContent`; at commit time the detector re-hashes the live file and compares. `existedAtPlan` records whether the file was present when the plan was made, and `force` opts a single operation out of drift protection. The `withContent` method produces a copy that replaces only the payload while preserving the evidence — the transaction uses it after formatting so that rollback still describes the file *as it was read*, not as it was formatted.

Sources: [file_operation.dart](lib/src/core/transaction/file_operation.dart#L23-L133), [file_operation_test.dart](test/core/transaction/file_operation_test.dart#L7-L60)

## Conflict Detection: A 31-Multiplier Rolling Hash and Per-Type Rules

`ConflictDetector` answers one question per operation: *has the file on disk moved since the plan was made?* A stale plan is a conflict, never a silent overwrite. The hash is intentionally lightweight — a 31-multiplier rolling hash masked to 31 bits — because it only guards against intra-run drift, not hostile input. The detector's rules vary by operation type in a way that mirrors the semantics of each mutation.

```mermaid
flowchart LR
    subgraph create
        C1["exists && !force"] -->|"File already exists"| CF["CONFLICT"]
        C1 -->|"absent or force"| CO["clean"]
    end
    subgraph update/append/delete
        U1["!exists"] -->|"File missing"| UF["CONFLICT"]
        U1 -->|"exists"| U2{"force?"}
        U2 -- yes --> UO["clean"]
        U2 -- no --> U3{"expectedHash == null?"}
        U3 -- yes --> UO
        U3 -- no --> U4{"hash(current) == expected?"}
        U4 -- no -->|"File modified since planning"| UF
        U4 -- yes --> UO
    end
```

Note the asymmetry: `create` only conflicts when the file *already exists* (and `force` is unset), while `update`/`append`/`delete` conflict when the file is *missing* or when its content hash has drifted. `append` is treated identically to `update` for conflict purposes because both pin `previousContent`. When `expectedHash` is null (an operation planned without evidence), the detector returns clean — there is nothing to compare against.

Sources: [conflict_detector.dart](lib/src/core/transaction/conflict_detector.dart#L13-L54), [conflict_detector_test.dart](test/core/transaction/conflict_detector_test.dart#L27-L138)

## Conflict Policies: `fail` vs `force` and the Duplicate Rule

A `GenerationTransaction` is constructed with a `ConflictPolicy` that determines how it treats tree drift. There are exactly two policies, and the distinction between them is precise: `force` covers **tree drift**, not an incoherent batch.

| Policy | Tree drift (file moved since plan) | Duplicate path in one batch | Use case |
|--------|-------------------------------------|-----------------------------|----------|
| `ConflictPolicy.fail` (default) | reported as a conflict, batch refused | reported as a conflict, batch refused | safe default; refuse to overwrite concurrent edits |
| `ConflictPolicy.force` | ignored, batch proceeds | **still reported** — no policy can resolve two ops on one path | deliberate overwrite of a known-moved tree |

The duplicate rule is enforced in `validate` regardless of policy. Two operations on the same path is a *plan* problem — an incoherent batch — and no policy can resolve it. The validator deduplicates so that N operations on one path produce exactly **one** conflict entry, not N−1. Under `force`, the tree-drift check is skipped entirely (`checkTree = conflictPolicy != ConflictPolicy.force`), but the duplicate check still runs.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L19-L85), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L48-L96)

## The Formatting Seam and the Append-Resolution Subtlety

Generated Dart is never written unformatted. The transaction formats every `.dart` payload through a `SourceFormatter` seam before writing; `DartFormatterSeam` is the only production implementation, backed by `package:dart_style`. Tests substitute a `FakeFormatter` so they never pay a real format. A payload that cannot be parsed throws, and `_formatAll` catches it to abort the batch before the first byte is written.

The subtle case is `append`. An append's payload is only a fragment — a lone `}` closing a class body is valid Dart *in context* but not a valid program on its own. Formatting the fragment alone would abort the batch on a perfectly legitimate append. So `_formatted` resolves the append against the file's current content first, formats the **resolved** whole, and emits it as an `update` operation that carries the original plan evidence forward. The resolved result is what gets written, but `previousContent` and `expectedHash` still describe the file as it was read, so rollback lines up correctly. A fragment that never parses even in context still aborts the batch, leaving the original file untouched.

Sources: [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L27), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L149-L194), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L232-L272)

## Rollback Mechanics and the `TransactionResult` Contract

Rollback is the safety net for the only failure that happens *after* bytes hit disk: a write throwing mid-loop. The commit loop tracks every operation it has applied in an `applied` list; on exception it walks that list **in reverse** and calls `rollback` on each. A rollback that itself fails is swallowed — the file cannot be un-written — and the batch error is the report the caller acts on. The `TransactionResult` returned to the caller always carries enough information to act without re-deriving: `success` false guarantees at least one entry in `conflicts` (validation failures) or `errors` (format/commit failures).

| `TransactionResult` field | Populated when | Meaning |
|---------------------------|----------------|---------|
| `success` | always | batch applied cleanly (or, in dry run, would have) |
| `dryRun` | always | whether this result came from a dry run — nothing was written |
| `operations` | always | the staged operations, in plan order |
| `conflicts` | validation failed | path-prefixed reasons (drift or duplicate) |
| `errors` | format or commit failed | `Format failed: …` or `Commit failed: …`; non-empty after commit means rolled back |

The `dryRun` flag short-circuits `commit` before validation — a dry run reports success without touching the tree, which lets callers preview a plan safely. The `ThrowingFileSystem` test support wraps an `InMemoryFileSystem` to make one specific write throw, which is how the rollback path is exercised deterministically.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L147), [transaction_result.dart](lib/src/core/transaction/transaction_result.dart#L6-L34), [throwing_file_system.dart](test/support/throwing_file_system.dart#L1-L27), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L158-L206)

## Integration: The DDA Build Pipeline and the Plugin Contract

The transaction kernel is the stage-6 commit of the six-stage DDA `BuildPipeline`. `BuildPipeline.plan` is pure — it scans, dispatches, assembles `code_builder` specs into one library per output file, and stages a `FileOperation.create` per output (propagating `context.force` into each operation's `force` flag) without writing. `BuildPipeline.run` then feeds those operations into a `GenerationTransaction` (overridable via `transactionFactory` for tests) and commits atomically, returning a `PipelineResult` whose `success` delegates to the commit. On the plugin side, `ZuraffaCodegenPlugin.plan` returns a `GenerationPlan` of `FileOperation`s and **never writes** — the transaction owns the write. That contract is what makes a generation run atomic and a plugin testable without a temp directory.

```mermaid
flowchart LR
    P["Plugin.plan()"] -->|"GenerationPlan"| BP["BuildPipeline.plan()"]
    BP -->|"List<FileOperation>"| GT["GenerationTransaction.add()"]
    GT -->|"commit()"| FS["FileSystem (Default or InMemory)"]
    FS -->|"TransactionResult"| PR["PipelineResult"]
```

The `FileSystem` seam is the other half of this integration: generation code never calls `dart:io` directly, so a test substitutes an `InMemoryFileSystem` and a transaction can roll one back without touching the real disk. The CLI's exit-code protocol reserves code `4` (`conflict`) for exactly the "stale evidence / concurrent ownership" state that a `ConflictPolicy.fail` validation surfaces, closing the loop between the transaction kernel and the agent-facing verdict.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L104), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L65), [file_system.dart](lib/src/core/context/file_system.dart#L1-L47), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L6-L30)

## Where to Go Next

The transaction is the commit stage; the stages that feed it are covered elsewhere. To understand how plugins declare the capabilities that order their `plan` calls before the transaction runs, read [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry). For how the `SourceFormatter` seam fits into the broader deterministic-emission story, continue to [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam). For the session-level dependency injection that supplies the `FileSystem` and `GenerationOptions` (including `dryRun` and `force`) the transaction reads, see [Generation Sessions: Injectable File Systems, Context Stores, and Progress](12-generation-sessions-injectable-file-systems-context-stores-and-progress). To see the full six-stage pipeline that stage-6 commits, read [The Six-Stage Build Pipeline: Scan, Discover, Dispatch, Assemble, Emit, Commit](19-the-six-stage-build-pipeline-scan-discover-dispatch-assemble-emit-commit).