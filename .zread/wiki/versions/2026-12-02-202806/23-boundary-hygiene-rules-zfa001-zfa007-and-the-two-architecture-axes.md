The `BoundaryHygieneAuditor` is the structural conscience of the proof.v2 trust model. It is a **pure function of a source tree**: given a root directory, it parses every hand-written Dart file with the analyzer AST and emits one `BoundaryViolation` per broken rule, each carrying a stable `ZFA0NN` wire code and an actionable `--> fix:` prescription. This page dissects the seven rules that make up the `ZFA001`–`ZFA007` family and the **two architecture axes** — the CRUD axis and the behavioral axis — that give the generator its dependency-inversion guarantees. The auditor is deliberately AST-based rather than regex-based, honoring the repository's first rule that source is analyzed structurally, never pattern-matched as text.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L1-L26)

## The Two Architecture Axes

The generator organizes every emitted application along **two orthogonal dependency axes**, and the auditor exists to keep them from collapsing into each other. The **CRUD axis** governs data persistence: a domain-facing `*Repository` interface is implemented by a concrete `*DataSource` in the data layer. The **behavioral axis** governs capability logic: a domain-facing `*Service` interface is implemented by a concrete `*Provider`. Both axes share the same shape — an abstract contract in `domain/` and exactly one concrete implementation family in `data/` — which is precisely what makes them mechanically auditable.

```mermaid
graph TD
    subgraph Domain["domain/ (pure contracts)"]
        R["*Repository interface<br/>(CRUD axis)"]
        S["*Service interface<br/>(behavioral axis)"]
        UC["*UseCase / *Controller<br/>(depends on interfaces only)"]
    end
    subgraph Data["data/ (concrete implementations)"]
        DS["*DataSource<br/>(datasources/)"]
        PV["*Provider<br/>(providers/)"]
    end
    R -->|ZFA001 implements| DS
    S -->|ZFA002 implements| PV
    UC -->|ZFA005 depends on| R
    UC -.->|ZFA005 forbids| DS
    UC -.->|ZFA005 forbids| PV
```

The two axes are mirrored in the DI emitter, which binds `<Entity>Repository` to a `Remote<Entity>DataSource` / `Local<Entity>DataSource` pair (or a `Mock<Entity>DataSource` in the mock world) and binds each `<Capability>Service` to a `<Driver><Capability>Provider`. The auditor is the static counterpart to that runtime wiring: it guarantees the source tree actually conforms to the axis the DI plugin assumes.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L8-L13), [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L1-L14)

## Anatomy of a Violation

Every rule violation is a `BoundaryViolation` value object holding the broken `rule`, the repo-relative `path`, and a one-line `message`. Its `reportLine` getter renders the canonical two-line output — the `ZFA0NN path: message` header followed by the rule's `fixHint` — which is what both the CLI and the proof chain print. The `BoundaryRule` enum is the single source of truth for codes and remediation text, so a new rule is added by extending the enum and its `fixHint` switch.

| Rule | Code | Axis / Concern | One-line contract |
|------|------|----------------|-------------------|
| `crudAxis` | `ZFA001` | CRUD axis | `domain/repositories/` end in `Repository`; concrete `*Repository` lives in `data/datasources/` ending in `DataSource` |
| `behavioralAxis` | `ZFA002` | Behavioral axis | `domain/services/` end in `Service`; concrete `*Service` lives in `data/providers/` ending in `Provider` |
| `noImpl` | `ZFA003` | Naming hygiene | Zero `*Impl` suffixes on any class, mixin, typedef, or file |
| `purity` | `ZFA004` | Layer purity | No `package:flutter`, no data-layer imports, no `.fromWire(...)` in domain/presentation |
| `dependencyInversion` | `ZFA005` | Inversion | UseCase/Controller depend only on `*Repository`/`*Service`, never `*DataSource`/`*Provider` |
| `trustedBoundary` | `ZFA006` | Contract shape | Repository/Service/UseCase methods take `ZfaContext` last and return `Result` |
| `noBoolFlags` | `ZFA007` | Lifecycle state | No lifecycle booleans on behavioral methods or `@ZorphyState` models |

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L36-L122)

## The Audit Sweep and Determinism

`audit()` walks `lib/` recursively, skips generated `*.zfa.dart` and `*.zorphy.dart` artifacts so the generator never flags its own output, parses each remaining file into a `CompilationUnit`, and accumulates violations. The result is sorted by `(path, code, message)` and wrapped unmodifiable, guaranteeing that the **same tree always yields the same report** — a property the test suite pins explicitly. Path segments (`domain`, `presentation`, `repositories`, `services`, `datasources`, `providers`) are computed once per file and reused across every rule, so classification cost is paid a single time.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L133-L168), [boundary_hygiene_auditor_test.dart](test/proof/boundary_hygiene_auditor_test.dart#L263-L273)

## Rule Mechanics: The Two Axes (ZFA001 / ZFA002)

The axis rules fire on three conditions each, evaluated inside `_auditClass`. For the **CRUD axis**, an abstract class in `repositories/` whose name does not end in `Repository` is rejected; a class implementing a `*Repository` that lives outside `data/datasources/` is rejected; and a concrete datasource that fails to end in `DataSource` is rejected. The **behavioral axis** applies the identical three-pronged test with `Service`/`Provider` and `services/`/`providers/`. Detection of the concrete side relies on the `implements` clause, so a class is bound to its axis by what it implements, not by its name alone.

| Axis | Abstract contract check | Concrete location check | Concrete name check |
|------|-------------------------|-------------------------|---------------------|
| CRUD (`ZFA001`) | `repositories/` + abstract ⇒ must end `Repository` | implements `*Repository` ⇒ must be in `datasources/` | in `datasources/` ⇒ must end `DataSource` |
| Behavioral (`ZFA002`) | `services/` + abstract ⇒ must end `Service` | implements `*Service` ⇒ must be in `providers/` | in `providers/` ⇒ must end `Provider` |

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L266-L336)

## Rule Mechanics: Naming and Purity (ZFA003 / ZFA004)

`ZFA003` is enforced at two granularities: the **file stem** is checked against `_impl$` (catching `..._impl.dart`), and every class, mixin, and typedef name is checked against `Impl$` via `_auditTypeName`. `ZFA004` guards domain and presentation purity through three independent probes — import directives containing `package:flutter` or `/data/datasources/` / `/data/providers/`, and any `.fromWire(...)` or `.fromTrusted(...)` invocation discovered by a dedicated `_FromWireVisitor` that walks the whole subtree. The visitor matches method invocations specifically, so a factory *declaration* named `fromWire` is not miscounted as a call.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L170-L250), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L471-L487)

## Rule Mechanics: Inversion and Trusted Boundaries (ZFA005 / ZFA006)

`ZFA005` inspects the fields of any `*UseCase` or `*Controller` and rejects a field whose type ends in `DataSource` or `Provider`, forcing the type to depend on the abstract `*Repository`/`*Service` instead. `ZFA006` enforces the **trusted boundary contract** on every method of a Repository, Service, or UseCase: the last parameter must be a `ZfaContext` and the return type must contain `Result<`. A method missing either is flagged with the offending return type quoted in the message, giving the developer the exact shape to restore.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L338-L383)

## Rule Mechanics: No Lifecycle Booleans (ZFA007)

`ZFA007` operates on two surfaces. On behavioral methods (Repository/Service/UseCase) and on `@ZorphyState` models, any `bool` parameter is rejected; state models must additionally return `AsyncSlice<T>` from their methods. On state-model **fields**, a boolean whose name is a known lifecycle flag (`isLoading`, `hasError`, `isSubmitting`) is rejected. State-model detection uses the `@ZorphyState` annotation as the primary signal, with a `*State` name suffix as a deliberately narrow fallback for legacy annotation-free models — a heuristic whose blast radius the source documents openly.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L385-L434), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L454-L490)

## Integration into the Proof Chain and CLI

The auditor is not an island; it is the first gate of the proof.v2 pipeline. `ProofChainRunner.run()` invokes `BoundaryHygieneAuditor.audit()` before any receipt verification and, on any violation, short-circuits to **exit code `2` (boundary)** — the highest-precedence verdict, ahead of missing-receipt, skew, and drift. The `zfa proof` command exposes this three ways: `check` runs the full chain, `boundary` runs only the auditor (printing violations to stderr), and `skew` runs the layer-skew contract. This makes boundary hygiene the most actionable structural failure a CI pipeline can surface.

```mermaid
flowchart LR
    A["zfa proof check"] --> B["BoundaryHygieneAuditor.audit()"]
    B -->|violations| C["exit 2 · boundary"]
    B -->|clean| D["receipt + skew + drift gates"]
    E["zfa proof boundary"] --> B
    F["zfa proof skew"] --> G["SkewContract"]
```

| Command | Runs | Non-clean exit |
|---------|------|----------------|
| `zfa proof check` | Full `ProofChainRunner` (boundary first) | `2` boundary / `3` missing / `4` skew / `1` drift |
| `zfa proof boundary` | `BoundaryHygieneAuditor` only | `1` failure |
| `zfa proof skew` | `SkewContract` only | `1` drift |

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L85-L112), [proof_command.dart](lib/src/commands/proof_command.dart#L18-L54), [zfa.dart](bin/zfa.dart#L27-L27)

## Verification Coverage

The auditor's behavior is pinned by a table-driven test suite that builds temporary trees and asserts one rule at a time: each axis accepts a well-formed interface/implementation pair and rejects each of its three failure modes, `ZFA003` catches class/mixin/typedef/`_impl.dart` cases, `ZFA004` distinguishes a real `.fromWire` call from a declaration, and `ZFA005`/`ZFA006`/`ZFA007` each carry accept-and-reject pairs. A final determinism group confirms violations come back sorted by `path` then `code`, locking the pure-function contract in place.

Sources: [boundary_hygiene_auditor_test.dart](test/proof/boundary_hygiene_auditor_test.dart#L37-L273)

## Where to Go Next

The boundary auditor is only the first gate. To understand how its `exit 2` verdict fits the full precedence order alongside receipts and drift, read [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence). For how the generator proves its own Layer 3 output is reproducible, continue to [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3). To see the sibling `ZFA008` contract-skew rule and cross-layer version floors in action, read [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors). The `zfa proof` command surface itself is documented in [The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host).