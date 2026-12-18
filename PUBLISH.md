# Publish Configuration for zuraffa_codegen

<!-- Issue #95: the fleet publish contract. The PUBLISH task invokes `./scripts/release.sh <environment>` verbatim. -->

## Package Manager

- **Type**: `pub.dev` (the live tier — a single registry)
- **Package**: `zuraffa_codegen` (Layer 2 — the hand-written generator)
- **Version line**: `8.0.0-dev.N` (prerelease-first; never `^2.x` / `^7.x`)
- **Hosted versions**: `zuraffa_core`, `zuraffa_codegen`, and `zuraffa` are all
  published registry packages on the `8.0.0-dev.N` line (arrrrny/zuraffa#2257).
  A release asserts the three-Layer publish chain and declared version floor.

## Scripts

- **Publish**: `./scripts/release.sh <environment> [--version <v>] [--dry-run]`
  — runs the release gate (the same steps `.github/workflows/release.yml` runs
  on a clean checkout), then publishes to pub.dev.
- **Preview a release**: `./scripts/release.sh <environment> --dry-run` — prints
  every step the release would take and changes nothing (no file rewritten, no
  commit, no tag, no publish, no network).
- **Version parity gate**: `./scripts/check_three_layer_version_sync.sh <version>`
  — asserts `zuraffa_core`, `zuraffa_codegen` and `zuraffa` report the same
  version and that the `publish_to: none` kernel never appears in the publish
  chain (ZCG-016, #91).
- **API golden is part of the version bump (HARD RULE)**: `api.txt` pins the
  public facade (`lib/zuraffa_codegen.dart`) line by line and is graded by
  `test/release/api_surface_test.dart`. A version bump that changes the
  emitted surface must rewrite the golden in the SAME change and commit it;
  a publish that leaves it stale lands the base red.

## Environments

This package publishes to a **single registry** (pub.dev): there is no separate
staging registry, so the environment token selects the publish action, not a
registry.

- **development** — gate + `dart pub publish --dry-run` (build & verify, ships
  nothing).
- **staging** — gate + `dart pub publish --dry-run` (the pass that must be green
  before a production publish).
- **production** — gate + three-Layer parity (when the sibling `zuraffa/`
  monorepo is present) + real `dart pub publish`; the script commits the
  version bump as the release commit, then tags `v<version>` on that commit
  and pushes the tag and the release commit's branch (a tag records a
  committed tree, so tagging before the bump is committed would point it at
  the previous version's source, #1022; the branch push keeps the commit from
  living only in the tag once the publish clone dies).

## Workflow

1. Update `CHANGELOG.md` with the `changelog-manager` skill.
2. `./scripts/release.sh staging --dry-run` — confirm the plan.
3. `./scripts/release.sh staging` — the staging pass (dry-run publish).
4. `./scripts/release.sh production --version <v>` — the live publish; the
   version bump is committed as the release commit, the tag names it, and the
   tag and the release commit's branch are pushed.

## Notes

- `dart pub publish` reads the manifest, so `lib/src/version.dart`'s
  `packageVersion` must equal the pubspec `version:` — a `--version` bump
  rewrites both, and `test/version_test.dart` holds that line.
- A release is proven only by a clean checkout, never a maintainer's machine
  (the fleet release-gate rule): the gate here is the same step set
  `.github/workflows/release.yml` runs.
- `zuraffa_core` is hosted on pub.dev; consumers must resolve it by a hosted
  constraint (`^8.0.0-dev.N`), never by git or path.
