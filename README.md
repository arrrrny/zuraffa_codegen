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

That transcript is illustrative: it activates the package globally, so no CI job
runs it. The `--version` contract it shows is pinned by
`test/cli/version_command_test.dart`.

**Coexistence with a retired `zuraffa` v7.** A v7 `zuraffa` install also owns a
`zfa` shim, and whichever directory comes first on `PATH` wins — silently. If
`zfa` still runs v7 after activating v8, either deactivate the old generator or
put the pub cache first:

```bash
dart pub global deactivate zuraffa        # v7 must drop its executables: entry
# or: export PATH="$HOME/.pub-cache/bin:$PATH"
zfa doctor --strict                        # warns + exits 3 on a PATH shadow
```

Illustrative as well: it deactivates a global package and rewrites `PATH` —
host state no CI job may touch. The shadow detection it calls is pinned by
`test/cli/path_shadow_test.dart`.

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

# Emit and verify the Layer 3 zuraffa + zuraffa_flutter packages in lockstep
dart run zuraffa_codegen:zfa self-host --all

# Find removed v7 symbols in your app and print their v8 replacements
dart run zuraffa_codegen:zfa migrate --path .
```

`test/release/readme_samples_test.dart` runs `catalog --json` and `proof check`
from that fence verbatim, so those two lines cannot drift. `init`, `verify` and
`self-host` are illustrative: they write a project and run `dart pub get` /
`analyze` / `test`, so their real invocation coverage is the hermetic CLI
suites (`test/cli/init_command_test.dart`, `test/cli/verify_command_test.dart`,
`test/self_host/`).

### Commands

| Command | What it does |
|---|---|
| `app` | Compose from `.zfa.json`: an application (`{"app": …}` — bootstrap, barrel, v8 pubspec, smoke test), a package (`{"package": …}`), or a v7 project-defaults document with `--migrate`. |
| `audit` | Run the doctor health checks plus architecture/codegen hygiene. |
| `build` | Run `dart run build_runner build` in a consumer repo root (or `-C <project>`), regenerating colocated `.zorphy.dart` parts; exits 0 when they are already up to date. Needs `build_runner` in the consumer's dev_dependencies. |
| `catalog` | List the symbols a build can emit (`--json` for machine output). |
| `doctor` | Run the proof chain + three-layer skew health check, and report removed v7 symbols with their v8 replacements (`--strict` makes them part of the verdict). |
| `entity migrate <E> --from <n> --to <m>` | Emit a wire migration for an entity. |
| `graphql generate --config <file>` | Generate GraphQL types, operations and barrels from a config: merge the SDL in `schema`, validate the executable `documents`, and write a deterministic `out` tree with an `exports.dart` barrel per tree. Byte-identical to the vendure shop-API codegen tool on its goldens. |
| `init <app> [--with-flutter]` | Scaffold a compiling, `zfa verify`-clean starter app. |
| `make` | Run one plugin atomically, chainable with --then (--check to verify). |
| `mcp` | Serve the MCP tool surface over stdio (JSON-RPC 2.0). |
| `migrate [--path <dir>] [--json]` | Scan a tree for removed v7 symbols and print each one's v8 replacement (drift exit when any is found). |
| `migrate v7-to-v8 [--path <dir>] [--apply] [--json]` | Rewrite the mechanical v7 shapes onto v8 (removed `zuraffa` shard imports, `CancelToken` → `CancellationToken`, `provider` lookups → `ZfaScope`) and report the rest with its exact `ZFA0NN` proof code; `--apply` writes the files (drift exit while anything is left). |
| `plugin` | Create, verify or harden a federated plugin workspace. |
| `proof check\|boundary\|skew` | Audit trust boundaries, receipts and layer skew. |
| `tdd` | Audit test-first evidence (verify). |
| `test --matrix --screen <json> --registry <dart> --registry-class <Name> [--output <dart>] [--locales …] [--viewports …] [--brightness light,dark] [--animations both\|on\|off] [--goldens] [--run]` | Emit (and with `--run`, run) the global QA matrix suite: every cell crosses locale/direction/text scale × viewport × brightness × `disableAnimations` and asserts no overflow, every contract id rendered, RTL direction when the locale is RTL, screen-reader text, and an opt-in per-cell golden. |
| `self-host [emit\|verify] [--all] [--axes <list>] [--persistence <backends>]` | Emit or verify the Layer 3 `zuraffa` + `zuraffa_flutter` packages; `--all` emits, strictly verifies and lockstep-checks both against the pinned `zuraffa_core`. `--axes` narrows the emitted axis set and `--persistence` selects the persistence backends (`in_memory`, `sqlite`, `file_wal`; default all) — dropping `sqlite` omits both its store adapter and `SqliteDurableStorage`, for a facade whose sqlite backend moved to `zuraffa_sqlite`. |
| `verify` | Gate a project: `dart pub get` + `analyze` + `test`. |

### Test-after waivers (`zfa tdd verify --branch`)

`zfa tdd verify --branch` grades each changed `lib/` source by commit order:
the paired test must land before (or with) the behaviour. When a red row is
accepted deliberately — a behaviour-preserving move, or a legacy file whose
test follows in a tracked follow-up — record it in `.zfa/tdd-waiver.txt` at the
repository root:

```text
# one entry per line: <path-or-glob>  <reason>
lib/src/adapters/dws/dws_background_graph.dart  accepted test-after: parser split; test pinned by #1204
lib/src/legacy/*.dart  legacy surface: each test lands with the file's next change
```

- The first whitespace-delimited token is a repository-root-relative path or a
  glob (`*`, `**`, `?`, `[...]`); the rest of the line is the **mandatory**
  reason.
- Blank lines and lines starting with `#` are ignored. An entry without a
  reason, or with an invalid glob, is a usage error.
- A waived row still prints (labelled `WAIVED`, with its reason and its
  original evidence) and the verdict counts it, so a waiver is visible, never
  silent.
- Waivers apply only to a verdict the audit produced: a crashed audit (an
  unresolvable `--base`, no git repository) is never waived.
- The file is read from the checkout, never from the network: the audit stays
  deterministic and offline.

Migrating from v7? [`doc/capability-ports.md`](doc/capability-ports.md)
documents the v8 capability-port shape (`*Service` + trailing `ZfaContext` +
`Result<T, AppFailure>`) and the `ZfaStreamUseCase` progress-streaming pattern
for transport libraries; `zfa migrate` lists the removed symbols and their
replacements, and `zfa migrate v7-to-v8` rewrites the mechanical ones.

## GraphQL

`zfa graphql generate --config <file>` generates Dart from a GraphQL schema and
its executable documents: types from the merged schema, one library per
operation, and an `exports.dart` barrel per output tree. It is the
config-driven path — the config names every input and the output directory, so
a project's GraphQL surface is generated from data rather than a checked-in
generator script.

```json
{
  "schema": "schema.graphql",
  "documents": ["queries/**/*.graphql"],
  "out": "lib/generated",
  "customScalars": { "DateTime": "String" },
  "emitDataSources": false
}
```

- `schema` — required; one SDL path or a list (globs expand). Multiple entries
  are merged order-stable (the first is the shop schema) before types are
  generated.
- `documents` — optional executable documents, each parsed with its own fragment
  scope; every type an operation references must exist in the merged schema.
- `out` — required; the output directory (relative paths resolve against the
  working directory, or `-C`); `--out` overrides it.
- `customScalars` — optional map of scalar name to Dart type for scalars the
  schema defines without a built-in mapping.
- `emitDataSources` — optional boolean, default `false`; set it to emit the
  datasource layer.
- `barrelDescriptions` — optional per-barrel `entity`/`operation`/`dataSource`
  description text (multi-line, no `/// ` prefixes).

The output is deterministic: same inputs produce byte-identical files — no
timestamps, no absolute paths, no hash-order iteration. The command writes the
full tree under `out` (types, operations, datasources, and an `exports.dart`
barrel per tree), cleans the stale files it owns, and prints a `build_runner`
rebuild reminder on success. A parse error exits `1` with the file and line; an
unknown type exits `1` with the offending path.

Goldens pin the bytes: `test/graphql/cli/graphql_generate_equivalence_test.dart`
generates the vendure shop API and compares the output byte-for-byte against
the checked-in expected tree, and the unit suites cover the config loader and
the CLI contract.

## Quick reference (validated by `package:snippets`)

These fences are extracted from the `example/` source they cite and checked in
CI by `dart run snippets validate`, so they cannot drift from the real catalog
API. A fence that carries no `@example` info string is deliberately
illustrative and is not compiled.

The catalog starts from the symbols a build resolved — here one entity, with
its principal key and fields:

```dart @example example/bin/zuraffa_codegen_example.dart#entity
final ZfaEntitySymbol _product = ZfaEntitySymbol.fromTrusted(
  name: 'Product',
  principalKey: 'id',
  fields: [
    ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'name', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'price', valueType: 'double'),
  ],
);
```

`ZfaCatalog.fromSymbols` then resolves what a build can emit for those symbols
and the typed routes beside them — the same JSON `zfa catalog --json` prints:

```dart @example example/bin/zuraffa_codegen_example.dart#catalog
final catalog = ZfaCatalog.fromSymbols(
  registry: registry,
  input: ZfaCatalogInput(
    entities: [_product],
    routes: [
      ZfaRouteSymbol.fromTrusted(
        className: 'ProductDetailView',
        path: '/products/:id',
      ),
    ],
  ),
);
```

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