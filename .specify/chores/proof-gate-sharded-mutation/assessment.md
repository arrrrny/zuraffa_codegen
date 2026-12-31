# Chore Assessment: proof gate accepts sharded mutation scopes

- **Slug**: proof-gate-sharded-mutation
- **Created**: 2026-12-30T00:00:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/2231
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #2231 (chore): the `ZFA019` proof gate in
`lib/src/proof/federated_plugin_audit.dart` only accepts a mutation workflow
set to `mode: diff` and fails with `the mutation gate is not wired: missing
mode: diff` otherwise. A repo that moves its mutation sweep to a daily
full-scope sharded run with a committed scope manifest (`mutation-scope.xml`)
— the shape zuraffa_agent PR #421 adopts — fails the proof check. Root cause:
the gate has no branch for `mode: sharded` + `scope: <manifest>`. Fix: recognize
`mode: sharded` with a `scope:` manifest as a wired mutation gate, validating
the manifest, mirroring the diff-mode check.

## Summary

A maintenance fix to two checks that share one invariant — "the mutation gate
is wired" — so a sharded full-scope run with a committed manifest passes
instead of being reported unwired. It is a chore, not a bug or feature: no
behavioral change to the mutation engine, only the acceptance of a valid
alternative wiring in the proof/doctor checks.

## Constitution Check

No `.specify/constitution.md` exists. The package `AGENTS.md` rules that bind
this change: rule 11 (every hand-written `lib/src/` source gets a paired
`test/**_test.dart`), rule 13 / the mutation-gate section (a new hand-written
`lib/**/*.dart` must be declared in a manifest or the exempt registry in the
PR that adds it, and `mutation-weights.txt` is regenerated when the scope
changes), the Behavior-Contract Matrix (a fix for a check lands on every path
carrying the invariant in the same PR), and the no-generated-file / no-version-
bump rules. The approach honors all of them: new helper gets a paired test and
a scope entry, the weights table is regenerated, and both paths carrying the
invariant (the `ZFA019` audit and the `zfa doctor` check) are fixed together.

## Affected Paths

- `lib/src/proof/federated_plugin_audit.dart` — the `ZFA019` path named by the
  issue: `_auditLaunchCi` / `_hasModeDiff` reject anything but `mode: diff`.
- `lib/src/commands/ci_health.dart:151` — the sibling `zfa doctor` check with
  the same invariant and the same literal (`contains('mode: diff')`); a
  single-path fix would leave it drifting, which the fleet matrix rule forbids.
- `lib/src/proof/mutation_gate_wiring.dart` (new) — the single definition of
  "wired": `mode: diff`, or `mode: sharded` with a `scope` manifest that
  exists and declares the files to sweep.
- `test/proof/mutation_gate_wiring_test.dart` (new) — paired test for the
  helper, including the adversarial matrix (missing manifest, empty manifest,
  comment-only `<file>` text, absolute scope, multiple scopes).
- `test/proof/federated_plugin_audit_test.dart` / `..._workspace_test.dart` —
  path pins: sharded + valid scope passes; sharded without a manifest, or with
  an unusable one, still raises `ZFA019`.
- `test/commands/ci_health_test.dart` — path pins for the doctor check (the
  existing sharded-without-scope fixture keeps reporting, with an updated
  message; a new positive case for sharded + valid scope).
- `mutation-scope.xml` — register the new helper source (repo rule: a new
  hand-written `lib/**/*.dart` is declared in the PR that adds it).
- `mutation-weights.txt` — regenerate for the new scope entry (the census
  computes dynamically; the committed table must describe the scope).

## Proposed Approach

**Preferred**: extract the mode-wiring decision into one pure helper,
`mutationGateWiringGap(YamlMap? workflow, {required String root})`, returning
`null` when wired or a human-readable gap otherwise. It treats the workflow as
wired when the parsed YAML sets `mode: diff` anywhere, or sets `mode: sharded`
and carries a `scope` path that resolves against the repository root to a file
that exists and declares a `<files>` section with at least one `<file>` entry
(comment-stripped, fail-closed on missing/unreadable/unclosed/empty). Both
consumers swap their literal check for the helper:

- `federated_plugin_audit.dart` — replace the `_hasModeDiff` call in
  `_auditLaunchCi` with the helper (root = the workspace root); drop the now
  dead `_hasModeDiff`. The existing caller/pin checks are unchanged.
- `ci_health.dart` — parse each workflow that names the mutation caller and
  treat the tree as wired when any of them has no gap; update the finding
  message to "does not run the gate in a wired mode: diff, or sharded with a
  scope manifest".

Manifest validation is structural (exists + a comment-stripped `<files>`
section with ≥1 `<file>`), deliberately dependency-free: adding an XML package
for a machine-generated, fixed-shape manifest would be disproportionate, and
the check fails closed on anything it cannot positively confirm. The manifests
are emitted by `--emit-shard-config` / the ratchet in the fixed
`<mutations version="1.2"><files><file>…</file></files><commands>…` shape.

**Alternatives**: (a) add `package:xml` and parse properly — rejected: a new
runtime dependency for a validation the fixed generated shape makes
unnecessary; (b) fix only the named audit file — rejected: leaves the doctor
check drifting on the same invariant, which the fleet matrix rule declares
not-mergeable.

**Paths likely to change**: the two lib files above, the new helper, the two
test-file additions/updates, `mutation-scope.xml`, `mutation-weights.txt`.

**Verification to run**:

- `dart test -j 2` on the touched test files (new helper tests, both audit
  suites, the doctor suite) — the brief-named RED-then-green per test.
- `dart analyze --fatal-infos` package-wide and `dart format --output=none
  --set-exit-if-changed` on touched paths.
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` (the new file
  has its paired test; nothing else moves).
- The inventory/weights tests (`test/release/mutation_scope_inventory_test.dart`,
  `mutation_weights_inventory_test.dart`) stay green after the scope + weights
  regeneration, and `bash scripts/mutation_gate.sh --measure-weights
  mutation-weights.txt --out <tmp>` regenerates the table.
- Full suite deferred to the merge gate (this is an implement task, #1184).

## Risks & Considerations

- The structural manifest check is a narrow read of a machine-generated shape;
  it fails closed but would not catch a semantically wrong manifest (valid XML,
  `<files>` present, wrong paths). Acceptable for a wiring check: the gate
  itself grades the sweep and fails on an empty scope.
- `ci_health` finds the mutation caller by raw-text substring (pre-existing
  looseness); parsing that workflow for the mode is consistent with the
  code-not-prose rule and tightens comment-only passes.
- The existing ci_health test asserting "outside diff mode is reported" must be
  updated: its sharded fixture has no manifest, so it still reports — with the
  new message. A new positive case covers sharded + valid manifest.

## Open Questions

- [NEEDS CLARIFICATION: none blocking — the issue names the invariant and the
  fix; the doctor path is included as the same invariant's second path per the
  fleet matrix rule.]