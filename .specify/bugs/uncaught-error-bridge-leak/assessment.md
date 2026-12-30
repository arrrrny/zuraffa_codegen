# Bug Assessment: FlutterUncaughtErrorBridge leaks disposed handler on out-of-order dispose

- **Slug**: uncaught-error-bridge-leak
- **Created**: 2026-12-27T14:30:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1967 (verbatim body inlined in the pool brief; one bot comment, no human narrowing)
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Nested `FlutterUncaughtErrorBridge` widgets disposed out of order (an inner bridge reparented via `GlobalKey` while the outer unmounts) leave `FlutterError.onError` / `PlatformDispatcher.instance.onError` permanently pointing at the **disposed outer** bridge's handler. The disposed outer's `onFailure` is then invoked on an unmounted `State`. The same linked-handler pattern exists in `ZfaFlightRecorderTrigger`.

Expected: after all bridges unmount (any order), both globals are restored verbatim to the pre-mount handlers and a disposed bridge never forwards again.
Actual: the emitted `dispose` restores only when `identical(current, _installed)`; a non-head bridge that disposes first skips restoration, and the still-mounted child later restores the disposed parent's closure.

## Symptom

Out-of-order (non-head-first) dispose of nested error bridges permanently re-points `FlutterError.onError` / `PlatformDispatcher.instance.onError` at a disposed `State`, so `onFailure` runs after unmount and the original handler is never restored.

## Reproduction

1. Mount `FlutterUncaughtErrorBridge(key: outerKey, child: FlutterUncaughtErrorBridge(key: innerKey, child: ...))`.
2. Reparent: remove the outer, keeping the inner mounted (same `GlobalKey`).
3. Unmount the inner.
4. Assert `FlutterError.onError` is `identical` to the pre-mount handler — fails on the current tree.

## Suspected Code Paths

- `lib/src/self_host/flutter_bridge_platform.dart` — `_uncaughtErrorBridge()` emits `FlutterUncaughtErrorBridge` + `_FlutterUncaughtErrorBridgeState` with the buggy save-previous/restore-if-`identical` pattern. Golden: `test/self_host/fixtures/bridges/FlutterUncaughtErrorBridge.golden`.
  - Note: the issue's finding path `lib/src/bridges/flutter_uncaught_error_bridge.dart` does not exist on `master` (stale); the emitter is `lib/src/self_host/flutter_bridge_platform.dart` and the runtime lives in emitted `zuraffa_flutter` output.
- `lib/src/self_host/flutter_bridge_resilience.dart` — `_flightRecorderTrigger()` emits `ZfaFlightRecorderTrigger` with the same buggy pattern. Golden: `test/self_host/fixtures/bridges/ZfaFlightRecorderTrigger.golden`.
- `lib/src/self_host/flutter_bridges.dart` — manifest mapping (`'FlutterUncaughtErrorBridge' => _uncaughtErrorBridge()`).
- `lib/src/self_host/flutter_bridge_test_suites.dart` — generated companion smoke test for the bridge (the regression test extends this).

## Root Cause Hypothesis

High confidence. Each bridge `State` saves the handler current before it installs and restores it on dispose only if it is still the installed head. With nested bridges the inner installs last and becomes the head; when the outer (not the head) disposes first it skips restoration, but the inner's captured predecessor still points at the disposed outer's closure. When the inner later disposes it restores that disposed closure — permanent leak, and the disposed outer's `onFailure` fires on an unmounted widget. The per-bridge save/restore model cannot represent "skip a disposed bridge in the middle of the chain"; it needs chain management (a live list of installed handlers, or a dispatcher that walks only live entries).

## Proposed Remediation

**Preferred**: replace the per-bridge save/restore in both emitted bridges with a small shared handler chain inside each emitted library:
- A static list of live forwarding entries (bridge id + its `onFailure` forwarder) and a single installed dispatcher per global (`FlutterError.onError`, `PlatformDispatcher.instance.onError`).
- `initState`: register the entry, install the dispatcher once, capture the pre-mount global on first install.
- `dispose`: unregister the entry; if the global still points at the dispatcher and the list is now empty, restore the captured pre-mount handler verbatim (identity-equal to the original).
- The dispatcher calls every live entry's forwarder (most-recently-installed first, matching the old chain order) and then the pre-mount handler.
This makes a disposed bridge un-register immediately (never forwarded) and restores the exact original instance once nothing is mounted, under any dispose order.

**Alternatives**:
- Linked list of "active" links with an `active` flag and splice-on-dispose — smaller emitted diff, but the dispose path must walk past inactive links to restore the original; more subtle to generate and test.
- Per-bridge chain-at-install only — does NOT fix the outer-disposes-first case (the child captured the disposed parent as predecessor); rejected.

**Files likely to change**:
- `lib/src/self_host/flutter_bridge_platform.dart` (emitter for `FlutterUncaughtErrorBridge`)
- `lib/src/self_host/flutter_bridge_resilience.dart` (emitter for `ZfaFlightRecorderTrigger`)
- `lib/src/self_host/flutter_bridge_test_suites.dart` (generated regression test with the `GlobalKey` reparenting repro)
- `test/self_host/fixtures/bridges/FlutterUncaughtErrorBridge.golden`, `..._test.golden`, `ZfaFlightRecorderTrigger.golden` (emitted-output pins)

**Tests to add or update**:
- Generated widget test: nested bridges, outer disposed first via `GlobalKey` reparenting, then inner unmounted; assert `FlutterError.onError` and `PlatformDispatcher.instance.onError` are `identical` to the pre-mount handlers, and that after the outer dispose an error reaches the inner (and not the disposed outer's `onFailure`).
- Runtime fail-then-pass: run the generated test against the buggy `zuraffa_flutter` (fails) and against the emitter-re-emitted fixed `zuraffa_flutter` (passes).

## Risks & Considerations

- The emitted library gains shared mutable statics (chain list + dispatchers). Output must stay deterministic (no timestamps/paths/order-dependent iteration — iterate a copy or in fixed order).
- Generated code must pass `dart analyze --fatal-infos` and compile against real `zuraffa_core`/`flutter` (compiles-clean gate).
- `ZfaFlightRecorderTrigger` behavior must be unchanged while mounted (records + forwards); only the dispose/restore path changes.
- The repo rule "no hand-written `lib/` in Layer 3 — fix the generator" means the fix is in the emitters, not the golden or a runtime copy.

## Open Questions

- [NEEDS CLARIFICATION: none — the issue's acceptance criteria are concrete and the repro is given.]
