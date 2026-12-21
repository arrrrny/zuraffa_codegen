# Feature Specification: Browser RPC capability availability API

**Feature Branch**: `feat/issue-1305`

**Created**: 2026-12-20

**Status**: Draft

**Input**: User description: "browser_rpc emitter cannot reproduce the checked-in availability API (CapabilitySet.availability / capabilitySet())" — arrrrny/zuraffa_codegen#1305

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Re-emitting the browser RPC seam keeps the availability API (Priority: P1)

A maintainer of a consuming package that ships the browser RPC seam regenerates its
generated libraries from a browser RPC declaration. Today a re-emit silently deletes a
working availability API that the consuming package's dispatcher and contract suite
call. After this feature, a re-emit reproduces that API, so the consumer can pick up
unrelated emitter fixes without losing behavior it depends on.

**Why this priority**: This is the entire finding. Without it the consumer cannot
re-emit at all, and every future browser RPC emitter fix stays unreachable.

**Independent Test**: Emit the browser RPC libraries for one declaration, then assert
the emitted client declares the availability enum and the `CapabilitySet` availability
members, the catalog exposes the capability-aware `capabilitySet(...)`, and the emitted
contract suite passes.

**Acceptance Scenarios**:

1. **Given** one browser RPC declaration, **When** the client library is emitted, **Then** it declares an availability enum with `supported`, `unsupportedOnPlatform` and `notOnThisTransport`, and `CapabilitySet` exposes `transport`, `platform`, `availability` and `availabilityOf(...)`.
2. **Given** a catalog and a transport providing a set of requirement tokens, **When** `capabilitySet(version:, transport:, provided:)` is called, **Then** descriptors are visited in catalog order: each descriptor whose requirements are all in the accumulated token set is marked `supported` and joins it together with its own requirements, every other descriptor is marked `unsupportedOnPlatform` and stays out of the advertised set, and the transport token is always advertised. The derivation is one pass, so it is order-sensitive exactly like the compatibility target: a descriptor requiring a capability advertised only by a *later* descriptor is marked `unsupportedOnPlatform`.
3. **Given** an explicit availability override for a descriptor, **When** `capabilitySet` is called, **Then** a non-`supported` override wins over the derived verdict, while an explicit `supported` override never advertises a descriptor whose requirements are missing.
4. **Given** a capability set carrying transport, platform and availability, **When** it is encoded and decoded through the wire codec, **Then** the values round-trip and an unknown wire name is dropped instead of throwing.
5. **Given** two capability sets, **When** they are unioned or intersected, **Then** transport, platform and availability combine with documented precedence: first non-null transport, first non-empty platform, merged availability for union, matching-only availability for intersection.
6. **Given** a capability set marking a descriptor `notOnThisTransport`, **When** the dispatcher receives a request for it, **Then** it answers an unsupported-capability error naming the verdict, even when every requirement token is provided.

### Edge Cases

- An empty platform is omitted from the wire rather than encoded as an empty string.
- An unknown transport or availability name in wire input leaves the field unset/dropped, never throws.
- An availability entry for a descriptor the catalog does not declare is preserved on the set and simply ignored by the catalog.
- Intersecting sets whose availability entries disagree drops the disagreeing entry.
- Unioning a set with a null transport keeps the other set's transport.
- Descriptor order decides a dependency advertised only by a later descriptor: the earlier descriptor is `unsupportedOnPlatform`, because the loop is one pass over the catalog (the target's own shape) and never recomputes a closure.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The emitted client library MUST declare an availability enum carrying exactly `supported`, `unsupportedOnPlatform` and `notOnThisTransport`.
- **FR-002**: `CapabilitySet` MUST expose a nullable transport, a platform string defaulting to empty, an availability map keyed by capability name, and an `availabilityOf(capability)` accessor.
- **FR-003**: `CapabilitySet.contains(capability)` MUST resolve an advertised operation through its availability verdict when one is declared, and fall back to the advertised capability set for a bare requirement token.
- **FR-004**: The `CapabilitySet` wire codec MUST encode transport and platform only when present/non-empty, encode availability only when non-empty, and decode names tolerantly (unknown names dropped).
- **FR-005**: `CapabilitySet.union` and `CapabilitySet.intersect` MUST carry the new fields with the precedence stated in the acceptance scenarios.
- **FR-006**: `BrowserRpcCatalog.capabilitySet` MUST accept version, transport, platform, provided tokens and explicit availability overrides, derive one verdict per descriptor in a single catalog-order pass (a descriptor sees only the provided tokens, the transport token and the descriptors before it), and return a `CapabilitySet` carrying the resolved map.
- **FR-007**: The generated contract suite MUST keep compiling against the widened `CapabilitySet` constructor and must exercise the availability verdicts: a reduced-provided set proving the `unsupportedOnPlatform` branch, both override shapes, the dispatcher refusal of an unavailable capability, the wire round-trip with tolerant decoding, and `union`/`intersect` precedence.
- **FR-008**: The emitted dispatcher MUST refuse a request whose capability carries a non-`supported` availability verdict, naming the verdict in the error details, before it checks the descriptor's requirement tokens.
- **FR-009**: Emission MUST stay deterministic and 100% `package:code_builder`; the same declaration yields byte-identical output.

### Key Entities

- **CapabilityAvailability**: A three-state verdict for one capability on one transport.
- **CapabilitySet**: The versioned answer to "what can this transport do here": transport, platform, advertised capabilities, and the per-capability verdict map.
- **CapabilityDescriptor**: One advertised operation with the requirement tokens it needs.
- **Catalog**: The descriptor registry that derives a capability set for a transport.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Re-emitting a browser RPC declaration declares every availability symbol the checked-in consumer file carries (same symbol list, verified by grep parity).
- **SC-002**: The emitted libraries compile with zero analyzer findings against the resolved kernel dependency.
- **SC-003**: The emitted contract suite passes for both selected transports.
- **SC-004**: Two emissions of the same declaration are byte-identical.

## Assumptions

- Resolution direction 1 from the issue is chosen: restore the availability API in the emitter. The consuming package cannot edit generated code, and this repository's rule is to fix the generator instead of hand-writing generated output.
- The checked-in generated files at arrrrny/zuraffa_browser_core `ac30b22e` are the compatibility target for names and semantics.
- No descriptor schema change is needed: availability is derived from existing required capabilities plus caller overrides.
- The consumer migration alternative (direction 2) is out of scope for this repository.
