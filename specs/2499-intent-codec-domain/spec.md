# Feature Specification: Normalize a doubled domain segment in a durable-referenced single-intent reaction codec path

**Created**: 2026-12-31

**Status**: Draft

**Input**: User description: "Fix issue #2499 in arrrrny/zuraffa_codegen: when a durable task (dda.durable in a zfa make chain) takes an intent declared in a single-intent *_intent.dart file as its input, the generated reaction-intent codec imports that intent with a doubled `domain` path segment (`lib/src/domain/domain/intents/place_order_intent.dart`), so `dart run build_runner build` fails with AssetNotFoundException. Normalize the intent path (collapse duplicate `domain` segments / resolve the intent's real library path) before building the codec's package URI, in the durable-spec resolution that feeds entity_plugin's codec root."

## User Scenarios & Testing

### User Story 1 - Durable task over a single-intent intent generates a compiling consumer (Priority: P1)

A consumer generates an intent in its own single-intent `*_intent.dart` file and a durable task whose input is that intent. After `zfa make` and `dart run build_runner build`, the generated reaction-intent codec must import the intent at the real (non-doubled) path and the consumer must compile.

**Why this priority**: the build currently fails with AssetNotFoundException; this is the reported defect.

**Independent Test**: build a consumer with a `dda.durable` step whose input is a single-intent intent, run `zfa make` + `build_runner`, and confirm the codec imports the intent at the correct path and the build succeeds.

**Acceptance Scenarios**:
1. **Given** a single-intent `*_intent.dart` intent and a durable task over it, **When** `zfa make` emits the reaction codec, **Then** the codec imports the intent at the correct (non-doubled) path.
2. **Given** the same chain, **When** `dart run build_runner build` runs, **Then** it succeeds (no AssetNotFoundException).

### User Story 2 - Multi-intent and non-durable cases are unaffected (Priority: P2)

A multi-intent intent file with a durable step, and an intent with no durable step, must keep importing the intent correctly (no regression).

**Independent Test**: run the multi-intent + durable and intent-only chains and confirm correct imports and green builds.

**Acceptance Scenarios**:
1. **Given** a multi-intent intent file + durable step, **When** the codec is emitted, **Then** it imports the intent correctly.
2. **Given** an intent with no durable step, **When** the codec is emitted, **Then** it imports the intent correctly.

### Edge Cases

- An intent path that is already correct (single `domain`) must be emitted byte-identically (the normalization is a no-op for healthy input).
- An entity-rooted library (no reaction codec) must keep its path unchanged.

## Requirements

### Functional Requirements

- **FR-001**: The entity plugin must collapse a duplicated `domain` segment in an intent-rooted library path before emitting the intent library and its reaction codec, so a doubled path from a durable resolution produces the correct single-domain output.
- **FR-002**: The reaction codec's import of the intent must be built from the normalized intent path.
- **FR-003**: Correct (single-domain) paths and entity-rooted libraries must be emitted unchanged (no regression, byte-identical for healthy input).

### Key Entities

- **Intent library path**: the `lib/.../intents/<name>_intent.dart` path of an intent family root; may arrive with a duplicated `domain` segment when referenced through a durable task.
- **Reaction-intent codec**: the generated `lib/src/data/reaction/<root>_reaction_intent_codec.dart` that imports the intent family.

## Success Criteria

- **SC-001**: A `zfa make` chain with a `dda.durable` step over a single-intent intent emits a reaction codec importing the intent at the correct (non-doubled) path, and `dart run build_runner build` passes.
- **SC-002**: Multi-intent + durable and non-durable cases keep importing correctly (no regression).
- **SC-003**: A unit regression test feeds a doubled intent path to the entity plugin and asserts the corrected single-domain library + codec import, failing before the fix and passing after.

## Assumptions

- The doubling enters the entity plugin's codec root as a doubled intent path (the durable-spec resolution the issue names); the entity plugin normalizes it at the codec root.
- The fix is a no-op for correct paths, so healthy consumers are unaffected.

## Edge Cases

- Empty/absent path: not applicable (a path is always present for an emitted intent).
- Entity-rooted libraries: no codec, path unchanged.
