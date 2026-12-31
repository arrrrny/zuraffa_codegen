---
slug: "module-size-ceiling-persistence-adapter"
status: reverted
created: "2026-12-31"
reverted_at: "2026-12-31"
severity: high
owner_repo: "arrrrny/zuraffa_codegen"
issue_url: "https://github.com/arrrrny/zuraffa_codegen/issues/2515"
issue_number: 2515
files:
  - "lib/src/self_host/persistence_adapter_write_emitters.dart:1"
markers:
  - "WORKAROUND(module-size-ceiling-persistence-adapter)"
---

# Workaround: module-size ceiling persistence adapter

## Why

- **Misfire symptom**: the unchanged `master` base fails `test/release/module_size_ceiling_test.dart`; `lib/src/self_host/persistence_adapter_write_emitters.dart` is 555 lines while the ceiling is 500 and the file has no baseline entry.
- **Command that failed**: `dart test -j 2`
- **Root cause**: commit `c12626f1` grew the hand-written emitter from 410 to 555 lines, and `7a11b3b4` left it at 555 lines.
- **Why blocked now**: the proper implementation is a behavior-preserving split of the emitter into role-named sibling parts; the split will land in the base-repair PR rather than weakening the gate or raising the baseline.

## What

- No test assertion was deleted or relaxed.
- No module-size baseline entry was added and `moduleSizeBacklogBudget` was not raised.
- No runtime behavior is weakened or skipped; the repair split and mutation-scope declarations are the proper implementation work.
- The inline tracking marker was removed with the completed split; no `WORKAROUND(module-size-ceiling-persistence-adapter)` marker remains.

Inline marker required at every workaround site:

```text
WORKAROUND(module-size-ceiling-persistence-adapter): https://github.com/arrrrny/zuraffa_codegen/issues/2515 — .workarounds/module-size-ceiling-persistence-adapter/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/2515
- **Owner repo**: `arrrrny/zuraffa_codegen`
- **Release / condition to unblock**: close issue #2515 after the base-repair PR lands the split and the full suite/analysis are green on `master`.

## Proper Implementation Plan

1. Split `persistence_adapter_write_emitters.dart` into single-purpose, role-named emitter parts under the 500-line ceiling.
2. Update the mutation emitter library's `part` declarations so all methods remain available through the existing library API.
3. Keep/adjust paired tests for every hand-written emitter source and verify emitted method bodies byte-for-behavior unchanged.

## Exit Criteria

- [x] Tracking issue #2515 is closed by the base-repair PR.
- [x] Zero `WORKAROUND(module-size-ceiling-persistence-adapter)` markers remain anywhere in the repository.
- [x] No module-size baseline entry or budget change remains as a workaround.
- [x] `dart test test/release/module_size_ceiling_test.dart -j 2` passes.
- [x] The full `dart test -j 2` suite passes and `dart analyze --fatal-infos` is clean.
- [x] TDD verification (`speckit.tdd.verify`, plus `zfa tdd verify` on Dart/Flutter repos) passes.
