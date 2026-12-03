The `zfa` executable is the only surface an operator or a CI job needs in order to drive this generator: seven subcommands, one exit-code protocol, and one global working-directory flag. This page is a practical guide to that surface — how an invocation is parsed, what each subcommand does to your tree, how to read the verdict `zfa` hands back, and what to do when a command refuses. Everything here is verifiable in `bin/zfa.dart` and the `lib/src/cli` kernel; deeper machinery (the plugin graph, the proof chain, the skew contract) lives on its own pages and is linked where it belongs.

Sources: [zfa.dart](bin/zfa.dart#L1-L31), [cli_runner.dart](lib/src/cli/cli_runner.dart#L1-L8)

## The Shape of One Invocation

Every `zfa` run is a single command token followed by that command's arguments, and the split is deliberately dumb: the first token is the command, everything after it belongs to the command body. An empty argument list is not an error — it is a request for help, so a bare `zfa` prints the command list and exits successfully rather than failing a script that forgot its arguments.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L19-L33)

The entrypoint itself does exactly three things: build a `CliRunner`, register the seven subcommands into it, and assign the returned integer to `exitCode`. There is no `main`-level branching, which means the process exit status is always the runner's verdict and never an accident of control flow.

Sources: [zfa.dart](bin/zfa.dart#L20-L30)

```mermaid
flowchart TD
    A["zfa &lt;command&gt; [args]"] --> B["_extractCwd: pull -C &lt;dir&gt; out of argv"]
    B -->|"-C with no value"| U1["stderr + fix line<br/>exit 2"]
    B --> C{"command == help<br/>or --help ?"}
    C -->|yes| H["print commands + exit table<br/>exit 0"]
    C -->|no| D{"command registered ?"}
    D -->|no| U2["unknown command<br/>exit 2"]
    D -->|yes| E["staleness probe<br/>(one warning line max)"]
    E --> F["command.run(args, context)"]
    F -->|"CliUsageException"| U3["message + zfa &lt;cmd&gt; --help<br/>exit 2"]
    F -->|"any other throw"| X["error + stack trace<br/>exit 1"]
    F -->|int| G["ExitProtocol.canonicalize"]
    G --> Z["process exit code"]
```

Two ordering details in that flow are worth internalising. The staleness probe runs *before* dispatch, so an operator debugging with an out-of-date installed binary is told so once, up front, on stderr, and never twice. And `-C` is extracted from the raw argument list before the command token is even resolved, which is why both `zfa verify -C ../app` and `zfa -C ../app verify` reach the same working directory.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L89-L128), [cli_runner.dart](lib/src/cli/cli_runner.dart#L166-L169)

## The Seven Subcommands

`zfa help` prints the registered commands sorted alphabetically, each with its one-line usage string, followed by the exit-code table verbatim. The set is closed: registering the same name twice throws an `ArgumentError`, so a subcommand cannot be silently shadowed by a plugin or a typo.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L74-L87), [cli_runner.dart](lib/src/cli/cli_runner.dart#L171-L185)

| Command | What it does to your tree | Typical exit codes |
|---|---|---|
| `zfa init <app> [--with-flutter]` | Creates `<app>/` with `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, an entrypoint and a proof-harness test | `0`, `2`, `4` |
| `zfa verify` | Runs `dart pub get`, `dart analyze`, `dart test` in the target project; writes nothing | `0`, `1`, `2` |
| `zfa entity migrate <Entity> --from <n> --to <m>` | Writes `lib/migrations/<entity>_migrate.dart` | `0`, `2` |
| `zfa catalog [--json]` | Read-only; prints the registry's symbol set | `0` |
| `zfa doctor` | Read-only; runs the proof chain plus the three-layer skew check | `0`, `1`, `3` |
| `zfa proof <check\|boundary\|skew>` | Read-only audit of boundaries, receipts and layer skew | `0`, `1`, `2`, `3` |
| `zfa self-host <emit\|verify>` | `emit` writes the `zuraffa` + `zuraffa_flutter` packages; `verify` only reads and diffs | `0`, `2`, `3` |

Sources: [init_command.dart](lib/src/cli/init_command.dart#L18-L22), [verify_command.dart](lib/src/cli/verify_command.dart#L25-L32), [entity_command.dart](lib/src/cli/entity_command.dart#L22-L26), [catalog_command.dart](lib/src/cli/catalog_command.dart#L16-L21), [doctor_command.dart](lib/src/commands/doctor_command.dart#L18-L21), [proof_command.dart](lib/src/commands/proof_command.dart#L18-L22), [self_host_command.dart](lib/src/commands/self_host_command.dart#L30-L33)

Only three of the seven write files — `init`, `entity migrate` and `self-host emit`. Everything else is a pure function of the tree, which is what makes the read-only commands safe to drop into a pre-commit hook or a CI matrix.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L80-L85), [entity_command.dart](lib/src/cli/entity_command.dart#L145-L150), [self_host_command.dart](lib/src/commands/self_host_command.dart#L103-L113)

## Global Flags: Help and the Working Directory

There are exactly two flags the kernel itself understands. `--help` (or the `help` command) prints usage and exits `0`; `-C <dir>` sets the effective working directory for the command body. The `-C` parser accepts both the spaced and the glued form, and treats a trailing `-C` with nothing after it as a grammar error rather than leaving it in the arguments for a subcommand to misread.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L89-L108), [cli_runner.dart](lib/src/cli/cli_runner.dart#L130-L133)

| Form | Result |
|---|---|
| `zfa verify -C ../my_app` | working directory `../my_app` |
| `zfa verify -C../my_app` | working directory `../my_app` (glued form) |
| `zfa -C ../my_app verify` | working directory `../my_app` (flag extracted before dispatch) |
| `zfa verify -C` | exit `2`, `--> fix: pass a directory after -C` |
| `zfa verify` | working directory is the process CWD |

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L94-L108), [cli_runner.dart](lib/src/cli/cli_runner.dart#L190-L191), [cli_runner_test.dart](test/cli/cli_runner_test.dart#L152-L229)

Every subcommand additionally honours `--help` / `-h` in its own argument list and prints its own usage line, so `zfa entity --help` and `zfa init --help` work without consulting the top-level help.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L28-L34), [init_command.dart](lib/src/cli/init_command.dart#L30-L32)

## Reading the Verdict: The Exit Protocol

Exit codes here are an API, not decoration: an agent parses the integer, not the prose. Five codes are ratified, a legacy `64` is canonicalised onto `2` at the boundary, and **every non-zero exit ends with a machine-actionable `--> fix: …` line** so a human and a script read the same instruction.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L13), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L33-L40)

| Code | Name | Meaning | What you should do |
|---|---|---|---|
| `0` | success | the operation ran and everything passed | nothing |
| `1` | failure | honest negative verdict (RED, audit failure, runtime) | read the report above the fix line |
| `2` | usage | the operation could not run *as invoked* | fix the command line; the fix line names the flag |
| `3` | drift | contract, manifest or traceability drift | regenerate (`zfa self-host emit`) or align layers |
| `4` | conflict | state conflict (concurrent ownership, stale evidence) | choose a new name or clear the directory |

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L16-L37), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L42-L48)

The runner is the single funnel for all of this: it catches `CliUsageException` and maps it to `2` with a pointer to the subcommand's own help, catches anything else and maps it to `1` with the stack trace, and passes a body's integer through `canonicalize` so a legacy code cannot leak out of the process.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L148-L164), [cli_runner_test.dart](test/cli/cli_runner_test.dart#L93-L150)

## Walkthrough: From Empty Directory to a Verified App

The intended first-contact loop is two commands. `zfa init` writes a starter app that already compiles and already contains a proof-harness test; `zfa verify` proves it by running the real Dart toolchain inside it. The scaffold is a fixed set of templates, so the same app name always produces byte-identical files.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L1-L9), [scaffold.dart](lib/src/cli/scaffold.dart#L110-L125)

```mermaid
flowchart LR
    A["zfa init my_app"] --> B["scaffold 5 files<br/>under ./my_app"]
    B --> C["prints next:<br/>cd my_app && dart pub get && zfa verify"]
    C --> D["zfa verify -C my_app"]
    D --> E["dart pub get"]
    E --> F["dart analyze"]
    F --> G["dart test"]
    G -->|all exit 0| H["verify passed<br/>exit 0"]
    E -->|non-zero| R["echo step output<br/>exit 1"]
    F -->|non-zero| R
    G -->|non-zero| R
```

`zfa init` refuses to write into a directory that already exists and has contents — a populated target is a **conflict** (`4`), not an invitation to overwrite someone's work. The name itself must satisfy the `pub` package-name rule: lowercase, digits and underscores, not starting with a digit, and not a Dart reserved word.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L69-L78), [scaffold.dart](lib/src/cli/scaffold.dart#L22-L32)

`zfa verify` is the executable form of the promise `init` makes. It resolves a real `dart` executable (the running executable when that is already a VM shape, otherwise `FLUTTER_ROOT/bin/dart`, otherwise `dart` from PATH), then runs the three steps in order and stops at the first failure, echoing that step's stdout and stderr before the fix line. If there is no `pubspec.yaml` in the working directory it exits `2` and tells you to run `zfa init` first or pass `-C`.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L43-L88), [verify_command.dart](lib/src/cli/verify_command.dart#L97-L115)

## Emitting Code on Purpose: `entity migrate`

`zfa entity` is a command group, and today it carries one subcommand: `migrate`, the codegen half of schema migration. It takes exactly one PascalCase entity name plus `--from` and `--to` version numbers, validates that the entity name is a usable Dart type name and that `--to` is strictly greater than `--from` (migrations only upgrade), then writes the upcaster chain to `lib/migrations/<entity>_migrate.dart` under the effective working directory.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L1-L9), [entity_command.dart](lib/src/cli/entity_command.dart#L100-L136)

```bash
zfa entity migrate Product --from 1 --to 3 -C ../my_app
# emitted migrateProduct (1 -> 3): lib/migrations/product_migrate.dart
```

The file stem is derived through `snakeCase`, which is why the entity-name regex forbids leading, trailing or doubled underscores: the name has to survive the trip into a filename cleanly. An unknown entity subcommand, a missing name, a non-integer version or a reversed version range are all usage errors (`2`), each with its own fix line.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L145-L162), [entity_command_test.dart](test/cli/entity_command_test.dart#L31-L45)

## Asking What the Build Can Emit: `catalog`

`zfa catalog` answers "what could this generator produce?" without running a build. Without flags it prints a human listing of plugin ids and the capabilities each one provides; with `--json` it prints the same data as indented JSON. Both forms come from one `ZfaCatalog` value, so the human and machine views cannot disagree.

Sources: [catalog_command.dart](lib/src/cli/catalog_command.dart#L1-L6), [catalog_command.dart](lib/src/cli/catalog_command.dart#L22-L38)

The JSON object has ten fully sorted sections — `plugins`, `capabilities`, `contractIds`, `entities`, `fields`, `repositories`, `datasources`, `services`, `providers`, `routes` — which is what makes the output byte-stable and safe to diff or snapshot in a test.

Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L278-L293), [catalog_command_test.dart](test/cli/catalog_command_test.dart#L41-L53)

## Health Checks: `doctor`, `proof`, and `self-host`

`zfa doctor` is the one-shot operator verdict: it runs the proof chain (boundary hygiene plus receipts) and the three-layer skew contract, prints both reports, and returns `1` if the proof chain is unclean or `3` if the layers are skewed. Because it reuses the underlying gates' codes, an agent parses one protocol across all of them.

Sources: [doctor_command.dart](lib/src/commands/doctor_command.dart#L1-L10), [doctor_command.dart](lib/src/commands/doctor_command.dart#L26-L37)

`zfa proof` exposes the same machinery one axis at a time — `check` (the whole chain, the default when you pass no subcommand), `boundary` (violations listed on stderr), and `skew` (the layer matrix) — and an unrecognised subcommand is a usage error rather than a silent no-op.

Sources: [proof_command.dart](lib/src/commands/proof_command.dart#L22-L52)

`zfa self-host emit` regenerates the Layer 3 `zuraffa` and `zuraffa_flutter` packages from `zuraffa_core`'s allowlist barrel, resolving that barrel from the target's `.dart_tool/package_config.json` unless you pass `--core-barrel`. `zfa self-host verify` re-emits in memory and diffs, listing every drifted file and exiting `3` with `--> fix: run \`zfa self-host emit\` to regenerate`. Its option parser accepts both `--flag value` and `--flag=value`, and rejects a stray positional as unexpected rather than mistaking it for a flag with a missing value.

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L38-L99), [self_host_command.dart](lib/src/commands/self_host_command.dart#L128-L164), [self_host_command.dart](lib/src/commands/self_host_command.dart#L167-L191)

## Environment Variables That Change Behaviour

The CLI reads a small, closed set of environment variables. None of them is required for normal use; each exists for a specific degraded or scaled environment.

| Variable | Effect | Default |
|---|---|---|
| `ZFA_ALLOW_JIT` | Exactly `1` permits spawning a `.dart` zfa entrypoint through the VM (with one warning line); any other value keeps the compiled-child policy | off |
| `ZFA_TEST_TIMEOUT_SCALE` | Multiplies the 100s AOT compile budget; missing, unparsable, non-finite or `< 1.0` values read as `1.0`, so the scale only ever relaxes a budget | `1.0` |
| `FLUTTER_ROOT` | Source of `bin/dart` (or `bin/cache/dart-sdk/bin/dart`) when `zfa verify` cannot use the running executable | unset |
| `ZFA_BIN` | Which entrypoint the repo's wrapper scripts invoke | `bin/zfa.dart` |

Sources: [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L23-L43), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L101-L117), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L326-L341), [verify_command.dart](lib/src/cli/verify_command.dart#L97-L115), [proof_smoke.sh](tools/proof_smoke.sh#L10-L14)

The no-JIT rule is not a style preference: spawning `dart bin/zfa.dart` pays the VM front-end plus a full-package JIT compile before a single command runs, so a source entrypoint is AOT compiled once into `.dart_tool/zfa_cli_bin/` and every child spawns that artifact. A compile that fails, times out or writes nothing throws loudly with the exact command line attached — there is deliberately no silent fallback.

Sources: [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L1-L14), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L216-L294)

## Troubleshooting

| Symptom | Exit | Cause | Fix |
|---|---|---|---|
| `unknown command "…" ` | `2` | the token is not one of the seven registered names | run `zfa help` |
| `missing directory after -C` | `2` | `-C` was the last token | put a path after it, or drop the flag |
| `target directory "…" already exists and is not empty` | `4` | `init` will not clobber work | choose a new name or empty the directory |
| `no pubspec.yaml in "…"` | `2` | `verify` ran outside a Dart project | `zfa init <app>` first, or pass `-C <project>` |
| `⚠️ installed zfa (abc123) is older than this checkout (def456)` | still `0`–`4` | the installed snapshot predates the worktree HEAD | rebuild the installed binary |
| `self-host verify: DRIFT in N file(s)` | `3` | the Layer 3 packages were hand-edited | `zfa self-host emit` |
| `ZfaCompilationException: dart compile exe failed` | `1` | the one-time AOT build of the CLI failed | read the printed command, or set `ZFA_ALLOW_JIT=1` in a degraded environment |

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L136-L141), [init_command.dart](lib/src/cli/init_command.dart#L71-L78), [verify_command.dart](lib/src/cli/verify_command.dart#L44-L54), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L66-L77), [self_host_command.dart](lib/src/commands/self_host_command.dart#L82-L91), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L56-L84)

The staleness warning is intentionally silent whenever the answer is unknowable: a source or VM run has no installed binary, a missing `zfa.build_commit` marker proves nothing, a directory outside a worktree has no HEAD, and a worktree without commits resolves no HEAD. Silence there is a design decision, not a gap.

Sources: [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L1-L14), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L175-L195)

## Where to Go Next

If you have not built the executable yet, start with [Quick Start: Installing, Building, and Running Your First Generation](2-quick-start-installing-building-and-running-your-first-generation), then return here for the full command grammar. To see where the seven commands sit in the package layout, read [Repository Map: How the Codebase Is Organized](3-repository-map-how-the-codebase-is-organized). The natural next step after `zfa verify` is [Running the Test Suite and the Quality Gates Locally](5-running-the-test-suite-and-the-quality-gates-locally), which covers the gates behind `doctor` and `proof`: [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification), [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification) and [The Three-Layer Skew Contract and Version Alignment](25-the-three-layer-skew-contract-and-version-alignment). For what `zfa catalog` is actually enumerating, continue to [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) and [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities); for the agent-facing alternative to the CLI, see [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface).