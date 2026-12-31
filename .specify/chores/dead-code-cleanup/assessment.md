# Chore Assessment: Remove dead code from deps_autoupdate.sh and record_mcp_session.dart

- **Slug**: dead-code-cleanup
- **Created**: 2026-12-30T00:00:00Z
- **Source**: pasted text — GitHub issue arrrrny/zuraffa_codegen#2304 (no URL fetched)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #2304 ([CQ11]) asks to remove dead code: the unused `latest_version()` bash function in `scripts/deps_autoupdate.sh:36-43`; a redundant `_carriesGeneratedHeader(unit)` call at `lib/src/proof/boundary_tree_audit.dart:143` (already checked at `:20`); and replace the `StringBuffer` in `tool/record_mcp_session.dart:61` with a list join. Acceptance: zero dead functions/checks at the cited lines and zero `StringBuffer` instantiations across `lib/` and `tool/`.

## Summary

Delete a dead, caller-free bash function; a redundant audit call that #2042 already removed (verified — only `:20` calls `_carriesGeneratedHeader`); and swap a `StringBuffer` for a `List<String>` join in an internal recorder sink. Pure maintenance; no behavior change.

## Constitution Check

No `.specify/constitution.md` exists in the repo. Repo `AGENTS.md` applies: rule 2 (100% `package:code_builder` emission, zero `StringBuffer` in lib emission) — this change removes a `StringBuffer`, aligning with it; rule 9 (`dart analyze --fatal-infos` clean, `dart test` green) and rule 11 (TDD pairing for `lib/src` — no `lib/src` files change, so n/a) are honored. Commit identity per rule 10 (`ARRRRNY <ahmettok@gmail.com>`).

## Affected Paths

- `scripts/deps_autoupdate.sh:35-43` — dead `latest_version()` function, zero callers repo-wide (verified by `git grep`); delete.
- `lib/src/proof/boundary_tree_audit.dart` — cited line 143 redundant call; VERIFIED already removed by #2042 (only line 20 calls `_carriesGeneratedHeader`); no change needed, acceptance already satisfied there.
- `tool/record_mcp_session.dart:60-63` — `_BufferSink._buffer` StringBuffer; replace with `List<String>` + join; the only `StringBuffer` instantiation in `lib/` and `tool/` (all other hits are doc comments/string literals, not instantiations).

## Proposed Approach

**Preferred**: Delete the dead `latest_version()` function (lines 35-43) from `scripts/deps_autoupdate.sh` — zero callers, and the script computes its plan in inline Python, so removal cannot change behavior. In `tool/record_mcp_session.dart`, replace the `StringBuffer _buffer` with a `List<String> _chunks` and implement the `IOSink` members to append string pieces, with `text` returning `_chunks.join()`; use `'$object'` interpolation so `write(null)`/edge cases match `StringBuffer` exactly (oracle-verified against `StringBuffer` across 12 cases including `write(null)`/`writeln(null)`). The redundant `boundary_tree_audit.dart` call needs no edit (already gone).

**Alternatives** (optional): None material — the change is a straightforward deletion plus an internal, oracle-verified swap.

**Paths likely to change**:
- `scripts/deps_autoupdate.sh`
- `tool/record_mcp_session.dart`

**Verification to run**:
- `bash -n scripts/deps_autoupdate.sh`
- `dart analyze --fatal-warnings` (package-wide)
- `dart format --output=none --set-exit-if-changed` on touched files
- Acceptance greps: `grep -rn 'StringBuffer()' lib/ tool/` → empty; `grep -n latest_version scripts/deps_autoupdate.sh` → empty
- Behavioral: run `dart run tool/record_mcp_session.dart` before/after and diff the replies fixture (byte-identical)
- `dart test -j 2 test/release/deps_autoupdate_test.dart test/mcp/zfa_mcp_server_protocol_test.dart`

## Risks & Considerations

- Merge overlap: open PR #2435 (for #2202) also deletes `latest_version()` from the same file; both are pure deletions of the same dead lines and touch no shared logic, so the merge is idempotent/clean. #2042 (closed) already removed the redundant `boundary_tree_audit.dart` call.
- The `_BufferSink` swap must be byte-identical; mitigated by a `StringBuffer`-vs-list oracle and a before/after fixture diff.

## Open Questions

- None.