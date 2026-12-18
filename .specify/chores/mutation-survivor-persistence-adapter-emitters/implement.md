# Chore Implementation: pin the survivors in `lib/src/self_host/persistence_adapter_emitters.dart`

- **Slug**: mutation-survivor-persistence-adapter-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/persistence_adapter_emitters.dart` | modified | Source-shape fix: the adapter's member list moved out of the `methods.addAll([...])` cascade into `_adapterMethods`, so the emitted statement no longer ends in a `);` the bogus `builtin.function.arg3` match can latch onto. The emitted persistence tree is byte-identical before and after. |

## Verification

- the survivor's matched text is gone from the source, so the mutant no longer exists
- `PersistenceFactory.emit` output diffed before/after: byte-identical
- `test/self_host/persistence_adapter_emitters_test.dart` green

## Deviations from Assessment

None.
