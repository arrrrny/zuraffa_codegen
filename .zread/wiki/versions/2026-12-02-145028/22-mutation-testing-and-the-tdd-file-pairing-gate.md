The `mutation_gate` subsystem is the repository's **fail-closed correctness ratchet**: an up-front gate that refuses to let a change land unless every hand-written `lib/src` file is mirrored by an asserting test, and unless the test suite actually *kills* every injected fault. It is deliberately two capabilities bolted into one CLI — **structural pairing** (does a test exist and assert?) and **behavioral verification** (does that test notice when the code is wrong?) — because a file can be paired yet assert nothing, and a test can exist yet be blind to a flipped boolean. This page dissects both capabilities, the four CLI modes that expose them, the report-grading logic that makes the verdict deterministic, and the self-testing discipline that keeps the gate honest about its own correctness. It is scoped to the assurance layer only; the surrounding proof-chain and determinism machinery live on other pages.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L1-L15), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L1-L7)

## Why a Two-Part Gate

The gate's design rests on a single insight: **pairing is necessary but not sufficient**. A source file with a paired `test/foo_test.dart` that contains no `expect`, no `test(...)`, and no `assert` satisfies a naive "does a test file exist" check while proving nothing. Conversely, a well-asserting test that never flips a `==` into a `!=` may still be blind to an entire class of regression. The subsystem therefore composes two independent auditors — `TddPairingAuditor` for structure and the mutation runner for behavior — and only reports green when *both* pass. The self-contained scope mode fuses them: `MutationReport.strictOk` is true only at `survived == 0 && pairing.ok`, so a single unpaired file or a single surviving mutant sinks the run.

```mermaid
flowchart TD
    A["tool/mutation_gate.dart"] --> B{"mode?"}
    B -->|--check-tdd-pairing| C["TddPairingAuditor\nstructure only"]
    B -->|--scope| D["runMutationGate\npairing + mutants"]
    B -->|--run| E["mutation_test + grade\nbehavior only"]
    B -->|--config| F["grade existing report\nbehavior only"]
    C --> G{"findings empty?"}
    D --> H{"survived==0\nAND pairing.ok?"}
    E --> I{"strictPass?\nkilled==total"}
    F --> I
    G -->|yes| PASS["exit 0"]
    G -->|no| FAIL["exit 1"]
    H -->|yes| PASS
    H -->|no| FAIL
    I -->|yes| PASS
    I -->|no| FAIL
```

The two capabilities are intentionally decoupled in code so each can be tested and reasoned about in isolation, yet the `--scope` mode recombines them to enforce the full contract in a single pass. This separation is what lets the CI workflow run the cheap structural check on changed files first, then the expensive behavioral checks against curated scopes.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L89-L98), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L268-L281), [mutation_gate.dart](tool/mutation_gate.dart#L31-L60)

## The TDD File-Pairing Gate

The pairing rule is a pure path transform: for `lib/src/foo.dart`, the required partner is `test/foo_test.dart` — the `lib/src/` prefix is dropped and `_test.dart` is appended. The auditor exposes this as a static `pairedTestPath` so the rule is testable in isolation, and it treats only files under `lib/src/` as auditable. Generated artifacts — anything matching `.g.dart`, `.zfa.dart`, or `.zorphy.dart` — are excluded by a single regular expression, because a codegen emitter's output has no hand-written test to pair and must never be forced into the rule.

The critical design choice is that the "does this test assert?" check is **AST-based, never a text regex**. The auditor parses the paired test with the `analyzer` package and walks the syntax tree, flagging the file only if it finds no `test`, `group`, `testWidgets`, or `expect` method invocation and no `AssertStatement`. This defeats the classic loophole where a file named `*_test.dart` contains a `print` and nothing else. A per-run cache keyed by test path ensures a test shared by several sources is parsed exactly once.

| Aspect | Behavior |
| --- | --- |
| Pairing transform | `lib/src/a/b.dart` → `test/a/b_test.dart` |
| Auditable roots | Only paths starting with `lib/src/` |
| Generated extensions skipped | `.g.dart`, `.zfa.dart`, `.zorphy.dart` |
| Assertion detection | AST walk for `test`/`group`/`testWidgets`/`expect`/`assert` |
| Violation severity | Always `PairingSeverity.high` (blocks the gate) |
| Modes | `auditAll()` (whole tree) vs `auditChanged()` (diff set) |

Sources: [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L44-L62), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L99-L138)

## The Self-Contained Mutation Runner

The `--scope` mode does not shell out to any external tool. It parses a `mutation-scope.xml` into a `MutationConfig` (target directories plus a test command), then for each `.dart` file under those targets it **applies one textual mutant at a time, runs the scope's own test command, and restores the file**. A mutant *survives* when the command still exits zero — meaning the suite did not notice the injected fault. The original file is always restored in a `finally` block, so the repository is never left mutated even if the test command throws.

Mutant generation is governed by a deliberately small, deterministic operator table — `true↔false` and `==↔!=` — and by a hand-written comment/string **masker**. Before enumerating operators, `_maskComments` blanks out the contents of line comments, block comments, and string literals (including raw `r'…'` and triple-quoted forms) while preserving every byte offset and line break, so a `true` inside a comment or a string is never mutated. This is what makes a surviving mutant a genuine coverage signal rather than noise. The masker builds its output as a `List<String>` of single characters rather than a `StringBuffer`, because the `no_string_buffer` conformance gate scans all of `lib/`.

| Operator | Mutates to | Notes |
| --- | --- | --- |
| `true` | `false` | Word-boundary matched, so `trueValue` is untouched |
| `false` | `true` | Word-boundary matched |
| `==` | `!=` | First hit per line only |
| `!=` | `==` | First hit per line only |

Only the **first** occurrence of each operator on a line is mutated, and comments/strings are masked before matching, so a second `==` on the same line or an operator hidden in a comment is never a target. `applyMutant` mirrors `enumerateMutants` exactly: it re-masks the source, locates the first hit on the mutant's line, and replaces only that occurrence.

Sources: [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L40-L54), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L117-L145), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L158-L248), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L283-L348)

## Grading mutation_test Reports

The `--run` and `--config` modes target the real `package:mutation_test` tool. `--run` executes `dart run mutation_test <config> --format xunit` into a private temp directory, then grades the xunit report it writes; `--config` grades an already-produced report. Grading is a **dependency-free focused scan** — no XML package is added to the import graph — implemented in `MutationGateRunner`, which understands two report shapes sniffed from the document root: the real `<testsuites>` xunit report and the compact `<mutant killed=…/>` shape used by seeded self-test fixtures.

The subtle correctness lives in `_parseXunit`. The kill count is derived as `killed = tests − failures − errors`, where the suite `errors` attribute carries `timeoutCount + notCoveredCount`. Subtracting `errors` is essential: a mutant that is *not covered by tests* must count as a non-kill, otherwise a 100% gate would pass on code the suite never exercised. Each testcase is classified by its `<error type="…">` **attribute**, never by substring over the body — the body contains the mutant's own source, so a not-covered mutant on a line mentioning the word `timeout` would be miscounted if matched textually. Strict mode passes only when `totalMutants > 0 && killedCount == totalMutants`; an empty or malformed report fails closed.

| Report shape | Root element | Parsed by |
| --- | --- | --- |
| Real `mutation_test` xunit | `<testsuites>` | `_parseXunit` |
| Compact seeded fixture | `<mutation>` | `_parseMutant` |
| Missing / empty file | — | `_empty()` → exit 1 (fail closed) |

Sources: [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L70-L102), [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L104-L166), [mutation_gate_runner.dart](lib/src/tdd/mutation_gate/mutation_gate_runner.dart#L50-L59), [mutation_gate_report.dart](lib/src/tdd/mutation_gate/mutation_gate_report.dart#L14-L30)

## The Gate CLI and Its Four Modes

`tool/mutation_gate.dart` is the single entry point. It walks upward from the current directory to the nearest `pubspec.yaml` to find the repo root, then dispatches on the first recognized flag. Each mode maps to a distinct exit-code contract, and the process exits `64` on a usage error.

| Mode | Purpose | Strict behavior |
| --- | --- | --- |
| `--check-tdd-pairing [--all]` | Pair changed (or all) `lib/src` files | Always blocks on any finding |
| `--run <config> [--strict]` | Run `mutation_test`, grade xunit | `--strict` propagates kill-rate verdict |
| `--config <report.xml> [--strict]` | Grade an existing report | `--strict` propagates kill-rate verdict |
| `--scope <scope.xml> [--strict]` | Self-contained apply-and-test | `--strict` fails unless 0 survivors |

The default pairing mode mirrors `git diff --name-only` against `origin/master` (falling back to `HEAD`), which is why CI can run it on changed files without a repo-wide `--all` that would be red on arrival against pre-existing unpaired files. The `--run` mode wraps the outer `mutation_test` process in a 30-minute timeout, because the config's own per-command timeout bounds each inner `dart test` but not the overall run. A non-zero tool exit fails the gate in both strict and non-strict modes; without `--strict` the kill-rate verdict is advisory but the tool exit is not.

Sources: [mutation_gate.dart](tool/mutation_gate.dart#L31-L60), [mutation_gate.dart](tool/mutation_gate.dart#L102-L125), [mutation_gate.dart](tool/mutation_gate.dart#L127-L198), [mutation_gate.dart](tool/mutation_gate.dart#L215-L224)

## Scopes and CI Wiring

The gate is driven by a family of XML scope files, each pairing a set of target directories with the test command that covers them. The `mutation-test.config.xml` and `mutation-graphql.config.xml` files are *tool configs* consumed by `--run` (they carry `<files>`, `<commands>`, and a `<threshold failure="100">`), whereas the `mutation-scope*.xml` files are the self-contained `<mutation-test><targets>…<test-command>` shape consumed by `--scope`. The names are kept distinct on purpose.

| File | Consumed by | Targets |
| --- | --- | --- |
| `mutation-test.config.xml` | `--run` | `lib/src/tdd/mutation_gate/*.dart` |
| `mutation-graphql.config.xml` | `--run` | `lib/src/graphql/**` |
| `mutation-scope.xml` | `--scope` | `lib/src/mutation`, `core/builder/factories`, `plugins` |
| `mutation-scope-plugins.xml` | `--scope` | `lib/src/plugins`, `core/builder/factories` |
| `mutation-scope-catalog.xml` | `--scope` | `lib/src/core/catalog`, `lib/src/mcp` |

The CI workflow wires four of these into a single job: the changed-files pairing check, the real-tool `--run` at 100% kill rate, the self-contained `mutation-scope.xml`, and the plugins scope — each under `--strict` so a single survivor or unpaired file fails the build. The workflow comments are explicit that a scope file which exists but is never run makes "every mutant must die" merely decorative, which is why each scope is deliberately invoked.

Sources: [mutation-scope.xml](mutation-scope.xml#L16-L23), [mutation-test.config.xml](mutation-test.config.xml#L22-L33), [mutation-scope-plugins.xml](mutation-scope-plugins.xml#L15-L21), [mutation-scope-catalog.xml](mutation-scope-catalog.xml#L13-L19), [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L36-L51)

## The Self-Testing Discipline

The gate is held to the same standard it enforces. The `test/tdd/mutation_gate/` suite is RED-first: `tdd_pairing_auditor_test.dart` proves a paired asserting source passes, a missing pair is a HIGH finding, an empty test is a HIGH finding, generated extensions are skipped, and `auditChanged` ignores non-`lib/src` paths. `mutation_gate_runner_test.dart` seeds strong, weak, timeout, not-covered, and multi-suite xunit fixtures to pin the exact `killed = tests − failures − errors` arithmetic and the attribute-based classification. `mutation_gate_test.dart` exercises the end-to-end contract against on-disk fixtures, including the fail-closed missing-report case.

The inline comments throughout the tests reference numbered **findings** — finding #2 (not-covered must not count as a kill), #3 (classify by `type` attribute, not body substring), #7 (shape detection must not be fooled by a quoted `<testsuite`), #8 (cache shared-test AST parses) — each of which corresponds to a concrete mutation that once survived and now has a dedicated regression test. This is the gate eating its own dog food: the tests are written so that flipping a `/` to a `*`, or an `=` to a `+`, in the gate's own source produces a failing assertion rather than a silent green.

Sources: [tdd_pairing_auditor_test.dart](test/tdd/mutation_gate/tdd_pairing_auditor_test.dart#L29-L102), [mutation_gate_runner_test.dart](test/tdd/mutation_gate/mutation_gate_runner_test.dart#L181-L227), [mutation_gate_test.dart](test/tdd/mutation_gate/mutation_gate_test.dart#L32-L70), [mutation_gate_test.dart](test/mutation/mutation_gate_test.dart#L309-L344)

## Where to Go Next

The mutation gate is one of three assurance pillars. To understand how it composes with the cryptographic receipt chain that attests a generation run, continue to [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification). To see how the generator's output is pinned byte-for-byte across runs — the property that makes a surviving mutant meaningful in the first place — read [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification). For the broader set of conformance scans (including the `no_string_buffer` gate that shapes the mutation runner's implementation) that the gate sits beside, see [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans), and for the golden-test discipline that underpins deterministic emission, see [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline).