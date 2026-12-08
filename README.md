# zuraffa_codegen

The hand-written generator of the Zuraffa v8 framework — reads
[`zuraffa_core`](https://pub.dev/packages/zuraffa_core) descriptor types and
emits **100% [`code_builder`](https://pub.dev/packages/code_builder) output**
for `zuraffa`, `zuraffa_flutter` and every plugin. Dev-time-only dependency;
zero `StringBuffer`.

Part of the Zuraffa v8 three-layer split (Layer 2). Architecture and hard
constraints: [arrrrny/zuraffa#2259](https://github.com/arrrrny/zuraffa/issues/2259).

| | |
|---|---|
| **Pub** | [pub.dev/packages/zuraffa_codegen](https://pub.dev/packages/zuraffa_codegen) |
| **Repo** | [github.com/arrrrny/zuraffa_codegen](https://github.com/arrrrny/zuraffa_codegen) |
| **Issues** | [github.com/arrrrny/zuraffa_codegen/issues](https://github.com/arrrrny/zuraffa_codegen/issues) |
| **Line** | `8.0.0-dev.N` (prerelease-first, version-locked with `zuraffa_core` & `zuraffa`) |

## Install

```yaml
# dev_dependencies — the generator never ships in a runtime import graph
dev_dependencies:
  zuraffa_codegen: ^8.0.0-dev.2
```

### Install the `zfa` CLI

`zuraffa_codegen` is the **sole owner** of the `zfa` executable. It publishes
two aliases — `zfa` and the unambiguous `zfa_codegen` — so a global activation
installs a working CLI:

```bash
dart pub global activate zuraffa_codegen
zfa --version            # zuraffa_codegen <version> + bound zuraffa_core/zorphy
zfa_codegen --version    # the unambiguous alias
```

**Coexistence with a retired `zuraffa` v7.** A v7 `zuraffa` install also owns a
`zfa` shim, and whichever directory comes first on `PATH` wins — silently. If
`zfa` still runs v7 after activating v8, either deactivate the old generator or
put the pub cache first:

```bash
dart pub global deactivate zuraffa        # v7 must drop its executables: entry
# or: export PATH="$HOME/.pub-cache/bin:$PATH"
zfa doctor --strict                        # warns + exits 3 on a PATH shadow
```

Every activation writes its executables into the one shared `~/.pub-cache/bin`,
so activating any other package that ships `zfa` silently swaps the tool you
run. `zfa --version` names that swap instead of reporting a version that
disagrees with `dart pub global list`: the version block stays on stdout and
stderr carries the `warn:` line naming the package that owns it, plus a fix line
derived from what the shadow actually is — a pub-installed shim is cleared with
`dart pub global deactivate <owner>`, while a compiled binary pub never wrote
(`~/.local/bin/zfa`) has to be removed, `chmod -x`-ed or aliased away. A
compiled binary carries no owner header, so the probe asks it `--version` —
either way a mismatch explains itself, and a stale activation of *this* package
is reported as a build skew rather than staying silent.

## Usage

The `zfa` CLI is the entrypoint. Every command exits `0` on success and a
non-zero code on failure (`1` failure, `2` usage, `3` drift, `4` conflict).

A runnable tour of the public API lives in
[`example/`](example/bin/zuraffa_codegen_example.dart) — it builds the same
catalog `zfa catalog --json` prints and checks every invariant it documents.

```bash
# Scaffold a starter app (add --with-flutter for the companion package)
dart run zuraffa_codegen:zfa init my_app

# List every symbol a build can emit (machine-readable with --json)
dart run zuraffa_codegen:zfa catalog --json

# Audit trust boundaries, receipts and three-layer skew
dart run zuraffa_codegen:zfa proof check

# Gate a project: dart pub get + analyze + test
dart run zuraffa_codegen:zfa verify

# Emit (or verify) the Layer 3 zuraffa + zuraffa_flutter packages
dart run zuraffa_codegen:zfa self-host
```

### Commands

| Command | What it does |
|---|---|
| `catalog` | List the symbols a build can emit (`--json` for machine output). |
| `doctor` | Run the proof chain + three-layer skew health check. |
| `entity migrate <E> --from <n> --to <m>` | Emit a wire migration for an entity. |
| `init <app> [--with-flutter]` | Scaffold a compiling, `zfa verify`-clean starter app. |
| `proof check\|boundary\|skew` | Audit trust boundaries, receipts and layer skew. |
| `self-host` | Emit or verify the Layer 3 `zuraffa` + `zuraffa_flutter` packages. |
| `verify` | Gate a project: `dart pub get` + `analyze` + `test`. |

## How it fits the three-layer split

```text
Layer 0  zorphy + zorphy_annotation        (wire archetypes, hosted ^3.0.2)
            ▲
Layer 1  zuraffa_core                       (hand-written runtime kernel, hosted ^8.0.0-dev.N)
            ▲
Layer 2  zuraffa_codegen  ◀── THIS PACKAGE  (reads core descriptors, emits code_builder)
            ▲
Layer 3  zuraffa & zuraffa_flutter          (100% emitted, zero hand-written lib/)
```

The generator resolves types through the analyzer **from `zuraffa_core`'s public
API** — never regex-over-source, never re-declaring a kernel type. Output is
deterministic (same input → byte-identical bytes) and colocated as
`<library>.zfa.dart` parts beside the input.

## Release

Releases are cut on the `8.0.0-dev.N` line, version-locked across `zuraffa_core`,
`zuraffa_codegen` and `zuraffa` (the three-layer version-sync gate in
`scripts/check_three_layer_version_sync.sh` enforces parity). A release is proven
only by a clean-checkout CI run (`.github/workflows/release.yml`), never by a
maintainer's machine. See [AGENTS.md](AGENTS.md) for the contributor contract.