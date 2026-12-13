# Chore Assessment: Zorphy Wave 1 conversions

- **Slug**: zorphy-wave1-conversions
- **Created**: 2026-12-13
- **Source**: pasted text (session report + Wave 1 matrix)
- **Verdict**: in scope
- **Size**: large

## Report (summarized)

Convert the Wave 1 wire/IPC/manifest/proof data contracts in
`zuraffa_codegen/lib/src` to Zorphy v3 archetypes (`@ZorphyValue`, and
`@ZorphyEntity` where a principal key exists), keeping ephemeral compiler IR
hand-written. Wave 1 targets:

- **Plugin/self-host IPC**: `ZfaPluginContract`, `GeneratedFileSpec`,
  `ExternalPluginConfig`, `Manifest`, `ZfaLayerSpec`, `CapabilityDescriptor`,
  `WidgetBridgeDescriptor`, `ZfaPackageEntry`.
- **X-Ray MCP/VM bridge**: `XrayTreeNode`, `XrayNodeChange`, `XrayDiff`,
  `XrayVmLibrary`, `XrayStoreRecord`, `XrayStoreQueryResult`, `XrayIntentOutcome`.
- **Proof, skew and app manifests**: `ProofReceipt`, `ProofHeaderSkew`,
  `ProofHeaderSkewReport`, `VerifyResult`, `StalenessReport`,
  `StalenessProbeResult`, `PackageManifest`, `AppManifest`, `AppTaskSpec`,
  `AppReactionSpec`, `AppRouteSpec`, `UiNodeContract`.
- **`FileOperation` data/I-O split** (separate change): the seven state fields
  become a Zorphy value; `detectConflict` / `apply` / `rollback` move to the
  transaction executor.

## Summary

Replace hand-rolled equality, JSON codecs and `copyWith` on boundary-facing data
contracts with Zorphy's generated value surface (`fromTrusted`, `==`,
`hashCode`, `toString`, `copyWith`, patch, lenses, `fromWire`/`toWire`,
`Fields`). This is a chore: it is a maintenance/refactor of internal
representation with no new user-facing capability. Ephemeral compiler IR,
`code_builder` AST holders, `GraphQLType` and private helper records stay
hand-written.

## Constitution Check

No `.specify/constitution.md` exists. The repository `AGENTS.md` is the
governing contract and the chore honors it:

- Rule 7 (wire/persistence types are Zorphy archetypes) is the direct
  motivation for the boundary-facing group.
- Rule 12: archetypes are scaffolded with the `zorphy` CLI and emitted with
  `zorphy build` / `build_runner`; generated parts are never hand-edited.
- Rule 11: every converted source keeps its paired `test/**/<file>_test.dart`,
  plus the generated contract suite from `zorphy:zorphy_contract_test`.
- Rule 3: deterministic output; no timestamps or hash-order iteration.
- Rule 8: no `Impl` suffix; generated names keep their role names.
- Mutation gate: converted sources already in a scope manifest stay there;
  newly promoted sources are added to a manifest or to
  `mutation-scope-exempt.txt` with a reason in the same PR.

## Affected Paths

- `lib/src/core/plugin_system/zfa_plugin_contract.dart` (GeneratedFileSpec, ZfaPluginContract)
- `lib/src/core/plugin_system/external_plugin_loader.dart` (ExternalPluginConfig)
- `lib/src/self_host/manifest_reader.dart` (CapabilityDescriptor, WidgetBridgeDescriptor, Manifest)
- `lib/src/self_host/zfa_layer_spec.dart` (ZfaLayerSpec)
- `lib/src/self_host/self_host_verifier.dart` (VerifyResult)
- `lib/src/skew/package_config_reader.dart` (ZfaPackageEntry)
- `lib/src/mcp/xray_bridge/xray_diff.dart` (XrayTreeNode, XrayNodeChange, XrayDiff)
- `lib/src/mcp/xray_vm_bridge.dart` (XrayVmLibrary, XrayStoreRecord, XrayStoreQueryResult, XrayIntentOutcome)
- `lib/src/proof/proof_chain_runner.dart` (ProofReceipt)
- `lib/src/cli/proof_header_skew.dart` (ProofHeaderSkew, ProofHeaderSkewReport)
- `lib/src/cli/binary_staleness.dart` (StalenessReport, StalenessProbeResult)
- `lib/src/app/zfa_json.dart` (PackageManifest)
- `lib/src/app/app_manifest.dart` (AppManifest, AppTaskSpec, AppReactionSpec, AppRouteSpec)
- `lib/src/plugins/skin/vocabulary/ui_node_registry.dart` (UiNodeContract)
- `lib/src/core/transaction/file_operation.dart` (FileOperation split)
- every consumer and paired test of the above (roughly 230 constructor sites
  across `lib/` and `test/`)

## Proposed Approach

**Preferred**: convert in four ordered groups, each group landed only when its
suites are green:

1. **Plugin/IPC contracts** (`GeneratedFileSpec`, `ZfaPluginContract`,
   `ExternalPluginConfig`, `ZfaPackageEntry`) plus the `FileOperation` split.
2. **X-Ray bridge records** (`Xray*`).
3. **Manifests and self-host descriptors** (`Manifest`, `CapabilityDescriptor`,
   `WidgetBridgeDescriptor`, `ZfaLayerSpec`, `VerifyResult`, `PackageManifest`,
   `AppManifest`, `AppTaskSpec`, `AppReactionSpec`, `AppRouteSpec`,
   `UiNodeContract`).
4. **Proof/skew verdicts** (`ProofReceipt`, `ProofHeaderSkew`,
   `ProofHeaderSkewReport`, `StalenessReport`, `StalenessProbeResult`).

Per converted class:

- Rewrite the declaration as an abstract `$Name` spec carrying one
  `@ZorphyValue()` (or `@ZorphyEntity(principalKey: #field)`) annotation and a
  `part '<library>.zorphy.dart';` directive.
- Delete hand-written `==`, `hashCode`, `toString`, `copyWith`, `toJson` and
  `fromJson`; the generated sibling owns them. Where an external consumer needs
  the old JSON spelling, add a thin extension `toJson() => toWire()` instead of
  keeping a second codec.
- Move derived getters and lookups to extensions on the generated class.
- Migrate construction sites to `Name.fromTrusted(...)` (named arguments; the
  old positional constructors become named).
- Regenerate parts with `dart run build_runner build --delete-conflicting-outputs`
  and commit the emitted `*.zorphy.dart` parts and contract tests.

**Alternatives**:
- Convert only the classes with hand-written equality/JSON (smaller PR, less
  churn) and defer pure records. Trade-off: leaves the Wave 1 list half done and
  the boundary types inconsistent.
- Keep `toJson` as the primary API by hand and add Zorphy only for equality.
  Trade-off: keeps two representations of the same value, the drift rule 7
  exists to stop.

**Paths likely to change**: the files above plus their consumers under
`lib/src/**` and paired tests under `test/**`, `mutation-scope*.xml` /
`mutation-scope-exempt.txt` if a source is newly promoted.

**Verification to run**:
- `dart analyze --fatal-infos`
- `dart test test/core test/mcp test/proof test/self_host test/app test/skew test/graphql test/cli` (targeted first, then the full suite)
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all`
- `dart run build_runner build --delete-conflicting-outputs` (must produce no
  diff after the committed generation)

## Risks & Considerations

- **API breakage**: `Name(...)` becomes `Name.fromTrusted(...)`; `toJson` /
  `fromJson` become `toWire` / `fromWire` (`BoundaryOk` / `BoundaryErr`). Every
  call site and test fixture must move in the same PR.
- **Wire-shape change**: Zorphy envelopes may add `schemaVersion` and a
  discriminator. External plugin JSON and the MCP tool wire are versioned
  contracts; a shape change needs compatibility handling.
- **Generated-code volume**: each converted class emits a full value part
  (copyWith, patch, lenses, codecs, Fields). This increases build time inside
  the generator; the chore exists to pay that only on boundary types.
- **Mutation gate**: new generated parts are exempt, but converted hand-written
  sources must remain covered by the same paired suite; a source that loses
  hand-written branches changes the survivor set.
- **Test fixtures**: `test/fixtures/**` may construct these types and must be
  migrated with the rest.

## Open Questions

- [NEEDS CLARIFICATION: whether the external plugin JSON wire may change shape
  in this chore or must stay byte-compatible via an extension.]
