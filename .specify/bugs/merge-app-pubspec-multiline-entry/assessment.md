# Bug Assessment: mergeAppPubspec drops nested lines of multi-line dependency entries

- **Slug**: merge-app-pubspec-multiline-entry
- **Created**: 2026-12-20
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1272
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

`mergeAppPubspec` drops all indented child lines of multi-line dependency
entries (`sdk: flutter`, `path:`, `git:`, `hosted:`), producing corrupt
`pubspec.yaml` output whenever a composed dependency spans more than one line.
Evidence cited on the issue: `lib/src/app/pubspec_merge.dart:147-155` stores only
the header line per dependency key and skips every deeper line.

## Symptom

Merging a composed manifest whose entries span several lines emits only each
entry's header, so `flutter:` / `local_pkg:` land in the output as bare keys with
null values and their children (`sdk: flutter`, `path: …`, `git:`, `hosted:`) are
silently lost. Expected: the whole block survives, re-indented to the target
section.

## Reproduction

1. On `master`:
   `mergeAppPubspec(existing: 'name: demo\ndependencies:\n  http: ^1.5.0\n', composed: <pubspec containing "flutter:\n    sdk: flutter">)`.
2. Parse the result with `loadYaml`: `dependencies['flutter']` is `null`
   instead of a map containing `sdk: flutter`.
3. Same for a missing `dependencies` section (`existing: 'name: demo\n'`).

Captured as three failing tests in `test/app/pubspec_merge_test.dart` before
the fix (`containsKey` called on null).

## Suspected Code Paths

- `lib/src/app/pubspec_merge.dart:160-161` — `if (indent != open.indent) continue;`
  skips children; `open.entries[_entryKey(entry)] = lines[i]` stores the header only.
- `lib/src/app/pubspec_merge.dart:180-183` — `_reindent` shifts a single line.
- `lib/src/app/pubspec_merge.dart:98,115,123` — the bare headers are inserted
  into existing and missing sections.
- `lib/src/app/app_composition_factory.dart` — the consumer composing the app manifest.

## Root Cause Hypothesis

High confidence: `_sections()` models a dependency entry as one line. Deeper
lines are explicitly discarded, so `_Section.entries` maps `flutter` to
`flutter:` with no value. Inserting that header before the next sibling (or
ending the section with it) makes YAML read the key as null.

## Proposed Remediation

**Preferred**: capture each entry's entire block in `_sections()` (header plus
every following line indented deeper, trailing blank lines trimmed) and make
`_reindent()` shift every line by the same delta (target indent − block base
indent), preserving relative child indentation.

**Files likely to change**:
- `lib/src/app/pubspec_merge.dart`
- `test/app/pubspec_merge_test.dart`

**Tests to add or update**:
- Merge `sdk: flutter`, `path:`, `git:` and `hosted:` entries into existing
  `dependencies` and `dev_dependencies` at 2-space and 4-space indent.
- Merge the same entries into missing sections.
- An existing operator multi-line entry stays byte-for-byte untouched.
- Multi-line merging is idempotent.

## Risks & Considerations

- Block boundaries around blank lines and comments between entries.
- Sequence items at the entry's own indent were never captured; unchanged.
- Idempotency of a second merge over the merged output.

## Open Questions

- None.
