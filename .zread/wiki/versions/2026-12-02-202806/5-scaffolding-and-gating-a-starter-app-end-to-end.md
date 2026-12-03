This page is a hands-on, start-to-finish walkthrough of the two commands that bracket a Zuraffa app's first minute of life: `zfa init` writes a compiling starter project, and `zfa verify` proves it compiles and passes its tests. Together they form a closed loop — **scaffold, then gate** — that a beginner can run without understanding the generator's internals. By the end you will have created a real app directory, seen exactly which files appear and why, and watched the gate either pass with exit code `0` or fail with a machine-readable `--> fix:` line. The scope here is deliberately narrow: the *mechanics of scaffolding and gating a starter app*, not the plugin contract or the proof-chain internals that power the wider platform.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L1-L9), [init_command.dart](lib/src/cli/init_command.dart#L1-L7), [verify_command.dart](lib/src/cli/verify_command.dart#L1-L7)

## The End-to-End Flow at a Glance

Before touching a single command, hold the whole loop in your head. `zfa init` is a pure function that turns an app name into a fixed set of starter files; `zfa verify` is a subprocess driver that runs the standard Dart toolchain (`pub get`, `analyze`, `test`) inside the scaffolded directory and collapses the outcome into one exit code. The diagram below traces a happy-path run from an empty temp directory to a green gate, including the safety checks that fire when the operator's invocation is wrong.

```mermaid
flowchart TD
    A([zfa init demo_app]) --> B{valid app name?}
    B -- no --> B1[exit 2 usage<br/>--> fix: use a lowercase name]
    B -- yes --> C{target dir empty?}
    C -- no --> C1[exit 4 conflict<br/>--> fix: choose a new name]
    C -- yes --> D[write pubspec, entrypoint,<br/>analysis_options, proof harness]
    D --> E([cd demo_app])
    E --> F([zfa verify])
    F --> G{has pubspec.yaml?}
    G -- no --> G1[exit 2 usage<br/>--> fix: run zfa init first]
    G -- yes --> H[dart pub get]
    H --> I{dart analyze}
    I -- fails --> Z[exit 1 failure<br/>--> fix: fix the failing step]
    I -- passes --> J{dart test}
    J -- fails --> Z
    J -- passes --> K([exit 0 success<br/>verify passed])
```

The critical design decision is that `init` and `verify` never share state — the only contract between them is the **scaffold's file layout** on disk. `init` promises a layout that `verify` can gate, and `verify` promises to run the same three toolchain steps for any project that has a `pubspec.yaml`. This is why the acceptance test can chain them: it runs the real `initCommand`, then the real `verifyCommand`, with no fake in between.

Sources: [scaffold_verify_test.dart](test/cli/scaffold_verify_test.dart#L17-L73), [verify_command.dart](lib/src/cli/verify_command.dart#L56-L88)

## Step 1 — Scaffold the App with `zfa init`

The `init` subcommand takes exactly one positional argument (the app name) and an optional `--with-flutter` flag. It parses flags first, then validates the name, then checks the target directory, and only then writes files — so a bad invocation never leaves a half-written project behind. The command is registered in the executable alongside the other subcommands, which is what makes `zfa init` dispatchable at all.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L17-L54), [zfa.dart](bin/zfa.dart#L20-L30)

### What the scaffold writes

`scaffoldFiles` is the single source of truth for the starter layout. It always emits four files, and swaps the entrypoint depending on whether the app targets Flutter. The table below is the complete manifest a beginner should expect after a successful `init`.

| File | Pure-Dart app | Flutter app (`--with-flutter`) | Purpose |
|------|---------------|-------------------------------|---------|
| `pubspec.yaml` | ✅ | ✅ (adds `sdk: flutter`) | Declares the package, the `zuraffa_core` git dependency, and `test`/`lints` dev deps |
| `analysis_options.yaml` | ✅ | ✅ | `include: package:lints/recommended.yaml` so `dart analyze` is strict |
| `.gitignore` | ✅ | ✅ | Ignores `.dart_tool/`, `build/`, `*.lock` |
| `bin/main.dart` | ✅ | — | Pure-Dart entrypoint that wires a `ZfaContext` and runs one `Result`-returning call |
| `lib/main.dart` | — | ✅ | Flutter `runApp` widget entrypoint |
| `test/proof_harness_test.dart` | ✅ | ✅ | The `ZfaProofHarness` test that proves kernel wiring on the first `dart test` |

Every template is a **pure function of its inputs**: the same app name and flag always produce byte-identical files, with no timestamps or absolute paths. That determinism is not incidental — it is the generator's rule 3, and the scaffold honors it even though these are project files rather than emitted Dart parts.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L106-L125), [scaffold.dart](lib/src/cli/scaffold.dart#L127-L168), [scaffold_test.dart](test/cli/scaffold_test.dart#L74-L83)

### The project structure you get

A pure-Dart scaffold lands on disk in this shape. The Flutter variant replaces `bin/main.dart` with `lib/main.dart` and adds the Flutter SDK to the pubspec, but the surrounding files are identical.

```
demo_app/
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
├── bin/
│   └── main.dart
└── test/
    └── proof_harness_test.dart
```

The generated `bin/main.dart` is intentionally minimal but real: it constructs a `ZfaContext.root()`, awaits a `Result<String, AppFailure>`, and folds it to either a printed message or a printed failure. This is the smallest program that still exercises the kernel's `Result` and `AppFailure` types, which is exactly what the proof harness then asserts on.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L170-L190), [init_command_test.dart](test/cli/init_command_test.dart#L33-L65)

### Name validation and the never-clobber rule

Two guards protect the operator before any file is written. First, `isValidAppName` enforces the `pub` package-name rule — lowercase, starts with a letter or underscore, only `[a-z0-9_]`, and not a Dart reserved word — so `Demo`, `2app`, `my-app` and `class` are all rejected with exit `2`. Second, if the target directory already exists **and is non-empty**, `init` refuses with exit `4` (conflict) rather than overwriting; an existing empty directory is fine. The reserved-word list is a fixed set, so validation is a pure lookup with no environment dependence.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L22-L104), [init_command.dart](lib/src/cli/init_command.dart#L56-L78), [init_command_test.dart](test/cli/init_command_test.dart#L99-L124)

## Step 2 — Gate the App with `zfa verify`

`verify` is the executable form of the promise `init` makes. It locates the project root (from `-C <dir>` or the current directory), confirms a `pubspec.yaml` exists, then runs three external commands in order — `dart pub get`, `dart analyze`, `dart test` — stopping at the first non-zero exit. The command runner is injectable (`VerifyRunner`), which is how the unit tests exercise the grammar without invoking the real Dart toolchain, while the end-to-end test drives the real one.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L17-L54), [verify_command_test.dart](test/cli/verify_command_test.dart#L49-L60)

### The three gate steps

Each step is a `dart` subcommand run in the project directory. The loop prints the step it is about to run, executes it, and on failure dumps the step's stdout/stderr followed by a `--> fix:` line before returning exit `1`. On success it prints `verify passed` and returns `0`.

| Order | Command | What a failure means | Exit on failure |
|-------|---------|----------------------|-----------------|
| 1 | `dart pub get` | Dependencies (including `zuraffa_core`) could not resolve | `1` failure |
| 2 | `dart analyze` | The scaffolded code has a lint or type error | `1` failure |
| 3 | `dart test` | The `ZfaProofHarness` (or any test) failed | `1` failure |

A subtle but important detail is `resolveDartExecutable`. When `zfa` is installed as a compiled binary, `Platform.resolvedExecutable` points at `zfa`, not `dart` — spawning `zfa pub get` would fail. The resolver therefore returns the running executable only when it is already a VM shape (`dart*`, `flutter_tester`), otherwise it hunts for `dart` under `FLUTTER_ROOT`, falling back to the bare `dart` on PATH.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L56-L88), [verify_command.dart](lib/src/cli/verify_command.dart#L90-L124), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L23-L31)

### Before and after: what the gate sees

The gate's behavior is fully determined by the directory it is pointed at. The table below contrasts the two boundary states a beginner will actually hit.

| Situation | `zfa verify` output | Exit code |
|-----------|--------------------|-----------|
| Empty directory, no `pubspec.yaml` | `no pubspec.yaml in "…"` + `--> fix: run zfa init <app>` | `2` usage |
| Scaffolded app, all steps pass | `verify <app>` … `verify passed` | `0` success |
| Scaffolded app, a step fails | the failing step's output + `--> fix: fix the failing step above` | `1` failure |

This is why the workflow is a loop and not a single command: `verify` is intentionally dumb about *how* the project was created — it only knows whether the toolchain is green. That keeps the gate honest and reusable across pure-Dart and Flutter scaffolds alike.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L43-L54), [verify_command_test.dart](test/cli/verify_command_test.dart#L37-L47)

## The Proof Harness: Your First Test

Every scaffold ships `test/proof_harness_test.dart`, and it is the reason `dart test` (step 3 of the gate) has something meaningful to run on a brand-new app. The harness contains two assertions: a `Result<int, AppFailure>.success(42)` folds to its value, and an `AppFailure.network(...)` is constructible with its message intact. These are deliberately tiny — they prove the kernel's core types are wired and reachable, not that the app does anything useful yet. Because the harness is part of the deterministic scaffold, the same file appears in every app, which is what lets the end-to-end acceptance test assert `verify passed` with confidence.

Sources: [scaffold.dart](lib/src/cli/scaffold.dart#L212-L233), [init_command_test.dart](test/cli/init_command_test.dart#L53-L57)

## Exit Codes: How the Gate Reports Verdicts

Exit codes are the API an agent (or a CI step) parses — not the prose. Every non-zero exit ends with a machine-actionable `--> fix:` line, and the codes are ratified constants rather than ad-hoc numbers. The scaffold and gate use three of the five codes directly: `2` for a bad invocation, `4` for a clobber conflict, and `1` for an honest gate failure; `0` is success. Understanding this table is enough to script against either command.

| Code | Name | Meaning in the scaffold/gate loop | Emitted by |
|------|------|-----------------------------------|------------|
| `0` | success | The operation ran and passed (`verify passed`) | `init`, `verify` |
| `1` | failure | A gate step failed (analyze/test) | `verify` |
| `2` | usage | Bad name, missing app name, no `pubspec.yaml` | `init`, `verify` |
| `3` | drift | Contract/manifest drift (not used by these two) | other commands |
| `4` | conflict | Target directory exists and is non-empty | `init` |

The `CliRunner` is the single funnel that guarantees this contract: it canonicalizes legacy codes, catches usage exceptions, and appends the `--> fix:` line for any uncaught error, so a subcommand cannot invent its own exit behavior. That is why `init` and `verify` can each `return ExitProtocol.<code>` and trust the runner to render it consistently.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L48), [cli_runner.dart](lib/src/cli/cli_runner.dart#L110-L164), [exit_protocol_test.dart](test/cli/exit_protocol_test.dart#L4-L38)

## Troubleshooting the Loop

When the loop stalls, the exit code plus the `--> fix:` line tell you which of the guards fired. Use this table to map a symptom to its cause and the exact remedy the tool is already suggesting.

| Symptom | Exit | Root cause | Fix |
|---------|------|-----------|-----|
| `invalid app name "Demo"` | `2` | Uppercase or illegal character in the name | Use a lowercase `pub` name (`demo_app`) |
| `target directory "x" already exists and is not empty` | `4` | Refusing to clobber existing work | Choose a new name or empty the directory |
| `no pubspec.yaml in "…"` | `2` | `verify` run outside a project | `cd` into the app, or pass `-C <project>` |
| `` `dart analyze` failed `` | `1` | A lint/type error in scaffolded code | Fix the reported line and re-run `zfa verify` |
| `verify passed` | `0` | Everything is green | Proceed to `zfa entity` / development |

If `verify` cannot find `dart` at all, the resolver has fallen through to the bare `dart` on PATH — ensure the Dart SDK (or `FLUTTER_ROOT`) is on your PATH, since the gate shells out to the real toolchain rather than embedding one.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L56-L78), [verify_command.dart](lib/src/cli/verify_command.dart#L43-L54), [verify_command.dart](lib/src/cli/verify_command.dart#L90-L115)

## Where to Go Next

You now understand the full scaffold-and-gate loop: `init` writes a deterministic starter layout, `verify` drives `pub get` → `analyze` → `test`, and the exit protocol turns the result into a parseable verdict. From here, follow the catalog in this order to build on that foundation. Read [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line) to script against the verdicts you just saw. Then move to [The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host) to see where `init` and `verify` sit among the other subcommands. Finally, [Quick Start: Installing, Running `zfa`, and Emitting Your First Files](2-quick-start-installing-running-zfa-and-emitting-your-first-files) will take you from this starter app to emitting your first generated parts.