# Chore Assessment: move zuraffaMutationGateConstraint to ^0.12.0 with its workflow ref

- **Slug**: mutation-gate-constraint-bump
- **Created**: 2026-12-16
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/854 (host `github.com`; URL policy: allowlisted)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #854 (chore, author arrrrny): PR #849 bumped this repo's own
`zuraffa_mutation_gate` dev dependency to `^0.12.0`, but the CI scaffold that
writes generated projects' `dev_dependencies` still declares the old line.

- `lib/src/ci/ci_scaffold.dart:79` - `zuraffaMutationGateConstraint = '^0.11.1'`
  → available `^0.12.0` (a 0.x caret `^0.11.1` cannot reach `0.12.0`).
- `lib/src/ci/ci_scaffold.dart:72` - `zuraffaMutationGateWorkflowRef` pins the
  reusable mutation workflow; constraint and SHA should move together.
- `test/commands/ci_health_test.dart:66,241` - literal `'  zuraffa_mutation_gate: ^0.11.1\n'`
  assertions to update with it.

Acceptance: constraint is `^0.12.0` with every hard-coded assertion agreeing;
the workflow ref moves to the matching commit (or a recorded reason it stays);
`dart test -j 2 test/ci/ci_scaffold_test.dart test/commands/ci_health_test.dart
test/cli/scaffold_test.dart test/app/app_composition_factory_test.dart` is green.

## Summary

Bump the scaffold's emitted `zuraffa_mutation_gate` constraint from `^0.11.1`
to `^0.12.0` and align the tests that hard-code that line. It is a chore (a
maintenance dependency-line bump), not a bug or a feature.

## Constitution Check

`.specify/memory/constitution.md` is the unratified template
(`[PRINCIPLE_1_NAME]` placeholders), so it adds no real constraint. The binding
rules are this repo's `AGENTS.md`: deterministic emission (rule 3), paired
tests (rule 11), `dart analyze --fatal-infos` clean and `dart test` green on
every commit (rule 9), and never editing generated output.

## Affected Paths

- `lib/src/ci/ci_scaffold.dart:79` - the constraint constant itself.
- `lib/src/ci/ci_scaffold.dart:72-73` - the workflow ref; **already equals the
  `v0.12.0` tag commit of `arrrrny/zuraffa_mutation_gate`**
  (`7ee8a21633d8bd3e3d60712544f66ba1a48d5f5c`), so it stays with that recorded
  reason rather than moving.
- `test/commands/ci_health_test.dart:66,241` - fixture pubspec lines that
  hard-code `^0.11.1`.
- `test/ci/ci_scaffold_test.dart` - asserts the constraint is wired into
  `ciDevDependencies`; a literal pin assertion is added here as the red-first
  test.
- `lib/src/plugins/federated/federated_workspace_emitter.dart:85` - a SEPARATE
  hard-coded `'  zuraffa_mutation_gate: ^0.11.1'` line, not named by the issue:
  out of scope, reported only.

## Proposed Approach

**Preferred**: one-line constant edit in `ci_scaffold.dart`, the two fixture
lines in `ci_health_test.dart`, and one pin assertion in
`ci_scaffold_test.dart` written first (red against `^0.11.1`, green after the
edit). The workflow ref stays because it already IS the `v0.12.0` tag commit;
that is the "recorded reason it stays" the acceptance allows.

**Alternatives**:
- Move the workflow ref to a newer post-`v0.12.0` master commit: rejected -
  the issue asks the pair to move deliberately together, and `v0.12.0` is the
  released match for the constraint.

**Paths likely to change**:
- `lib/src/ci/ci_scaffold.dart`
- `test/commands/ci_health_test.dart`
- `test/ci/ci_scaffold_test.dart`
- `.specify/chores/mutation-gate-constraint-bump/assessment.md` (this file)

**Verification to run**:
- `dart test -j 2 test/ci/ci_scaffold_test.dart test/commands/ci_health_test.dart test/cli/scaffold_test.dart test/app/app_composition_factory_test.dart`
- `dart analyze` on the touched paths, `dart format` on the touched paths.

## Risks & Considerations

- The repo's own `pubspec.yaml` still says `^0.11.1` (PR #849 is open), so the
  local dependency resolution is 0.11.1 while the scaffold emits `^0.12.0`;
  this chore does not touch that (out of scope, owned by #849).
- Constraint and workflow ref drifting apart again is the real risk; the pin
  assertion documents the intended pair.
- The federated emitter keeps its own `^0.11.1` literal; it is out of the
  issue's blast radius and is reported, not changed.

## Open Questions

- None blocking. (Whether to fold the federated emitter's literal into the
  shared constant is a separate issue.)
