# Workaround: durable-dda-make-fs

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/2470
- **Related**: https://github.com/arrrrny/zuraffa_codegen/issues/2499
- **Source**: `scripts/consumer_fixtures/durable_sqlite/` (zuraffa_codegen master, `feat/issue-2082`)
- **Status**: active

## Why

Two things had to be true for a durable slice to compile through `zfa make`:

1. **The durable input must be a `ZorphyIntentBase`.**
   `ZfaDurableUseCase<I extends ZorphyIntentBase, O>` — an entity
   (`ZorphyEntityBase`) is not an intent, so using the generated `Order` as the task
   *input* is a type error regardless of imports. The correct shape is an intent as
   input and the entity as output (`O` is unbounded).
2. **The make-path emitter drops/perturbs cross-file type imports** (#2470):
   `plugin_from_step_wiring.dart:145` builds `DurableDdaPlugin` without the session
   filesystem, so `_typeImportsFor`'s `TypeImportResolver` is null and types resolve
   to the source file (`durable_dda_plugin_readers.dart:264`, `?? sourceUri`); the
   emitted use case imports only the declaration. The direct DDA path passes the
   filesystem (`plugin_discovery.dart:39`) — a wiring asymmetry, not an emitter defect.

Issue #2082's slice needs a durable use case in the compiled-consumer fixture. The
fixture keeps the faithful intent-input/entity-output shape and re-exports both from
the declaration so the emitted use case (which imports only the declaration, per
#2470) resolves them. A separate edge bug (#2499) doubles the `domain` segment in the
reaction-codec/usecase import when a **single-intent `*_intent.dart` file** backs a
durable task; this fixture uses the multi-intent house pattern (like the `ui` fixture)
to avoid triggering it.

## What

- `scripts/consumer_fixtures/durable_sqlite/chain.yaml`: a `PlaceOrderIntent` in a
  **multi-intent file** (`lib/src/domain/intents/place_orders.dart`, root
  `PlaceOrderIntent` + leaf `CancelOrderIntent`) plus the `Order` entity; the durable
  task takes the intent as input and the entity as output.
- `lib/src/domain/tasks/place_order.dart`: re-exports both the intent and the entity
  from the declaration (the #2470 workaround); the emitted use case imports this
  file and resolves both types through the re-exports.
- Inline marker at the workaround site:
  `WORKAROUND(durable-dda-make-fs): https://github.com/arrrrny/zuraffa_codegen/issues/2470`.

## Proper implementation plan

1. Land #2470: thread the resolution filesystem into `DurableDdaPlugin` in the make
   wiring (`plugin_from_step_wiring.dart` / `DdaMakePlugin`), matching
   `plugin_discovery.dart:39`.
2. Land #2499: normalize the intent path (collapse duplicated `domain` segments)
   before building the reaction-codec/usecase package URI for a durable-referenced
   single-intent file.
3. In the fixture, drop the re-exports and the `WORKAROUND(` marker and import the
   intent and entity directly.
4. Re-run `scripts/verify_consumer_fixtures.sh --fixture durable_sqlite` green.

## Exit criteria

- #2470 and #2499 are closed.
- `place_order.dart` imports the intent and entity directly with zero `WORKAROUND(`
  markers.
- `dart test test/release/consumer_fixtures_gate_test.dart` and
  `scripts/verify_consumer_fixtures.sh --fixture durable_sqlite` green.