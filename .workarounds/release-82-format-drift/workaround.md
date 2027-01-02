---
slug: "release-82-format-drift"
status: active
created: "2027-01-02"
reverted_at: ""
severity: medium
owner_repo: "arrrrny/zuraffa_codegen"
issue_url: "https://github.com/arrrrny/zuraffa_codegen/issues/2788"
issue_number: 2788
files:
  - "lib/src/self_host/zuraffa_package_smoke_templates.dart:202"
  - "test/self_host/zuraffa_package_emitter_test.dart:1216"
markers:
  - "WORKAROUND(release-82-format-drift)"
---

# Workaround: release 8.0.0-dev.82 formatter drift

## Why

- **Misfire symptom**: `./scripts/release.sh staging --version 8.0.0-dev.82` stopped at the format gate with `Formatted lib/src/self_host/zuraffa_package_smoke_templates.dart` and `Formatted test/self_host/zuraffa_package_emitter_test.dart`, then `release: rolling back the version bump after a failed pre-publish step (exit 1)`.
- **Command that failed**: `/Users/arrrrny/Developer/forklift/scripts/bounded-command.sh --timeout 3600 -- ./scripts/release.sh staging --version 8.0.0-dev.82`
- **Root cause**: HEAD `427e043904c89cab8f248582887bda5644ae73f8` (`8.0.0-dev.81` release commit) is not formatter-clean under the host's Dart SDK 3.14.0 formatter. The formatter reflows one raw-string assignment and one test callback; no behavior changes.
- **Why blocked now**: the release gate cannot proceed while the tracked tree is formatter-dirty, and the publish task must preserve the gate. The proper fix is a dedicated formatting-only commit on master, which needs the base-repair/PR flow; the release task continues by committing the formatter output with explicit markers and then re-running the full gate.

## What

- `lib/src/self_host/zuraffa_package_smoke_templates.dart:202`: added the `WORKAROUND(release-82-format-drift)` inline marker; the formatter split the `_kKillResumeAssertionLegacy` raw-string declaration across two lines (lines 203-204).
- `test/self_host/zuraffa_package_emitter_test.dart:1216`: added the inline marker; the formatter wrapped the `test(...)` callback body around the `ZuraffaPackageEmitter().emit(manifestAt(coreVersion))` map expression.
- `example/pubspec.lock`: the staging gate's version bump refreshed the example lock to record `zuraffa_codegen 8.0.0-dev.82`; this is the expected release-side lock update.
- No test was skipped, no assertion was relaxed, no analyzer rule was disabled, and no runtime behavior was modified. The only code changes are formatter reflow plus comments.

Inline marker required at every workaround site:

```text
WORKAROUND(release-82-format-drift): https://github.com/arrrrny/zuraffa_codegen/issues/2788 — .workarounds/release-82-format-drift/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/2788
- **Owner repo**: `arrrrny/zuraffa_codegen`
- **Release / condition to unblock**: land the formatter-only repair on `master` from a clean checkout, confirm `dart format --set-exit-if-changed lib bin test` exits 0, and close #2788.

## Proper Implementation Plan

1. Apply the formatter reflow as a dedicated formatting-only commit on master, with no functional changes.
2. Keep the formatted tree in the normal PR/base-repair path so CI's format gate stays green.
3. Remove the `WORKAROUND(release-82-format-drift)` markers once #2788 is closed, then rerun the clean-checkout release gate.

## Exit Criteria

- [ ] Tracking issue #2788 is closed after the formatting repair lands on master.
- [ ] Zero `WORKAROUND(release-82-format-drift)` markers remain anywhere in the repository.
- [ ] `dart format --set-exit-if-changed lib bin test` reports zero changed files.
- [ ] The release gate passes from a clean checkout on the final tree.
- [ ] `speckit.tdd.verify` and `zfa tdd verify` (Dart/Flutter TDD gate) pass for the repair if it becomes a behavior-bearing change.
