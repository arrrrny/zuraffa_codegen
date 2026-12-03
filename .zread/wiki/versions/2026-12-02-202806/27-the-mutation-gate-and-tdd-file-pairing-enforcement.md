In a deterministic code generation system where Layer 3 packages (`zuraffa`, `zuraffa_flutter`, and ecosystem plugins) are emitted exclusively from Layer 2, standard line or branch coverage metrics are structurally insufficient to guarantee correctness. An unasserted boolean condition or an unchecked equality boundary in a Layer 2 emitter or builder factory can silently propagate incorrect Dart contracts into every downstream application. To eliminate this class of defects, `zuraffa_codegen` enforces two complementary, fail-closed verification gates: **TDD File-Pairing Enforcement**, which structurally guarantees that every hand-written source file under `lib/src/` is mirrored by an AST-asserting test file, and **The Mutation Gate**, which verifies behavioral efficacy by injecting canonical operator mutations (`true` $\leftrightarrow$ `false` and `==` $\leftrightarrow$ `!=`) and requiring a **100% kill rate** (`survivedCount == 0` and `timeoutCount == 0`).

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L1-L15), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L1-L7), [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L1-L15)

## Architectural Topology and Dual-Backend Design

The mutation and TDD enforcement subsystem is partitioned across four pure-Dart library modules under `lib/src/` and orchestrated by the standalone CLI entrypoint `tool/mutation_gate.dart`. Rather than coupling mutation testing to a single third-party tool, the architecture separates **structural pairing + AST assertion auditing** (`TddPairingAuditor`), **external `mutation_test` xUnit report grading** (`MutationGateRunner` and `MutationGateReport`), and **self-contained textual mutation execution** (`lib/src/mutation/mutation_gate.dart`). The following component diagram illustrates how the CLI dispatcher routes commands to each module and how the CI workflow and MCP server consume these capabilities.

```mermaid
graph TD
    CLI["tool/mutation_gate.dart (CLI Dispatcher)"]
    WF[".github/workflows/mutation-gate.yaml"]
    MCP["TestCapability (zfa_mutation_gate MCP Tool)"]

    subgraph TDD_Pkg["lib/src/tdd/mutation_gate/"]
        Auditor["TddPairingAuditor<br/>(AST Pairing + Assertion Check)"]
        Runner["MutationGateRunner<br/>(XUnit & Compact XML Grader)"]
        Report["MutationGateReport<br/>(Human-Readable Renderer)"]
    end

    subgraph Mut_Pkg["lib/src/mutation/mutation_gate.dart"]
        SelfContained["Self-Contained Textual Runner<br/>(enumerateMutants + applyMutant + runMutationGate)"]
        PairingUtil["checkTddPairing + findUnpairedSources"]
    end

    WF -->|"--check-tdd-pairing"| CLI
    WF -->|"--run / --config --strict"| CLI
    WF -->|"--scope --strict"| CLI

    CLI -->|"auditAll / auditChanged"| Auditor
    CLI -->|"evaluateFile"| Runner
    Runner --> Report
    CLI -->|"runMutationGate"| SelfContained
    SelfContained --> PairingUtil

    MCP -->|"findUnpairedSources('lib/src')"| PairingUtil
```

Every module in this subsystem is strictly pure Dart and adheres to the repository-wide **ZCG-002 conformance rule** prohibiting `StringBuffer` anywhere under `lib/`. Even the character-level lexer `_maskComments` in `lib/src/mutation/mutation_gate.dart` accumulates masked characters into a `List<String>` rather than a `StringBuffer` so that the gate mutating its own source remains compliant with the conformance scanner.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L13-L15), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L158-L165), [tool/mutation_gate.dart](tool/mutation_gate.dart#L1-L30)

## TDD File-Pairing and AST Assertion Enforcement

### Path Mirroring and Generated-File Exemptions

The foundation of test-first enforcement is a deterministic, bidirectional path mapping rule between `lib/src/` and `test/`. For any hand-written Dart source file located at `lib/src/<subpath>.dart`, its required paired test file is `test/<subpath>_test.dart`—the `lib/src/` prefix is stripped and `_test.dart` is appended to the stem. Files outside `lib/src/` (such as CLI entrypoints in `bin/` or public barrel files in `lib/`) are exempt from pairing, as are machine-generated part files matching `\.(g|zfa|zorphy)\.dart$`. Because Layer 2 emits `.zfa.dart` and `.zorphy.dart` files deterministically, requiring hand-written unit tests for generated artifacts would violate the three-layer architecture; instead, generated files are verified through golden and differential gates.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L56-L68), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L99-L113), [mutation_gate_test.dart](test/mutation/mutation_gate_test.dart#L47-L60)

### Changed-File vs. Full-Tree Auditing and AST Verification

The `TddPairingAuditor` class provides two entrypoints: `auditAll()`, which recursively scans every `.dart` file under `lib/src/`, and `auditChanged({required List<String> changed})`, which filters a provided list of repository-relative paths (populated by `git diff --name-only` against `origin/master`, falling back to `HEAD`). Merely checking that a file named `*_test.dart` exists is vulnerable to vacuous placeholder tests that contain no executable assertions. To prevent this, `TddPairingAuditor` parses each paired test file using the `package:analyzer` AST (`parseString`) and walks the syntax tree (`AstNode`) looking for a `MethodInvocation` named `test`, `group`, or `testWidgets`, or an `AssertStatement` (`assert`). Parsed verdicts are cached per test path (`Map<String, bool> assertionCache`) so shared test files are analyzed only once per audit run. Any missing test file or assertion-free test produces a `PairingFinding` with `PairingSeverity.high`, causing the gate to exit with code `1`.

Sources: [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L15-L35), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L44-L97), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L115-L138), [mutation_gate.dart](tool/mutation_gate.dart#L102-L117), [mutation_gate.dart](tool/mutation_gate.dart#L187-L198)

## Canonical Mutation Operators and Lexical Masking

### The Four-Operator Table and First-Hit Granularity

To ensure absolute determinism and cross-tool consistency between the self-contained runner and external `mutation_test` configurations, `zuraffa_codegen` restricts mutation generation to a canonical table of four literal and relational mutations: `true` $\to$ `false`, `false` $\to$ `true`, `==` $\to$ `!=`, and `!=` $\to$ `==`. For each line of code, `enumerateMutants` emits at most **one mutant per operator** (the first occurrence on that line). Boolean literals `true` and `false` are matched using word-boundary regular expressions (`\btrue\b` and `\bfalse\b`) so that identifiers such as `trueValue` are never corrupted, whereas `==` and `!=` are matched via escaped literals.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L117-L145), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L259-L266), [mutation-graphql.rules.xml](mutation-graphql.rules.xml#L3-L27)

### Offset-Preserving Comment and String Masking

A naive regex or substring replacement over Dart source code will inadvertently mutate operators inside comments or string literals, generating unobservable mutants that pollute mutation scores. Before enumerating or applying mutants, `_maskComments(String source)` performs a single-pass lexical scan that replaces the contents of comments and string literals with spaces while preserving every newline character (`\n`) and 1-based character offset. The state machine explicitly handles:

- **Line (`//`) and block (`/* ... */`) comments**, including mid-line trailing comments and multi-line blocks.
- **Single (`'...'`), double (`"..."`), and triple-quoted (`'''...'''` / `"""..."""`) strings**, including escaped quotes (`\'`) and escaped newlines (`\` followed by `\n`).
- **Raw strings (`r'...'` / `r"..."`)**, identified only when `r` appears at a valid token boundary (not preceded by an identifier character `[A-Za-z0-9_$]`), where backslash escaping is disabled.
- **Fail-closed termination**: if a block comment or string literal is left unterminated at the end of the file, the remainder of the file is masked rather than treated as executable code.

When `applyMutant` executes, it uses the exact same masked view to locate the target token's character offset on the specified line and splices the replacement token into the original unmasked line before writing the mutated file.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L125-L145), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L147-L248), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L283-L305)

## Dual Mutation Execution Backends

The `tool/mutation_gate.dart` CLI supports two distinct mutation execution backends designed for different stages of the development lifecycle: grading an external `package:mutation_test` run (`--run` / `--config`) and running the zero-dependency, self-contained textual scope runner (`--scope`).

```mermaid
flowchart TD
    Start(["tool/mutation_gate.dart"]) --> ModeCheck{"Mode Flag"}

    ModeCheck -->|"--check-tdd-pairing"| PairMode["TddPairingAuditor<br/>(auditAll or auditChanged)"]
    PairMode --> PairPass{"findings.isEmpty?"}
    PairPass -->|"Yes"| Exit0["Exit 0 (PASS)"]
    PairPass -->|"No"| Exit1["Exit 1 (FAIL)"]

    ModeCheck -->|"--run <config.xml>"| RunExt["Spawn: dart run mutation_test<br/>Timeout: 30 mins"]
    RunExt --> FindXunit["Locate *.xunit.xml in Temp Dir"]
    FindXunit --> GradeExt["MutationGateRunner.evaluateFile"]

    ModeCheck -->|"--config <report.xml>"| GradeExt
    GradeExt --> StrictCheck1{"--strict?"}
    StrictCheck1 -->|"No"| Exit0
    StrictCheck1 -->|"Yes"| Verdict1{"strictPass?<br/>(killed == total > 0)"}
    Verdict1 -->|"Yes"| Exit0
    Verdict1 -->|"No"| Exit1

    ModeCheck -->|"--scope <scope.xml>"| ParseScope["parseMutationConfig"]
    ParseScope --> RunScope["runMutationGate:<br/>1. checkTddPairing<br/>2. Apply each Mutant & run test-command"]
    RunScope --> StrictCheck2{"--strict?"}
    StrictCheck2 -->|"No"| Exit0
    StrictCheck2 -->|"Yes"| Verdict2{"strictOk?<br/>(survived == 0 && pairing.ok)"}
    Verdict2 -->|"Yes"| Exit0
    Verdict2 -->|"No"| Exit1
```

### Backend A: External `mutation_test` Runner and XUnit Grading

When integrating with the external `package:mutation_test` tool (`mutation-test.config.xml`, `mutation-graphql.config.xml`), `tool/mutation_gate.dart` provides two modes: `--config <report.xml>` grades an existing XML report produced by `mutation_test --format xunit`, while `--run <mutation-test.config.xml>` executes `dart run mutation_test <config> --format xunit --output <tempDir>` under a **30-minute outer timeout**, locates the generated `*.xunit.xml` file, grades it, and cleans up the temporary directory. `MutationGateRunner.parseReport` inspects the root element (`<testsuites` vs. `<mutation>`) to route between the production xUnit parser (`_parseXunit`) and the compact seeded-fixture parser (`_parseMutant`).

In `_parseXunit`, suite attributes (`tests`, `failures`, `errors`) are accumulated across all `<testsuite>` elements. Because `mutation_test` writes `timeoutCount + notCoveredCount` into the suite's `errors` attribute, `MutationGateRunner` subtracts `errors` (`blocked`) from `killed = total - survived - blocked` so that code paths **not covered by tests** (`<error type="not covered by tests">`) can never be miscounted as killed mutants. Furthermore, individual `<testcase>` elements are classified strictly by their `<error type="...">` attribute (`timeout` vs. `not covered by tests`) rather than body text, preventing false positives when a mutant's source snippet happens to contain the word `timeout`. Under `--strict`, the gate passes only when `MutationResult.strictPass` holds (`totalMutants > 0 && killedCount == totalMutants`).

Sources: [mutation_gate.dart](tool/mutation_gate.dart#L38-L46), [mutation_gate.dart](tool/mutation_gate.dart#L119-L185), [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L34-L103), [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L104-L166)

### Backend B: Self-Contained Textual Scope Runner

To allow the repository to mutate its own core modules (`lib/src/mutation`, `lib/src/core/builder/factories`, `lib/src/plugins`, `lib/src/core/catalog`, `lib/src/mcp`) without any third-party package dependency, `--scope <mutation-scope.xml>` invokes `runMutationGate`. The scope XML is parsed by `parseMutationConfig` into a `MutationConfig` containing `<target>` directories and a `<test-command>`. For every `.dart` file discovered under the configured target directories, `runMutationGate` enumerates all `Mutant` instances, writes the mutated file to disk using `applyMutant`, executes `<test-command>` via `sh -c`, and **always restores the original file byte-for-byte in a `finally` block**. If the test command exits with code `0` on a mutated file, the mutant is recorded as **survived**. In `--strict` mode, `MutationReport.strictOk` requires both `survived == 0` and `pairing.ok == true`.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L21-L54), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L268-L348), [mutation_gate.dart](tool/mutation_gate.dart#L62-L100)

## CLI Modes, Exit Codes, and Configuration Matrix

All four execution modes of `tool/mutation_gate.dart` are summarized below, alongside the repository's XML scope and configuration files.

| CLI Mode / Flag | Primary Class / Function | Input Artifact | Strict Pass Condition | Exit Codes |
| :--- | :--- | :--- | :--- | :--- |
| `--check-tdd-pairing [--all]` | `TddPairingAuditor` (`auditAll` / `auditChanged`) | `lib/src/**.dart` (all or `git diff` vs `origin/master` / `HEAD`) | Every non-generated `lib/src/**.dart` has a paired `test/**_test.dart` with an AST assertion | `0` = pass, `1` = violation(s) found |
| `--config <report.xml> [--strict]` | `MutationGateRunner.evaluateFile` | `mutation_test` xUnit or compact XML report | Non-strict: always `0`. Strict: `totalMutants > 0 && killedCount == totalMutants` | `0` = pass, `1` = fail (or missing file), `64` = usage error |
| `--run <config.xml> [--strict]` | `tool/mutation_gate.dart` (`_runAndGrade`) | `mutation_test` config XML (e.g. `mutation-test.config.xml`) | Tool exits `0` (threshold $\ge 100\%$) AND (if `--strict`) `strictPass` is true; 30m timeout | `0` = pass, `1` = tool error / timeout / strict failure |
| `--scope <scope.xml> [--strict]` | `runMutationGate` (`lib/src/mutation`) | Self-contained scope XML (`<targets>` + `<test-command>`) | Non-strict: always `0`. Strict: `survived == 0 && pairing.ok` | `0` = pass, `1` = strict failure, `65` = invalid XML, `66` = file not found |

Sources: [mutation_gate.dart](tool/mutation_gate.dart#L1-L60), [mutation_gate.dart](tool/mutation_gate.dart#L62-L125), [mutation_gate_report.dart](lib/src/tdd/mutation_gate/mutation_gate_report.dart#L11-L31)

The table below catalogs the XML configuration and scope definitions maintained at the repository root and how they map to the CI pipeline in `.github/workflows/mutation-gate.yaml`.

| XML Configuration File | Target Scope / Files | Paired Test Command | Execution in CI (`.github/workflows/mutation-gate.yaml`) |
| :--- | :--- | :--- | :--- |
| `mutation-test.config.xml` | `lib/src/tdd/mutation_gate/*.dart` (`failure="100"`) | `dart test test/tdd/mutation_gate/` (120s timeout) | Step 2: `--run mutation-test.config.xml --strict` |
| `mutation-scope.xml` | `lib/src/mutation`, `lib/src/core/builder/factories`, `lib/src/plugins` | `dart test test/mutation test/core/builder test/plugins` | Step 3: `--scope mutation-scope.xml --strict` |
| `mutation-scope-plugins.xml` | `lib/src/plugins`, `lib/src/core/builder/factories` | `dart test test/plugins test/core/builder` | Step 4: `--scope mutation-scope-plugins.xml --strict` |
| `mutation-scope-catalog.xml` | `lib/src/core/catalog`, `lib/src/mcp` | `dart test test/core/catalog test/mcp test/cli/catalog_command_test.dart` | Available for catalog/MCP scope runs (`--scope`) |
| `mutation-graphql.config.xml` | `lib/src/graphql/{types,schema,sdl,diff,mapping,introspection,cache,document,codegen}/*.dart` | `dart test test/graphql/` (120s timeout) | External `mutation_test` config (`--run` / `--config`) |
| `mutation-graphql.rules.xml` | Operator rules (`zfa.op.eq`, `zfa.op.neq`, `zfa.literal.true`, `zfa.literal.false`) | Passed via `mutation_test -r mutation-graphql.rules.xml` | Disables builtin rules to enforce the canonical 4-operator table |

Sources: [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L18-L51), [mutation-test.config.xml](mutation-test.config.xml#L1-L33), [mutation-scope.xml](mutation-scope.xml#L1-L23), [mutation-scope-plugins.xml](mutation-scope-plugins.xml#L1-L22), [mutation-scope-catalog.xml](mutation-scope-catalog.xml#L1-L20), [mutation-graphql.config.xml](mutation-graphql.config.xml#L1-L33), [mutation-graphql.rules.xml](mutation-graphql.rules.xml#L1-L27)

## Agent Inspection via `zfa_mutation_gate`

For AI agents interacting with the codebase before generating code, `TestCapability` in `lib/src/mcp/capabilities/test_capability.dart` exposes a read-only MCP tool named `zfa_mutation_gate`. Unlike the CLI gate (which temporarily mutates files on disk to test suite sensitivity), `zfa_mutation_gate` is strictly non-destructive: it calls `findUnpairedSources(resolvedRepoRoot, const ['lib/src'])` and returns a JSON object containing `capability: "mutation"`, `pairingOk: <bool>`, `unpaired: <List<String>>`, and `survived: 0`. For end-to-end behavioral and receipt verification, see [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence) and [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server).