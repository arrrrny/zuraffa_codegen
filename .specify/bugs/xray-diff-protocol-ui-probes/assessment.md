# Bug Assessment: the X-Ray diff protocol disagrees with zuraffa_ui and the seam is read-only

- **Slug**: xray-diff-protocol-ui-probes
- **Created**: 2026-12-22
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1361 (host `github.com` — allowlisted URL branch)
- **Verdict**: valid
- **Severity**: high

## Report (summarized)

Issue #1361, filed by `arrrrny` with labels `bug`, `spec`, `layer-2`, reports two
defects in the app-side X-Ray surface:

1. `lib/src/mcp/xray_bridge/xray_bridge_handlers.dart` expects
   `zfaXrayDiffJson` to answer `{"before": {...}, "after": {...}}`, while
   `zuraffa_ui`'s `ZfaXrayProbe.diffJson()` answers the canonical
   `ZfaXrayDiff` payload
   (`{"enabled": true, "added": [...], "removed": [...], "changed": {...}, "moved": [...]}`).
   Against a real `zuraffa_ui` app, `XrayBridgeHandlers.diff()` always throws
   `ZfaMisuseError('the X-Ray diff answer carries no "before" object')`.
2. `XraySeamFactory._probes` exposes nine read-only extensions and no
   programmatic UI interaction (`tap`, `enterText`, …) and no debug-only E2E
   helpers (`store.seed`, `task.waitIdle`).

## Symptom

A live app's diff payload cannot be decoded by the MCP bridge, and an E2E test
driving the generated seam cannot act on the UI or seed deterministic state.

## Reproduction

1. Install a `zuraffa_ui`-backed hook and call `zfaXrayDiffJson('{}')`; the
   answer is the canonical `ZfaXrayDiff` map (optionally wrapped in `diff`).
2. Feed that answer to `XrayBridgeHandlers.diff()`.
3. Observed: `ZfaMisuseError` naming the missing `before` object.
   Expected: the diff decodes (added/removed/changed/moved).

## Suspected Code Paths

- `lib/src/mcp/xray_bridge/xray_bridge_handlers.dart:87` — `diff()` reads only
  `before`/`after` through `_node`.
- `lib/src/mcp/xray_bridge/xray_diff.dart:114` — `$XrayDiff` models
  added/removed/changed only; the canonical payload adds `enabled`/`moved`.
- `lib/src/app/xray_seam_factory.dart:152` — `_probes` is the single source of
  the registered extensions; it lists nine read-only entries.
- `lib/src/app/xray_state_emitter.dart:4` — `ZfaXrayUiHook` is the narrow
  tree/diff seam; it has no `act`/`query` operation.
- `lib/src/app/xray_test_client_emitter.dart:273` — `XrayTestClient` mirrors
  the probes; it has no typed UI/seeding/idle methods.

## Root Cause Hypothesis

High confidence. The bridge and the seam were written against an earlier
`zuraffa_ui` diff shape and a read-only X-Ray surface; the canonical payload
carries its assertion surface (`added`/`removed`/`changed`/`moved`) besides the
optional before/after roots, and the seam exposes no write-side or
deterministic-seeding probes for E2E tests.

## Proposed Remediation

**Preferred**: make `XrayBridgeHandlers.diff()` accept both wire shapes
(unwrapping an optional `diff` key, a canonical map or a canonical JSON
string), keeping `{before, after}` as the legacy path, and pin both shapes in
the handler tests. Extend `XraySeamFactory` with four probes
(`ext.zuraffa.ui.act`, `ext.zuraffa.ui.query`, `ext.zuraffa.store.seed`,
`ext.zuraffa.task.waitIdle`), each registered inside the install's `assert`
closure (`ZFA020`), backed by new `ZfaXrayUiHook.act`/`query` operations and a
`ZfaTaskRunner?` install binding, and expose the typed
`uiAct`/`uiQuery`/`seedStore`/`waitTaskIdle` methods on `XrayTestClient` so
both transports drive them.

**Files likely to change**:
- `lib/src/mcp/xray_bridge/xray_bridge_handlers.dart`
- `lib/src/app/xray_seam_factory.dart`
- `lib/src/app/xray_probe_emitter.dart`
- `lib/src/app/xray_state_emitter.dart`
- `lib/src/app/xray_extension_registrar_emitter.dart`
- `lib/src/app/xray_test_client_emitter.dart`
- `lib/src/app/xray_test_suite_emitter.dart`
- `lib/src/app/xray_test_fixtures.dart`
- their paired `test/app/xray_*_test.dart` files and
  `test/mcp/xray_bridge/xray_bridge_handlers_test.dart`

**Tests to add or update**:
- A handler test feeding the exact canonical `ZfaXrayDiff.debugJson()` payload
  (added/removed/changed/moved, with and without roots) and the wrapped
  `diff` form; the legacy `{before, after}` tests stay green.
- Emitter tests pinning the thirteen registered extensions, the four new
  probes, the new hook operations, the `ZfaTaskRunner` install binding and the
  four new client methods.
- The emitted E2E suite exercises the new probes (hook forwarding, seeding
  failure, idle drain, idle timeout, client methods) and the AOT probe keeps
  proving the release build tree-shakes the registrations.

## Risks & Considerations

- `ZfaXrayUiHook` gains members: a consumer implementing the generated
  interface must implement them (generated code, so regenerated on the next
  `zfa app`).
- The canonical `moved` list has no counterpart in `$XrayDiff`; it is folded
  into the bridge's change list as a position change rather than dropped.
- The new probes stay behind the same `assert` guard, so `ZFA020` and the
  release AOT probe must stay green.

## Open Questions

- None blocking: the issue body fixes the probe names, actions and acceptance
  criteria.
