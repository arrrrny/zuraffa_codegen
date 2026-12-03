This page takes you from a clean machine to a compiling, gated Zuraffa v8 starter app in a handful of commands. It covers the three things a first-time operator needs: **installing** the `zfa` executable, **running** it (the global `-C` flag, `help`, and how exit codes behave), and **emitting your first files** with `zfa init`, `zfa verify`, and `zfa entity migrate`. The scope stops at "your first green gate" — the deeper command surface, the exit-code protocol as an API, and the full scaffolding walkthrough live on their own pages linked at the end.

Sources: [zfa.dart](bin/zfa.dart#L1-L30), [pubspec.yaml](pubspec.yaml#L1-L6)

## What You Need Before You Start

`zfa` is the command-line face of **`zuraffa_codegen`**, the hand-written Layer 2 generator of the Zuraffa v8 framework. It is a **dev-time-only** tool: you run it while building an app, and it never ships inside your app's runtime. The package is published on the prerelease line `8.0.0-dev.2` and requires the **Dart SDK `^3.11.0`** or newer, so the only hard prerequisite is a working Dart (or Flutter) toolchain on your `PATH`.

The generator's whole job is to read `zuraffa_core` descriptor types and emit 100% `package:code_builder` output for `zuraffa`, `zuraffa_flutter`, and every plugin — deterministically, with zero `StringBuffer`. You do not need to understand that machinery to run your first command; you only need the executable and a project to point it at.

Sources: [pubspec.yaml](pubspec.yaml#L1-L6), [README.md](README.md#L1-L6), [AGENTS.md](AGENTS.md#L5-L6)

## Installing the `zfa` Executable

The canonical install is a pub global activation, which exposes the `bin/zfa.dart` entrypoint as the `zfa` command on your shell:

```bash
dart pub global activate zuraffa_codegen
```

Because the package pins `zuraffa_core: ^8.0.0-dev.2` (a hosted constraint, not a git source), activation resolves cleanly from pub.dev. Once activated, `zfa` is on your `PATH` and you can invoke any subcommand directly.

| Install concern | What happens | What to do |
|-----------------|--------------|------------|
| Dart SDK too old | The `^3.11.0` constraint fails to resolve | Upgrade the Dart/Flutter SDK |
| Compiled binary is stale | A one-line `⚠️ installed zfa … is older than this checkout — rebuild the binary` warning prints before any command | Rebuild/re-activate the binary |
| Running from source | A source run has no install marker, so the staleness probe stays silent | Nothing — expected |

The staleness probe is deliberately quiet on unknowable input: a source/VM run, a missing `zfa.build_commit` marker, or a directory outside a worktree all suppress the warning, so a first run never nags you with a false positive. The warning is advisory and never blocks the command.

Sources: [pubspec.yaml](pubspec.yaml#L8-L14), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L1-L13), [binary_staleness.dart](lib/src/cli/binary_staleness.dart#L71-L78)

## Your First Command: `zfa help`

With the executable installed, run `zfa help` (or `zfa` with no arguments, or `zfa --help`). The runner prints the command list and the exit-code table, then returns success. This is the fastest way to confirm the install worked and to see the surface at a glance.

```text
zfa — the Zuraffa v8 code generator

Usage: zfa <command> [args]

Commands:
  catalog    list the symbols a build can emit (--json for machine output)
  doctor     run the proof chain + three-layer skew health check
  entity     entity subcommands: migrate <Entity> --from <n> --to <m>
  init       scaffold a starter app: init <app> [--with-flutter]
  ...
```

Every subcommand shares one global flag, **`-C <dir>`**, which runs the command as if it were invoked from `<dir>`. It is parsed by the runner before any command dispatches, so `zfa init my_app -C /tmp/work` scaffolds into `/tmp/work/my_app`. A `-C` with no directory after it is a grammar error, not something a subcommand has to handle.

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L110-L164), [cli_runner.dart](lib/src/cli/cli_runner.dart#L89-L108)

## Emitting Your First Files with `zfa init`

The single most useful first command is **`zfa init <app>`**, which scaffolds a compiling, `zfa verify`-clean starter app plus a `ZfaProofHarness` test into a fresh directory. Pass **`--with-flutter`** to target Flutter (a `runApp` widget entrypoint and the `flutter` SDK dependency) instead of a pure-Dart app.

```mermaid
flowchart TD
    A[Install Dart SDK 3.11+] --> B[Activate zuraffa_codegen]
    B --> C[zfa help]
    C --> D["zfa init my_app"]
    D --> E["cd my_app && dart pub get"]
    E --> F[zfa verify]
    F -->|exit 0| G[Green: app gated]
    F -->|non-zero| H[Read the --&gt; fix: line]
    D -.optional.-> I["zfa entity migrate Product --from 1 --to 2"]
```

The command never clobbers your work: if the target directory already exists and is non-empty, `init` reports a **conflict** and leaves the directory untouched. It also validates the app name against the pub package-name rule (lowercase, digits and underscores, not a Dart reserved word), so `zfa init class` is rejected before a single file is written.

For a pure-Dart app, `zfa init my_app` writes this layout:

```text
my_app/
├── pubspec.yaml              # name: my_app, zuraffa_core dependency
├── analysis_options.yaml     # include: package:lints/recommended.yaml
├── .gitignore                # .dart_tool/, build/, *.lock
├── bin/
│   └── main.dart             # ZfaContext.root() + one Result-returning call
└── test/
    └── proof_harness_test.dart   # ZfaProofHarness: Result + AppFailure
```

The Flutter variant swaps `bin/main.dart` for `lib/main.dart` (a `StatelessWidget` calling `runApp`) and adds `sdk: flutter` to the pubspec; every other file is identical. On success the command echoes each created path and prints the exact next step: `next: cd my_app && dart pub get && zfa verify`.

Sources: [init_command.dart](lib/src/cli/init_command.dart#L24-L95), [scaffold.dart](lib/src/cli/scaffold.dart#L106-L125), [scaffold.dart](lib/src/cli/scaffold.dart#L212-L233)

## Gating the App with `zfa verify`

After scaffolding, `cd my_app` and run **`zfa verify`**. This is the gate `zfa init` promises your app passes: it runs `dart pub get`, then `dart analyze`, then `dart test` inside the project, stopping at the first failing step and mapping the result onto the exit protocol. A clean run prints `verify passed` and exits `0`.

`verify` needs a `pubspec.yaml` in the effective working directory; if there is none, it exits with a usage error and a fix line pointing you back to `zfa init <app>` or `-C <project>`. The command resolves the real `dart` executable carefully — when `zfa` is a compiled binary, it uses the VM's `dart` (from `FLUTTER_ROOT` or `PATH`) rather than re-invoking itself, so the toolchain steps actually run.

Sources: [verify_command.dart](lib/src/cli/verify_command.dart#L34-L88), [verify_command.dart](lib/src/cli/verify_command.dart#L97-L115)

## Emitting a Real Code File with `zfa entity migrate`

To see the generator emit an actual Dart library (not just scaffold project files), run the `entity migrate` subcommand. Given a versioned entity and a `--from`/`--to` range, it emits the upcaster chain a generated entity's migration wire returns by name:

```bash
zfa entity migrate Product --from 1 --to 2
# emitted migrateProduct (1 -> 2): lib/migrations/product_migrate.dart
```

The file lands at `lib/migrations/<entity>_migrate.dart` (the entity name is converted to a `snake_case` stem), and its contents are 100% `code_builder` output — a `migrate<Entity>` runner plus one `_<entity>V<n>ToV<n+1>` step per hop, each copying the wire map before stamping the next `schemaVersion` so a persisted payload is never mutated. The grammar is strict: `--from` must be `>= 1`, `--to` must be greater than `--from` (migrations only upgrade), and the entity name must be a clean PascalCase type name.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L46-L156), [upcaster_emitter.dart](lib/src/plugins/migrate/upcaster_emitter.dart#L26-L120), [naming.dart](lib/src/core/builder/shared/naming.dart#L15-L25)

## Reading the Result: Exit Codes and Fix Lines

Every `zfa` command returns a small, stable exit code, and every non-zero exit ends with a machine-actionable `--> fix: …` line. As a beginner you only need to read that last line to know what to do next; the codes themselves are the API that agents and CI parse.

| Code | Name | What it means | Typical first move |
|------|------|---------------|--------------------|
| `0` | success | The operation ran and passed | Continue |
| `1` | failure | Honest negative verdict (a `verify` step failed, audit failure) | Fix the failing step, re-run |
| `2` | usage | The command could not run as invoked (bad flag, missing arg) | Read the `--> fix:` line |
| `3` | drift | Contract, manifest, or traceability drift | Reconcile the drifted artifact |
| `4` | conflict | State conflict (e.g. `init` into a non-empty dir) | Choose a new name or empty the dir |

The full protocol, including the legacy `64` → `2` mapping, is documented on the exit-codes page. For now, treat the `--> fix:` line as your always-present instruction.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49), [cli_runner.dart](lib/src/cli/cli_runner.dart#L135-L163)

## Quick Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `unknown command "…"` (exit 2) | Typo or command not registered | Run `zfa help` to list commands |
| `invalid app name "…"` (exit 2) | Uppercase, leading digit, or reserved word | Use a lowercase pub package name |
| `target directory "…" already exists and is not empty` (exit 4) | `init` refuses to clobber | Pick a new name or empty the dir |
| `no pubspec.yaml in "…"` (exit 2) | `verify` run outside a project | `cd` into the app or pass `-C <project>` |
| `⚠️ installed zfa … is older than this checkout` | Stale compiled binary | Rebuild the binary |
| `missing value after --from` (exit 2) | `entity migrate` grammar | Pass `--from <n> --to <m>` |

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L135-L141), [init_command.dart](lib/src/cli/init_command.dart#L56-L78), [verify_command.dart](lib/src/cli/verify_command.dart#L44-L54), [entity_command.dart](lib/src/cli/entity_command.dart#L51-L72)

## Where to Go Next

You have installed `zfa`, scaffolded an app, gated it green, and emitted a real migration file. The natural reading progression from here is:

- **[The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host)** — a complete tour of every subcommand, including `catalog --json` and `doctor`.
- **[Scaffolding and Gating a Starter App End to End](5-scaffolding-and-gating-a-starter-app-end-to-end)** — the full `init` → `pub get` → `verify` walkthrough with the compiles-clean gate.
- **[Exit Codes as an API: The Protocol and the `--> fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line)** — the exit protocol in depth, for scripts and agents.
- **[Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types)** — where the entities you migrate actually come from.

For the architectural context behind these commands, continue to **[The Three-Layer Architecture and Its Non-Negotiable Constraints](3-the-three-layer-architecture-and-its-non-negotiable-constraints)**.