The `zfa` executable is the single entry point to the Zuraffa v8 code generator. Everything you do with the tool — scaffold a new app, emit a migration, gate a project, inspect what the generator can build, or audit the framework's own trust boundaries — happens through one of **seven subcommands**. This page is your field guide to those seven commands: what each one does, the exact arguments it accepts, what it writes to disk, and the exit code it returns. It is written for developers who have just installed the tool and want a precise, example-driven map of the surface before diving into the deeper mechanics.

The design goal behind this surface is deliberate: a subcommand should never have to invent its own argument grammar, error format, or exit code. Those three concerns live in one shared kernel, so every command behaves consistently and every failure is machine-actionable. Understanding that shared kernel first makes the individual commands trivial to reason about.

Sources: [zfa.dart](bin/zfa.dart#L1-L31), [cli_runner.dart](lib/src/cli/cli_runner.dart#L1-L8)

## The Anatomy of a `zfa` Invocation

Every invocation flows through a single kernel, the `CliRunner`. The `main` function in the entrypoint constructs one runner, registers all seven commands onto it, and maps the returned integer onto the process exit code. The runner owns three things that no subcommand is allowed to re-implement: the argument grammar (splitting `argv` into a command name and its arguments), a single error funnel (every failure is caught and reported on `stderr` with a `--> fix:` line), and the exit code itself.

Before any command dispatches, the runner performs two housekeeping steps. First it extracts a global `-C <dir>` flag — a working-directory override that works the same way `make -C` does — and removes it from the arguments so the subcommand never sees it. Second it runs a **staleness probe**: if you are running a compiled `zfa` binary that is older than the checkout you are standing in, it prints one advisory warning line up front, so an operator debugging with a stale binary is told so once instead of chasing a phantom bug.

```mermaid
flowchart TD
    A["zfa &lt;command&gt; [args]"] --> B["CliRunner.run(argv)"]
    B --> C["Extract -C &lt;dir&gt; override"]
    C --> D["Staleness probe (warn once)"]
    D --> E{"command == help?"}
    E -->|yes| F["Print help + exit-code table"]
    E -->|no| G{"command registered?"}
    G -->|no| H["stderr + fix line → exit 2"]
    G -->|yes| I["command.run(args, context)"]
    I --> J["ExitProtocol.canonicalize → exit code"]
```

The `CliRunContext` handed to each command carries the `stdout` and `stderr` sinks plus the effective `cwd`. This is what makes commands testable: a test passes in-memory sinks and a temp directory, and never touches the real terminal or process working directory. If a command throws, the runner catches it, prints the error and stack trace with a fix line, and returns the generic failure code — so the process **never crashes with an uncaught exception**.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L18-L62), [cli_runner.dart](lib/src/cli/cli_runner.dart#L110-L169), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L1-L14)

## The Seven Commands at a Glance

The table below is the complete surface. Each command is registered in `main` and appears in `zfa help` with the usage string shown here.

| Command | Purpose | Key arguments | Writes to disk? | Typical exit codes |
|---------|---------|---------------|-----------------|--------------------|
| `init` | Scaffold a compiling starter app | `<app> [--with-flutter]` | Yes — a whole new directory | `0`, `2`, `4` |
| `entity` | Emit an entity migration upcaster chain | `migrate <Entity> --from <n> --to <m>` | Yes — one `.dart` file | `0`, `2` |
| `verify` | Gate a project via the Dart toolchain | `[-C <project>]` | No | `0`, `1`, `2` |
| `catalog` | List the symbols a build can emit | `[--json]` | No | `0` |
| `proof` | Audit trust boundaries, receipts, skew | `check\|boundary\|skew` | No | `0`, `1`, `2`, `3` |
| `doctor` | Run proof chain + skew health check | `[-C <project>]` | No | `0`, `1`, `3` |
| `self-host` | Emit or verify the Layer 3 packages | `emit\|verify [--zuraffa …]` | Yes (emit) | `0`, `2`, `3` |

Sources: [zfa.dart](bin/zfa.dart#L20-L30), [cli_runner.dart](lib/src/cli/cli_runner.dart#L171-L185)

## `zfa init` — Scaffold a Starter App

`zfa init <app>` generates a complete, compiling, `zfa verify`-clean starter project in a fresh directory named after the app. It is the fastest path from zero to a project that already passes its own gate. The command accepts a single positional app name and an optional `--with-flutter` flag that switches the scaffold from a pure-Dart app to a Flutter app.

The command is intentionally conservative about your filesystem: it **never clobbers existing work**. If the target directory already exists and is non-empty, `init` treats that as a conflict and refuses, returning the conflict exit code rather than overwriting anything. The app name is validated against the `pub` package-name rules — lowercase, may contain digits and underscores, must not start with a digit, and must not be a Dart reserved word.

The scaffold it writes is a small, deterministic set of files: a `pubspec.yaml`, an `analysis_options.yaml`, a `.gitignore`, an entrypoint (`bin/main.dart` for Dart or `lib/main.dart` for Flutter), and a `test/proof_harness_test.dart` that proves the kernel wiring on the first test run. Every template is a pure function of its inputs, so the same app name always produces byte-identical output.

```
zfa init my_app              # pure-Dart starter
zfa init my_app --with-flutter   # Flutter starter
```

On success it prints the list of created files and a suggested next step: `cd my_app && dart pub get && zfa verify`. That next step is not a coincidence — `init` is designed so the very next command you run is the gate described below.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L1-L95), [scaffold.dart](lib/src/cli/scaffold.dart#L106-L125), [scaffold.dart](lib/src/cli/scaffold.dart#L22-L32)

## `zfa entity` — Emit an Entity Migration

The `entity` command is a **command group**: today it carries a single subcommand, `migrate`. `zfa entity migrate <Entity> --from <n> --to <m>` emits the upcaster chain for a versioned entity — the code-generation half of a schema migration. It is a thin CLI shell over a deterministic library builder: it parses and validates the grammar, then writes one file to `lib/migrations/<entity>_migrate.dart` under the effective working directory.

The validation rules encode real invariants. The entity name must be a PascalCase Dart type name (so it flows cleanly into the snake_case file stem). Both `--from` and `--to` are required base-10 integers. The `--from` version must be at least `1` (the base schema version), and `--to` must be strictly greater than `--from` — because **migrate only upgrades**; a downgrade or a no-op is a grammar error, not something to silently emit.

```
zfa entity migrate Product --from 1 --to 2
# emitted migrateProduct (1 -> 2): lib/migrations/product_migrate.dart
```

Because the emitted library is built with `code_builder` and formatted deterministically, re-running the same command produces byte-identical output — a property the framework relies on everywhere.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L1-L44), [entity_command.dart](lib/src/cli/entity_command.dart#L110-L156)

## `zfa verify` — Gate a Project

`zfa verify` is the executable form of the promise `zfa init` makes: a freshly scaffolded app passes it. It runs three external steps in the target project, in order — `dart pub get`, `dart analyze`, and `dart test` — and stops at the first failure. If any step exits non-zero, `verify` reports which step failed, relays that step's output, prints a fix line, and returns the generic failure code.

A subtle but important detail lives in how `verify` finds the Dart toolchain. When `zfa` is installed as a compiled binary, `Platform.resolvedExecutable` points at `zfa` itself, not at `dart` — so naively spawning the running executable with `pub`/`analyze`/`test` would fail. The command instead resolves the real VM `dart`: the running executable when it is already a VM shape, otherwise `dart` from `FLUTTER_ROOT` or `PATH`, falling back to the bare name. The external runner is injectable, so tests exercise the whole flow without ever invoking a real Dart toolchain.

```
zfa verify                 # verify the project in the current directory
zfa verify -C path/to/app  # verify a project elsewhere
```

If there is no `pubspec.yaml` in the target directory, `verify` returns the usage code with a fix line pointing you back to `zfa init`.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L1-L88), [verify_command.dart](lib/src/cli/verify_command.dart#L90-L115)

## `zfa catalog` — Discover What a Build Can Emit

`zfa catalog` is the agent-discoverability surface. It prints the registry's symbol set — the plugins, the capabilities they provide, and their contract IDs. Without arguments it prints a human-readable listing; with `--json` it emits the machine-readable catalog that an automated agent consumes. Both forms are derived from the **same** underlying catalog object, so the human and machine views can never disagree.

```
zfa catalog          # human-readable: one line per plugin with its provided capabilities
zfa catalog --json   # machine-readable JSON: { plugins, capabilities, contractIds }
```

The JSON form is the deterministic contract that tooling and agents parse; because every list in it is sorted, the output is stable and diffable. This command is the natural first stop when you want to know what the generator is capable of before you invoke a build.

Sources: [catalog_command.dart](lib/src/cli/catalog_command.dart#L1-L40), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L248-L293)

## `zfa proof` — Audit Trust Boundaries, Receipts, and Skew

`zfa proof` is the trust-audit command group. It has three subcommands, and defaults to `check` when invoked with no argument. `zfa proof check` runs the full proof chain (boundary hygiene plus SHA-256 receipts) over the working directory and maps the verdict onto the exit code. `zfa proof boundary` runs only the boundary-hygiene auditor, printing each violation's report line. `zfa proof skew` runs the three-layer skew contract and returns the drift code on a mismatch.

| Subcommand | Runs | Clean exit | Failure exit |
|------------|------|-----------|--------------|
| `check` (default) | Full proof chain | `0` | `1` |
| `boundary` | Boundary hygiene auditor only | `0` | `1` |
| `skew` | Three-layer skew contract | `0` | `3` (drift) |

```
zfa proof            # same as `zfa proof check`
zfa proof boundary   # just the boundary rules
zfa proof skew       # just the layer-skew contract
```

The command is a pure function of its arguments and the tree, which is why it can be exercised end-to-end against temporary directories in tests. The deeper mechanics of what the proof chain verifies are covered in [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence) and [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes).

Sources: [proof_command.dart](lib/src/commands/proof_command.dart#L1-L55)

## `zfa doctor` — One-Shot Health Check

`zfa doctor` is the operator's single health check. It runs the proof chain **and** the three-layer skew contract, prints both reports, and combines them into one verdict. It exits `0` only when everything is clean, `1` on a boundary or receipt failure, and `3` (the repo's drift code) on a layer skew. Crucially, it reuses the **same exit codes the underlying gates use**, so an agent parses one protocol regardless of which command it invoked.

```
zfa doctor                 # health-check the current directory
zfa doctor -C path/to/app  # health-check a project elsewhere
```

Think of `doctor` as the union of `proof check` and `proof skew` with a single combined verdict — the command you reach for when you want one number that tells you whether the tree is trustworthy.

Sources: [doctor_command.dart](lib/src/commands/doctor_command.dart#L1-L40)

## `zfa self-host` — Emit or Verify the Layer 3 Packages

`zfa self-host` is the framework's self-hosting command, and the most specialized of the seven. `zfa self-host emit` deterministically generates the `zuraffa` and `zuraffa_flutter` Layer 3 packages from `zuraffa_core`'s allowlist. `zfa self-host verify` re-emits them and diffs SHA-256 hashes against the target checkouts, exiting with the drift code on any manual change. In other words, `verify` proves the checked-in Layer 3 packages are exactly what the generator would produce — no hand edits.

The command resolves the `zuraffa_core` allowlist barrel automatically from the resolved package configuration, and you can override the target directories and barrel with flags. Both `--flag value` and `--flag=value` forms are accepted; a stray positional argument is rejected as a grammar error rather than being mistaken for a flag.

| Option | Meaning |
|--------|---------|
| `--zuraffa <dir>` | Target directory for the `zuraffa` package |
| `--zuraffa-flutter <dir>` | Target directory for the `zuraffa_flutter` package |
| `--core-barrel <path>` | Override the `zuraffa_core` allowlist barrel |

```
zfa self-host emit                          # regenerate both Layer 3 packages
zfa self-host verify                        # byte-exact diff against the checkouts
zfa self-host emit --zuraffa out/zuraffa    # custom target directories
```

On a drift verdict, `self-host verify` lists every drifted file and prints the fix line: run `zfa self-host emit` to regenerate. The full re-emission and byte-exact diffing model is detailed in [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3).

Sources: [self_host_command.dart](lib/src/commands/self_host_command.dart#L1-L101), [self_host_command.dart](lib/src/commands/self_host_command.dart#L128-L191)

## The Shared Exit-Code Contract

Every command returns an integer that the runner canonicalizes and hands back as the process exit code. This is the connective tissue of the whole surface: because all seven commands speak the same exit protocol, an agent or CI script can parse a single set of verdicts no matter which command it ran. The canonical codes are `0` success, `1` failure (an honest negative verdict), `2` usage (the command could not run as invoked), `3` drift (contract/spec/manifest drift), and `4` conflict (a state conflict such as a non-empty target directory). Every non-zero exit ends with a machine-actionable `--> fix: …` line.

| Code | Name | Meaning |
|------|------|---------|
| `0` | success | the operation ran and everything passed |
| `1` | failure | honest negative verdict (RED, audit failure, runtime) |
| `2` | usage | the operation could not run as invoked |
| `3` | drift | contract, manifest or traceability drift |
| `4` | conflict | state conflict (concurrent ownership, stale evidence) |

The full protocol, including the legacy-code mapping and the anatomy of the `--> fix:` line, is the subject of [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line).

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49), [cli_runner.dart](lib/src/cli/cli_runner.dart#L148-L164)

## Where to Go Next

You now have a complete map of the `zfa` surface. The natural progression from here depends on what you want to do:

- If you want to see the commands in action building a real starter app, follow [Scaffolding and Gating a Starter App End to End](5-scaffolding-and-gating-a-starter-app-end-to-end).
- If you want the exact exit-code semantics and the `--> fix:` line as a machine contract, read [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line).
- If you want to wire the tool into an automated agent, continue to [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server).
- If you are new to the framework as a whole, start from [Overview: What the Layer 2 Generator Does and Why It Exists](1-overview-what-the-layer-2-generator-does-and-why-it-exists) or the hands-on [Quick Start: Installing, Running `zfa`, and Emitting Your First Files](2-quick-start-installing-running-zfa-and-emitting-your-first-files).