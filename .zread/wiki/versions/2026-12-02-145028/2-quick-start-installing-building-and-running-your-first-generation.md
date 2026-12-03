This page takes you from a clean checkout to a running `zfa` command and your first generated output. It is deliberately narrow: it covers only what you need to **install**, **build**, and **run a first generation** — the *why* behind the architecture lives in [Overview: What zuraffa_codegen Is and Why It Matters](1-overview-what-zuraffa_codegen-is-and-why-it-matters), and the full command grammar lives in [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface). By the end you will have scaffolded a starter app, gated it with `zfa verify`, and emitted a real code_builder library with `zfa entity migrate`.

## What You Need Before You Start

`zuraffa_codegen` is a **pure-Dart, dev-time-only** generator. There is no Flutter SDK requirement to build the tool itself, and no code-generation runtime is shipped to consumers — the package reads `zuraffa_core` descriptor types and emits `code_builder` output for the whole Zuraffa v8 stack. The single hard prerequisite is a Dart SDK on the `^3.11.0` line or newer, which is the constraint declared in the package manifest. The continuous-integration pipeline pins a concrete newer SDK (`3.13.3`) so that a local run and CI resolve identically, which is the version we recommend you match.

| Requirement | Constraint | Where it is declared |
|---|---|---|
| Dart SDK | `^3.11.0` (CI pins `3.13.3`) | pubspec environment block |
| Package version | `8.0.0-dev.2` (prerelease line) | pubspec `version` |
| Kernel input | `zuraffa_core: ^8.0.0-dev.2` | pubspec `dependencies` |
| Emission library | `code_builder: ^4.12.0` | pubspec `dependencies` |

Sources: [pubspec.yaml](pubspec.yaml#L1-L22), [ci.yaml](.github/workflows/ci.yaml#L9-L34)

## The Three Ways to Run `zfa`

The `zfa` entrypoint is a thin `main` that wires seven subcommands into a `CliRunner` and maps the result onto the process exit code. Because it is a normal Dart entrypoint, you can run it three ways: directly from source through the VM, compiled ahead-of-time into a single executable, or installed globally. The compiled form is the *sanctioned* one — the generator enforces a **no-JIT policy** for child processes, so a source entrypoint must be AOT-compiled once and cached under `.dart_tool/zfa_cli_bin/` before it can be spawned as a subprocess.

```mermaid
flowchart TD
    A[Clean checkout] --> B[ dart pub get ]
    B --> C{How to run zfa?}
    C -->|From source| D[ dart run bin/zfa.dart command ]
    C -->|Compiled once| E[ dart compile exe bin/zfa.dart -o zfa ]
    C -->|Global install| F[ dart pub global activate ]
    E --> G[ ./zfa command ]
    F --> H[ zfa command ]
    D --> I[ zfa help lists 7 commands ]
    G --> I
    H --> I
```

The seven registered commands are `catalog`, `self-host`, `entity`, `init`, `verify`, `proof`, and `doctor`, and running `zfa help` (or `zfa` with no arguments) prints them alongside the exit-code table. The runner also performs a **staleness probe** before any command dispatches: if you are running a compiled binary whose recorded build commit differs from the current checkout's `HEAD`, you get exactly one advisory warning line telling you to rebuild.

Sources: [zfa.dart](bin/zfa.dart#L20-L30), [cli_runner.dart](lib/src/cli/cli_runner.dart#L114-L185), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L1-L40), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L1-L13)

## Step 1 — Resolve Dependencies

From the repository root, resolve the package graph once. The generator's own dependency on `zuraffa_core` and the `zorphy` toolchain is a normal hosted/prerelease resolution, so a plain `pub get` is enough for local work; CI adds `--enforce-lockfile` so a clean checkout and a local run never diverge on the resolved commit.

```bash
cd zuraffa_codegen
dart pub get
```

Sources: [ci.yaml](.github/workflows/ci.yaml#L29-L34), [pubspec.yaml](pubspec.yaml#L8-L29)

## Step 2 — Build the CLI (Compiled, Recommended)

To produce a standalone executable you can invoke as `./zfa`, compile the entrypoint ahead of time. This is the same artifact the no-JIT policy expects, and it is what the staleness probe compares against the checkout.

```bash
dart compile exe bin/zfa.dart -o .dart_tool/zfa_cli_bin/zfa_exe
```

If you are in a degraded environment that genuinely cannot run `dart compile exe`, set `ZFA_ALLOW_JIT=1` to downgrade a source entrypoint to a VM spawn — the tool prints one warning line and continues. This escape hatch is read per call and is off by default, so a normal build never silently falls back to JIT.

Sources: [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L23-L40), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L101-L154)

## Step 3 — Confirm the Command Surface

Run `zfa help` to confirm the build. The help text lists every command with its one-line usage and prints the ratified exit-code table verbatim, so this single command doubles as your reference card.

```bash
./zfa help          # compiled
# or
dart run bin/zfa.dart help   # from source
```

| Command | Purpose | First-generation relevance |
|---|---|---|
| `init <app> [--with-flutter]` | Scaffold a compiling starter app | **Your first generation** |
| `verify [-C <project>]` | Gate a project: `pub get` + `analyze` + `test` | Proves the scaffold is clean |
| `entity migrate <E> --from <n> --to <m>` | Emit an upcaster chain via code_builder | A real emitted library |
| `catalog [--json]` | List the symbols a build can emit | See what is generable |
| `doctor [-C <project>]` | Proof chain + three-layer skew health check | Repo-level health |
| `proof` / `self-host` | Receipt verification / byte-determinism | Assurance gates |

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L171-L185), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L73)

## Step 4 — Run Your First Generation

The fastest path to generated output is `zfa init`, which scaffolds a **compiling, `zfa verify`-clean** starter app plus a `ZfaProofHarness` test into a fresh directory. The command is deliberately non-destructive: a populated target directory is treated as a conflict (exit `4`), never a reason to overwrite your work. The app name must be a valid lowercase Dart package name, and `--with-flutter` swaps the pure-Dart `bin/main.dart` entrypoint for a Flutter `lib/main.dart` widget app.

```mermaid
flowchart LR
    A[ zfa init my_app ] --> B{name valid?}
    B -->|no| C[exit 2 usage + fix line]
    B -->|yes| D{target empty?}
    D -->|no| E[exit 4 conflict]
    D -->|yes| F[write pubspec, analysis_options, .gitignore, main, proof test]
    F --> G[ cd my_app and dart pub get and zfa verify ]
    G --> H[exit 0 verify passed]
```

```bash
./zfa init my_app
cd my_app
dart pub get
../.dart_tool/zfa_cli_bin/zfa_exe verify   # or: zfa verify
```

The scaffold writes five files whose templates are pure functions of the app name — same input yields byte-identical output, and no `StringBuffer` is used to build any Zuraffa code. The generated project tree looks like this:

```
my_app/
├── pubspec.yaml              # name, sdk ^3.11.0, zuraffa_core git dep
├── analysis_options.yaml     # include: package:lints/recommended.yaml
├── .gitignore                # .dart_tool/, build/, *.lock
├── bin/main.dart             # ZfaContext.root() + a Result-returning call
└── test/proof_harness_test.dart   # ZfaProofHarness: Result + AppFailure
```

Sources: [init_command.dart](lib/src/cli/init_command.dart#L24-L95), [scaffold.dart](lib/src/cli/scaffold.dart#L106-L190), [scaffold.dart](lib/src/cli/scaffold.dart#L212-L233)

## Step 5 — Gate the Result with `zfa verify`

`zfa verify` is the executable form of the promise `zfa init` makes: it runs `dart pub get`, `dart analyze`, and `dart test` in the target project, in that order, and stops at the first failing step. It resolves the real `dart` executable carefully — when `zfa` is a compiled binary, `Platform.resolvedExecutable` points at `zfa`, not `dart`, so the command resolves the VM's `dart` from `FLUTTER_ROOT` or `PATH` instead. A clean run prints `verify passed` and exits `0`.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L34-L115)

## A Second Generation — Emitting a Real Library

`zfa init` scaffolds project files; `zfa entity migrate` is where you see the generator's core competency — emitting a deterministic Dart library through `code_builder`. It parses the entity name and version bounds, validates that `--to` is strictly greater than `--from` (migrations only upgrade), builds the upcaster library, and writes it to `lib/migrations/<entity>_migrate.dart` under the working directory.

```bash
./zfa entity migrate Product --from 1 --to 2
# emitted migrateProduct (1 -> 2): lib/migrations/product_migrate.dart
```

| Flag / argument | Rule | On violation |
|---|---|---|
| `<Entity>` | PascalCase Dart type name | exit `2` usage |
| `--from <n>` | integer `>= 1` (base schema version) | exit `2` usage |
| `--to <m>` | integer strictly `> --from` | exit `2` usage |

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L46-L156)

## Reading Exit Codes and Fixing Failures

Every non-zero exit is an API: agents parse the code, not the prose, and every failure ends with a machine-actionable `--> fix:` line. Learn these five codes and you can diagnose any `zfa` run without reading a stack trace.

| Code | Name | Meaning | Typical first-generation cause |
|---|---|---|---|
| `0` | success | the operation ran and passed | `verify passed` |
| `1` | failure | honest negative verdict (RED, audit, runtime) | a `dart analyze`/`test` step failed |
| `2` | usage | the operation could not run as invoked | bad app name, missing `--from`/`--to` |
| `3` | drift | contract, manifest or traceability drift | three-layer skew in `doctor` |
| `4` | conflict | state conflict (concurrent ownership, stale evidence) | `init` into a non-empty directory |

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49)

| Symptom | Likely cause | Fix |
|---|---|---|
| `⚠️ installed zfa … is older than this checkout` | compiled binary predates `HEAD` | rebuild with `dart compile exe` |
| `refusing to spawn the zfa CLI in JIT mode` | source entrypoint spawned as a child | compile first, or set `ZFA_ALLOW_JIT=1` |
| `target directory "…" already exists and is not empty` | `init` conflict guard | choose a new name or empty the directory |
| `no pubspec.yaml in "…"` from `verify` | run outside a project | `zfa init <app>` first, or pass `-C <project>` |

Sources: [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L71-L78), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L109-L117), [init_command.dart](lib/src/cli/init_command.dart#L71-L78), [verify_command.dart](lib/src/cli/verify_command.dart#L44-L54)

## Where to Go Next

You now have a working `zfa`, a scaffolded app that passes `verify`, and a first emitted library. Continue in this order to build depth: learn the complete command grammar and the `-C` working-directory override in [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface); understand how the packages you just ran fit together in [Repository Map: How the Codebase Is Organized](3-repository-map-how-the-codebase-is-organized); see the full plugin set your build can emit with the catalog in [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities); and run the broader quality gates locally in [Running the Test Suite and the Quality Gates Locally](5-running-the-test-suite-and-the-quality-gates-locally).