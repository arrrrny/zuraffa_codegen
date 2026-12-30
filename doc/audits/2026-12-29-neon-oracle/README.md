# Neon XHigh Oracle audit — `zuraffa_codegen` (`2026-12-29`, `8.0.0-dev.71` @ `73cbd25c`)

Artifacts of the `gemini-4-neon-xhigh` deep audit: seven parallel read-only slices, every
candidate verified against live sources and deduplicated against the then-open issue board,
then synthesized by the parent into the **SWOT + 85-issue gap matrix** and filed in three
dependency-ordered stages.

- **Synthesis**: [`oracle_swot_and_gap_analysis.md`](oracle_swot_and_gap_analysis.md) — executive
  baseline, three-layer diagram, SWOT, dedup ledger vs 125 pre-existing open issues, the
  85-issue matrix in 5 waves with `Depends on:` edges, recommended execution order.
- **Slice reports** (raw findings with `path:line` anchors, quoted code and masks):
  [`slices/slice-A.md`](slices/slice-A.md) Plugins Core/Data ·
  [`slices/slice-B.md`](slices/slice-B.md) Plugins UI/Ecosystem ·
  [`slices/slice-C.md`](slices/slice-C.md) Core Builder/Factories ·
  [`slices/slice-D.md`](slices/slice-D.md) Make/DDA/App/X-Ray ·
  [`slices/slice-E.md`](slices/slice-E.md) CLI/Commands/MCP/Migration ·
  [`slices/slice-F.md`](slices/slice-F.md) Self-Host & GraphQL ·
  [`slices/slice-G.md`](slices/slice-G.md) CI/Gates/Packaging.

## What was filed (2026-12-29)

| Repo | Issues |
| --- | --- |
| `arrrrny/zuraffa_codegen` | #2139–#2178, #2180–#2223 (84) |
| `arrrrny/zuraffa_ci` | #376 (1) |

Three dependency tiers (`bulk-create-issues --dedup`, zero duplicate collisions). `#2179` was
created concurrently on GitHub outside the batch.

## Baseline recorded by the audit

419 hand-written `lib/` files / 102,846 LOC (+27 generated parts / 24,273 LOC); 0 files over
500 LOC; coverage floor 95%; mutation backlog 69 exempt files; `dart analyze --fatal-infos`
pass; `zfa proof check` pass; 125 open issues / 4 open PRs deduplicated before filing.

## Provenance

`gemini-4-neon-xhigh`, read-only (zero repository files modified). Raw transcripts live in
`~/.gemini/antigravity-cli/brain/82c8e38b-325f-4f39-86d4-ef8319f24ac0/`; a re-extracted copy of
the run (traces, thinking, per-slice stats, `reports.md`) is kept in `~/.brain-analysis/reference/neon-codegen/`.
