# Chore Assessment: clear 138 pre-existing manifest-check findings (blocks #1859)

- **Slug**: manifest-check-findings
- **Created**: 2026-12-26T18:10:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1890 (pasted issue body via pool task brief)
- **Verdict**: in scope
- **Size**: medium

## Report (verbatim or summarized)

`arrrrny/zuraffa_codegen#1859` (branch `feat/issue-1859` @ `7838e220`) wired
`.github/workflows/ci.yaml` to `arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml@f86164b3176f4ecebf749712eba3acc18aa26742`
(the `#224`/`#237` fix with `test-timeout: 300`). That job runs
`dart run zuraffa_ci:zci manifest-check --profile kernel`, which exits `1` with
**138 pre-existing violations across 65 files** on `master` (all unrelated to
`#1859`).

Breakdown measured on `feat/issue-1859` (`7838e220`) with `zuraffa_ci` `1.5.9`:

- **77 `proof.v2` header skew violations**: string-template/emitter/fixture
  files containing `zuraffa_core@$coreVersion`, `zuraffa_core@8.0.0-dev.35`,
  `zuraffa_core@<version>`, `zuraffa_core@8.0.0-dev.6`, etc., compared against
  `pubspec.lock` resolving `zuraffa_core 8.0.0-dev.64`.
- **61 banned-symbol violations** (`CancelToken` 16, `package:get_it` 15,
  `GetIt.instance` 10, `package:provider` 9, `QueryParams` 5,
  `UnauthorizedFailure` 2, `Result.success` 2, `Result.failure` 2):
  - `lib/src/proof/app_hygiene_*.dart`, `boundary_*.dart` (auditor rules
    matching banned symbols)
  - `lib/src/plugins/migrate/legacy_to_current_*.dart`,
    `lib/src/migration/legacy_symbol_migration.dart` (intentional v7→v8
    migration code)
  - `lib/src/cli/proof_header_skew.dart` (the proof-skew detector itself)
  - `lib/src/self_host/flutter_bridge_platform.dart`,
    `lib/src/self_host/flutter_bridges.dart` (**audit carefully** — verify
    whether these are intentional bridge emitters or genuine banned-symbol leaks)
  - `test/` files asserting on migration, proof-hygiene, self-host emitter, and
    skew fixtures.

`zuraffa_ci`'s `ManifestCheck` already supports per-file opt-out via
`// zci-manifest-check: ignore-file` (`lib/src/manifest_check.dart:140`,
honored in `lib/src/manifest/sources.dart:21`).

## Summary

Clear the 138 pre-existing `manifest-check --profile kernel` violations by
(a) auditing the ~15 `self_host`/`app` violations to confirm they are intentional
bridge emitters and not real banned-symbol leaks in emitted runtime code,
fixing any genuine leak in place, and (b) adding
`// zci-manifest-check: ignore-file` with a one-line rationale ONLY to the
files that genuinely must name banned symbols or literal `proof.v2` headers
(migration codemods, proof auditors, skew detector, emitter templates, and
their tests/fixtures). This is a chore: no behavior changes, only scanner
suppression plus possibly a genuine fix in the audited self_host files.

## Constitution Check

No `.specify/constitution.md` exists in this repo, so no constitution
principles bind. The repo's own `AGENTS.md` rules that bound the approach:

- Rule 9 (`dart analyze --fatal-infos` clean, `dart test` green, on every
  commit) — the change must keep both green.
- Rule 11 (test 1:1 pairing for hand-written `lib/src/**` sources) — any source
  edit (a genuine leak fix) must not leave an unpaired file; comment-only
  suppression edits don't add/remove sources.
- No generated code is hand-edited (the ignore-file comments go in sources and
  tests, never in `.zorphy.dart` / `.g.dart` / `.zfa.dart` output).

## Affected Paths

From the issue body (to be confirmed against the live manifest-check output):

- `lib/src/self_host/flutter_bridges.dart` — audit; intentional bridge emitter?
- `lib/src/self_host/flutter_bridge_platform.dart` — audit; intentional?
- `lib/src/proof/app_hygiene_*.dart`, `lib/src/proof/boundary_*.dart` — auditor
  rules matching banned symbols (suppress)
- `lib/src/plugins/migrate/legacy_to_current_*.dart`,
  `lib/src/migration/legacy_symbol_migration.dart` — intentional v7→v8 codemods
  (suppress)
- `lib/src/cli/proof_header_skew.dart` — the skew detector itself (suppress)
- `test/**` files asserting on migration, proof-hygiene, self-host emitter, and
  skew fixtures (suppress)
- string-template/emitter/fixture files with literal `proof.v2` headers and
  stale `zuraffa_core@…` versions (suppress)

## Proposed Approach

**Preferred**: Run the red baseline
(`dart run zuraffa_ci:zci manifest-check --profile kernel`) to get the exact
65-file / 138-violation list. Audit the ~15 `self_host`/`app` violations —
especially `flutter_bridges.dart` and `flutter_bridge_platform.dart` — to confirm
they are intentional bridge emitters and not real banned-symbol leaks in emitted
runtime code; fix any genuine violation in place. Then add
`// zci-manifest-check: ignore-file` with a concise one-line rationale ONLY to
the genuinely suppressed files. Verify the gate exits `0` with zero
`source: path` leaks; run `dart analyze --fatal-infos`, format check, and the
sliced `dart test -j 2` over the touched test files; commit, push `feat/issue-1890`,
and open the PR with the acceptance-parity checklist and command+output evidence,
ending in a bare `Closes #1890`.

**Alternatives** (optional):

- Fix every banned-symbol occurrence in place — rejected: the issue explicitly
  marks migration codemods, auditors, the skew detector, and emitter templates
  as files that genuinely must name these symbols; rewriting them would fight
  the scanner's purpose and widen the diff far beyond the chore.
- Widen the suppression to all 65 files without per-file rationale — rejected:
  the issue requires a concise rationale comment per file and only genuinely
  suppressed files.

**Paths likely to change**: the ~65 files reported by the manifest-check plus
any file with a genuine leak found during the `self_host` audit.

**Verification to run**:

- `dart run zuraffa_ci:zci manifest-check --profile kernel` exits `0` (red
  baseline first: exits `1` with 138 violations)
- `dart analyze --fatal-infos` and `dart format --output=none --set-exit-if-changed .` clean
- sliced `dart test -j 2` over the touched test files (full suite deferred to
  the merge gate per the brief)

## Risks & Considerations

- Suppression must be honest: a file that carries a REAL banned-symbol leak in
  emitted runtime code must be fixed in place, not suppressed — the issue
  explicitly flags the two `self_host` files for this audit.
- Over-broad suppression hides genuine findings; the rationale comment is the
  record, so each needs a specific reason (scanner/migration/fixture data).
- The finding path in the issue is `master`-based; the repo's default branch is
  `master` (confirmed via `gh repo view`), so paths hold. If the code has moved,
  say so and stop rather than re-investigate silently.

## Open Questions

- [NEEDS CLARIFICATION: none — the issue body states the full remediation and
  acceptance criteria; the live manifest-check output pins the exact file list]
