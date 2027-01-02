# Bug Assessment: map_i18n placeholder regex consumes opening brace + jsonl fsync FileMode.read on Windows

- **Slug**: emitter-i18n-regex-fsync
- **Created**: 2027-01-02T00:35:29Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/2716
- **Verdict**: valid
- **Severity**: high

## Report (summarized from the issue body)

Two independent emitter defects in zuraffa_codegen (affects the zuaffa facade
re-emit, still present in 8.0.0-dev.79), not covered by the other
zuraffa_codegen issues:

1. `map_i18n_provider.dart` — `_interpolate` uses `RegExp(r'\{([^}]+)\}')`,
   which captures the opening brace into the placeholder name (`"{name"` for
   the template `{"name":"{name}"}`), so the lookup fails and `{name}` is left
   un-interpolated. Suggested: `r'\{([^{}]+)\}'` (or equivalent) for
   single-pass replacement that does not consume a preceding literal brace.
2. `jsonl_durable_storage.dart` — `fsync()` calls `_file.open()` with no
   `FileMode`, which defaults to `FileMode.read`; on Windows
   `flush()`/`FlushFileBuffers` requires a write-capable handle and would
   throw `FileSystemException`. Suggested: open with write access
   (`FileMode.write`/`FileMode.append` per the existing semantics) before
   flushing.

Repro: re-emit the zuaffa facade against zuraffa_codegen dev.79 and inspect
the emitted `_interpolate` regex and the `fsync` `_file.open()`. Not fixed by
dev.79 (verified byte-identical to dev.75 emission). Blocks facade re-emit
for these review findings on PR #2735 (zuraffa#2735). The facade is fully
generated; these must be fixed in the emitter, not hand-edited.

## Symptom

(1) A generated `MapI18nProvider` whose `_interpolate` cannot interpolate a
placeholder that follows a literal `{` — e.g. the template
`{"name":"{name}"}` — leaves `{name}` un-interpolated because the regex match
swallows the literal opening brace and the placeholder into one bogus match.
(2) A generated JSONL durable storage whose `fsync` re-opens the log with a
read-only handle, so `flush()` throws `FileSystemException` on Windows.

## Reproduction

1. Confirm the defect sites in the emitter on the current default branch
   (done: `capability_localization_members.dart:133` emits the buggy regex;
   `durable_storage_class_tails.dart:135` emits the bare `_file.open()`).
2. Runtime-probe the emitted `MapI18nProvider` with template
   `'{"name":"{name}"}'` and params `{'name': 'World'}` — the unfixed emitter
   reproduces the literal `{name}`; the fixed emitter yields
   `{"name":"World"}`.
3. The fsync defect is Windows-only and cannot execute on Linux; the
   regression asserts the emitted fsync body opens with
   `FileMode.writeOnlyAppend` (the codebase's existing append mode, cf.
   `durable_storage_rewrite_emitters.dart:35`) instead of a bare `_file.open()`.

## Suspected Code Paths

- `lib/src/self_host/capability_localization_members.dart:133` — emits
  `RegExp(r'\{([^}]+)\}')` into `map_i18n_provider.dart`'s `_interpolate`.
- `lib/src/core/builder/factories/durable_storage_class_tails.dart:135`
  (`_jsonlFsyncBody`) — emits the bare `final handle = await _file.open();`
  into `jsonl_durable_storage.dart`'s `fsync`.

## Root Cause Hypothesis

High confidence. (1) With `\{([^}]+)\}`, the capture `[^}]+` runs past a nested
`{` up to the first `}`, so the match starts at the literal `{` and the
placeholder name becomes everything between the literal brace and the
placeholder's closing brace; `\{([^{}]+)\}` cannot cross a `{`, so each
placeholder matches on its own and the literal brace is preserved.
(2) `File.open()` with no mode defaults to `FileMode.read`; `flush()` /
`FlushFileBuffers` requires a writable handle, which Windows enforces and
Linux tolerates — so defect (2) is Windows-only and invisible on this host.

## Proposed Remediation

**Preferred**: two one-line emitter changes.

1. `lib/src/self_host/capability_localization_members.dart:133` —
   `RegExp(r'\{([^}]+)\}')` → `RegExp(r'\{([^{}]+)\}')`.
2. `lib/src/core/builder/factories/durable_storage_class_tails.dart:135` —
   `final handle = await _file.open();` →
   `final handle = await _file.open(mode: FileMode.writeOnlyAppend);`
   (append, never truncate; mirrors the jsonl write path at
   `durable_storage_rewrite_emitters.dart:35`).

Also update the stale #2185 assertion that pins the old regex
(`test/self_host/capability_localization_members_test.dart`) and add
regression coverage: a runtime-probe case for the literal-brace template, and
an assertion that the emitted jsonl fsync opens with `FileMode.writeOnlyAppend`
and not a bare `_file.open()`.

**Alternatives** (optional):
- `FileMode.write` for the fsync would also grant write access but truncates
  the log on open — rejected; the log must not be truncated by a flush.

**Files likely to change**:
- `lib/src/self_host/capability_localization_members.dart`
- `lib/src/core/builder/factories/durable_storage_class_tails.dart`
- `test/self_host/capability_localization_members_test.dart`
- `test/core/builder/factories/durable_storage_class_emitters_jsonl_test.dart`

**Tests to add or update**:
- Runtime probe case: `{"name":"{name}"}` with `{'name': 'World'}` →
  `{"name":"World"}` (fails on the unfixed emitter, passes after).
- Assertion: the emitted jsonl fsync body contains
  `_file.open(mode: FileMode.writeOnlyAppend)` and is not a bare `_file.open()`.

## Risks & Considerations

- The #2185 test pins the old regex as correct; that assertion must move with
  the fix — it encoded the bug.
- The fsync fix is Windows-only in effect; Linux cannot demonstrate the flush
  failure, so the regression is emission-level (correct and deterministic
  cross-platform). Windows CI execution is `inconclusive: platform`, never red.
- `FileMode.writeOnlyAppend` appends and does not truncate — safe to re-open a
  log that only needs flushing; `FileMode.write` would truncate and must not
  be used here.

## Open Questions

- None.