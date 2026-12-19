# Bug Assessment: ZFA006 grades kernel getters, statics, framework base templates and capability ports as boundary violations

- **Slug**: zfa006-kernel-boundaries
- **Created**: 2026-12-19
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1183
- **Verdict**: valid
- **Severity**: high

## Report (summarized)

`zfa proof check` on `zuraffa_core` (master @ `d0bf6d5`) is red: `exitCode=2`,
79 findings (75 `ZFA006`, 3 `ZFA002`, 1 `ZFA007`). The issue argues the
`ZFA006` set is unretirable inside the kernel because the rule grades members
that are not boundaries: getters, static pure helpers, framework base
templates and abstract capability ports.

## Symptom

A clean kernel tree cannot pass the boundary proof without redesigning its
public port vocabulary: getters cannot take a parameter, statics have no
instance boundary, and the base classes are the definition of the contract
the rule enforces.

## Reproduction

1. `gh repo clone arrrrny/zuraffa_core /var/tmp/issue-1183-…-core`
2. From a `zuraffa_codegen` checkout: `dart run bin/zfa.dart proof check --json -C <core clone>`
3. Observed before the fix: `passed=false`, `exitCode=2`, `byCode={'ZFA002': 3, 'ZFA006': 75, 'ZFA007': 1}`.

## Suspected Code Paths

- `lib/src/proof/boundary_class_audit.dart` — `_auditClass` grades every
  `MethodDeclaration` on a `*Repository`/`*Service`/`*UseCase`/`*Controller`,
  including getters, setters and statics, and applies the `ZFA002`
  `data/providers` placement check to kernel-internal providers.
- `lib/src/proof/boundary_audit_entry_points.dart` — resolves the tree
  context (`_isSelfHostTree`, `_isFlutterTree`) but had no kernel detector.
- `lib/src/proof/boundary_tree_audit.dart` — threads tree context into the
  class audit.

## Root Cause Hypothesis

High confidence. The rule models an application's data/domain tree, where a
`*Service` member is a caller-facing boundary. The kernel is the definition of
that contract: its abstract declarations are ports and base templates, and its
concrete services expose synchronous value reads. Grading those shapes against
the application-side boundary contract grades the rule against itself.
`zfa proof check` on the kernel confirms it: every `ZFA006` is either a
getter/setter or static helper, a member of an abstract kernel declaration, or
a synchronous/parameterless `Result` value read on a concrete kernel service.

## Proposed Remediation

**Preferred** (implemented):

1. Never grade a static member (`ZFA006`/`ZFA007`) and never grade a getter or
   setter for `ZFA006` (they cannot take another parameter) on any tree.
2. Detect the kernel tree by `pubspec.yaml` `name: zuraffa_core` (same shape
   as the existing self-host detector). On it, exempt abstract declarations
   (the framework contract) and classify a concrete service's synchronous
   non-`Future`/`Stream` non-`Result` member, or parameterless `Result`
   operation, as a value accessor. A concrete member returning
   `Future`/`Stream` without `Result` stays graded.
3. On the kernel tree, skip `ZFA002`'s `data/providers` placement check: the
   kernel's effect-domain layout keeps providers beside their ports.

**Files changed**:
- `lib/src/proof/boundary_class_audit.dart`
- `lib/src/proof/boundary_audit_entry_points.dart`
- `lib/src/proof/boundary_tree_audit.dart`
- `AGENTS.md` (proof rules table)

**Tests added**:
- `test/proof/boundary_class_audit_test.dart` — getter/setter and static are
  never graded; a `Future`-returning instance method without context still is.
- `test/proof/boundary_tree_audit_test.dart` — abstract kernel port passes;
  concrete kernel accessor passes while an async non-`Result` boundary still
  fails; kernel providers are accepted while a foreign tree still grades them.

## Verification

- Red: `dart test -j 2 test/proof/boundary_class_audit_test.dart test/proof/boundary_tree_audit_test.dart` → 5 new tests failing.
- Green: same command plus the entry-point and auditor suites → 84 passed.
- End to end: `dart run bin/zfa.dart proof check --json -C <zuraffa_core @ d0bf6d5>` → `passed=true`, `exitCode=0`, `byCode={}` (was 79 findings).

## Risks & Considerations

- The kernel exemption is scoped by pubspec name only; an app tree keeps the
  strict rules (pinned by the foreign-tree tests).
- Exempting abstract kernel declarations is deliberate: an abstract class in
  the kernel is a contract definition. Concrete implementations remain graded.
- No allowlist was added; the fix is rule classification.

## Open Questions

None.
