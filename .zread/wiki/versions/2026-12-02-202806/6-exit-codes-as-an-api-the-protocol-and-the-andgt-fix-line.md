`zfa` is built to be driven by agents and CI, not just by humans reading prose. That design decision collapses into one rule: **the process exit code is the verdict, and the last line of output is the remedy**. This page explains the five ratified exit codes, the mandatory `--> fix:` line that every non-zero exit ends with, and the single funnel in the CLI that guarantees no subcommand can invent its own failure vocabulary. By the end you will be able to write a shell or CI step that branches on `zfa` results without ever parsing human text.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L13), [cli_runner.dart](lib/src/cli/cli_runner.dart#L1-L8)

## The Five Codes and What Each One Means

The protocol is deliberately small. Five codes cover every outcome the generator can produce, and the distinctions between them are semantic, not cosmetic: a **usage** error means the command never ran, a **failure** means it ran and produced an honest negative verdict, and **drift** means the tree disagrees with a contract or a receipt. An agent that treats all non-zero codes as "something broke" throws away the most actionable signal in the system.

| Code | Name | Meaning | Typical trigger |
|------|------|---------|-----------------|
| `0` | success | the operation ran and everything passed | `verify` clean, `proof check` clean |
| `1` | failure | honest negative verdict (RED, audit failure, runtime) | tampered receipt, failing `dart test` |
| `2` | usage | the operation could not run as invoked | unknown command, missing `--to` |
| `3` | drift | contract, spec, manifest or traceability drift | layer skew, `self-host verify` mismatch |
| `4` | conflict | state conflict (concurrent ownership, stale evidence) | `zfa init` into a non-empty directory |

These constants live in one place as `static const int` fields on `ExitProtocol`, and the same table is embedded as `tableDoc` so that `zfa --help` prints verbatim what the code defines — the documentation cannot drift from the implementation because they are the same string.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L15-L48), [cli_runner.dart](lib/src/cli/cli_runner.dart#L171-L185)

## Anatomy of a Non-Zero Exit

Every non-zero exit is a two-part message. First a plain statement of what went wrong, then — as the **last line** — the fix line, always rendered by the single helper `ExitProtocol.fixLine`, which prefixes the text with the literal marker `--> fix: `. Because the marker is produced by one function, an agent can scan output for a fixed token rather than guessing at prose.

```mermaid
flowchart TD
    A["zfa &lt;command&gt; ..."] --> B{"exit code"}
    B -- "0" --> C["stdout: verdict / report"]
    B -- "non-zero" --> D["stderr: what went wrong"]
    D --> E["stderr: --&gt; fix: &lt;action&gt; (last line)"]
    C --> F["agent: proceed"]
    E --> G["agent: parse marker, act, retry"]
```

The convention is not limited to the CLI shell. The same marker appears in the boundary auditor's per-violation report line, in the proof chain's refusal reports, in the skew contract's refusal, and in `ZfaMisuseError.toString()`. That last one matters most for library consumers: a misuse error has **no constructor without a `fixHint`**, so a bare `StateError`-style stack frame with no remediation is structurally impossible to produce.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L39-L40), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L117-L118), [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L10-L25), [skew_contract.dart](lib/src/skew/skew_contract.dart#L92-L100)

## One Funnel: Why a Subcommand Cannot Invent an Exit Code

The architectural guarantee comes from `CliRunner`. A subcommand is just a `CliCommand` record — a name, a usage line, and a body that returns an `int` — and the runner owns argument grammar, the error funnel, and the exit code. `run` never throws: it canonicalizes whatever the body returns and converts every escape path into a protocol code with its own fix line.

```mermaid
flowchart TD
    A["run(argv)"] --> B["extract -C &lt;dir&gt;"]
    B -- "missing dir" --> U1["2 usage + fix line"]
    B --> C["parse command (default: help)"]
    C --> D["staleness warning (once, up front)"]
    D --> E{"help | --help ?"}
    E -- "yes" --> Z["0 success + exit table"]
    E -- "no" --> F{"command registered?"}
    F -- "no" --> U2["2 usage + fix line"]
    F -- "yes" --> G["command.run(args, ctx)"]
    G --> H["canonicalize(code)"]
    G -- "CliUsageException" --> U3["2 usage + 'zfa &lt;cmd&gt; --help'"]
    G -- "any other error" --> R["1 failure + stack trace"]
```

Three consequences follow directly from this shape. A body that throws `CliUsageException` is reported as usage with a pointer to that command's own help, not as a crash. Any other thrown object becomes exit `1` with the error, a fix line, and the stack trace. And the staleness probe runs **before** dispatch, so an operator debugging with an out-of-date installed binary is told so exactly once, up front, regardless of which subcommand follows.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L35-L62), [cli_runner.dart](lib/src/cli/cli_runner.dart#L110-L169), [cli_runner.dart](lib/src/cli/cli_runner.dart#L89-L108)

## The Legacy `64` and the Canonicalize Seam

Older surfaces in this repository — notably the standalone `mutation_gate` and `tdd_verify` tools — still exit with BSD `sysexits` codes such as `64`, `65`, and `66`. Rather than rewriting every tool at once, the protocol keeps a single migration seam: `ExitProtocol.canonicalize` maps the pre-protocol `EX_USAGE` value `64` onto the canonical `2` and passes **every other code through unchanged**. The runner applies it to whatever a command body returns, so a subcommand written against the old convention still exits with the ratified code while an unknown code like `137` survives untouched.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L32-L37), [cli_runner.dart](lib/src/cli/cli_runner.dart#L148-L151), [tool/mutation_gate.dart](tool/mutation_gate.dart#L53-L59), [bin/tdd_verify.dart](bin/tdd_verify.dart#L11-L17)

## What Each Command Actually Returns

The protocol becomes concrete when you read it across the command surface. Note the pattern: grammar problems are always `2`, an honest negative audit verdict is `1`, and any disagreement between the tree and a declared contract is `3`.

| Command | `0` | `2` usage | `3` drift | `1` failure | `4` conflict |
|---------|-----|-----------|-----------|-------------|--------------|
| `init <app>` | scaffolded | bad flag / name / arity | — | — | target dir non-empty |
| `entity migrate` | emitted | bad subcommand, name, `--from`/`--to` | — | — | — |
| `verify` | all three dart steps pass | no `pubspec.yaml` | — | a dart step failed | — |
| `proof check` | receipts + boundary clean | unknown subcommand | — | receipt drift / boundary | — |
| `proof skew` | layers aligned | unknown subcommand | layer missing / off-major | — | — |
| `self-host verify` | byte-identical | bad options / no barrel | files drifted | — | — |
| `doctor` | proof + skew clean | — | skew not ok | proof not ok | — |
| `catalog` | printed | — | — | — | — |

`doctor` is the clearest illustration of code precedence: it runs the proof chain and the skew contract, then checks failure **before** drift, so a broken receipt wins over a layer mismatch and the operator fixes the more fundamental problem first.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L43-L78), [entity_command.dart](lib/src/cli/entity_command.dart#L36-L135), [verify_command.dart](lib/src/cli/verify_command.dart#L44-L87), [proof_command.dart](lib/src/commands/proof_command.dart#L25-L51), [self_host_command.dart](lib/src/commands/self_host_command.dart#L72-L99), [doctor_command.dart](lib/src/commands/doctor_command.dart#L26-L37), [catalog_command.dart](lib/src/cli/catalog_command.dart#L19-L38)

## A Note on the Proof Chain's Internal Codes

One subtlety trips up newcomers. `ProofChainRunner` defines its own five constants — `0` clean, `1` receipt drift, `2` boundary violation, `3` missing receipt, `4` version skew — with a documented precedence of **boundary > missing > skew > drift > clean**, so the most actionable structural failure wins. Those are the *runner's* internal verdict codes, and they are not the CLI protocol. The `proof` and `doctor` commands translate them: `result.ok` becomes `0` or `1`, and skew becomes `3`. If you consume the runner as a library, read `ProofChainResult.exitCode`; if you consume the CLI, read the process exit code.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L85-L98), [proof_command.dart](lib/src/commands/proof_command.dart#L26-L46)

## Consuming the Protocol

The practical rule for a caller is short enough to memorize: branch on the code, and if the code is non-zero, read the last line of stderr. A minimal shell consumer needs no text parsing beyond the marker itself.

```bash
zfa verify -C my_app
code=$?
case $code in
  0) echo "green" ;;
  2) echo "wrong invocation: $(zfa verify --help)" ;;
  3) echo "drift: regenerate and re-verify" ;;
  *) echo "failure or conflict: read the --&gt; fix: line" ;;
esac
```

Because the fix line is always last, `tail -n 1` on stderr is a reliable way to surface the remedy in a CI log summary or hand it back to an agent as its next instruction.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L110-L164), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L39-L40)

## How the Contract Is Tested

The protocol is pinned by tests rather than by convention. `exit_protocol_test.dart` asserts the five canonical values, that `canonicalize` maps `64` to `2` and passes `0, 1, 2, 3, 4, 137` through unchanged, that `fixLine` produces the exact marker string, and that `tableDoc` documents every code. `cli_runner_test.dart` then exercises the funnel end to end: an unknown command exits `2` with a fix line, a `CliUsageException` exits `2` and names the command's help, an unexpected `StateError` exits `1` with a stack trace, a body returning legacy `64` exits `2`, and `help` prints the exit table. Per-command tests pin the remaining mappings — `proof skew` exits `3` on a missing layer, a tampered artifact exits `1`, and `self-host verify` exits `3` on drift.

Sources: [exit_protocol_test.dart](test/cli/exit_protocol_test.dart#L4-L39), [cli_runner_test.dart](test/cli/cli_runner_test.dart#L62-L150), [proof_command_test.dart](test/commands/proof_command_test.dart#L50-L79), [self_host_command_test.dart](test/commands/self_host_command_test.dart#L104-L110)

## Where to Go Next

Now that the verdict channel is clear, the natural next step is the machine-readable discovery surface that pairs with it: [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server). To understand the codes `3` and `1` in depth, read [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors) and [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence). For the rules whose violations carry per-rule fix hints, see [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes). And to see the whole surface in motion, walk through [Scaffolding and Gating a Starter App End to End](5-scaffolding-and-gating-a-starter-app-end-to-end).