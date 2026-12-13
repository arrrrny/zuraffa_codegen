## Summary

Convert 21 boundary-facing data contracts across 12 libraries to Zorphy v3 `@ZorphyValue` archetypes, so equality, `hashCode`, `copyWith`, patch, lenses and wire codecs come from Zorphy instead of hand-written implementations.

- Plugin / self-host IPC: `GeneratedFileSpec`, `ZfaPluginContract`, `ExternalPluginConfig`, `CapabilityDescriptor`, `WidgetBridgeDescriptor`, `Manifest`
- X-Ray MCP / VM bridge: `XrayTreeNode`, `XrayNodeChange`, `XrayDiff`, `XrayVmLibrary`, `XrayStoreQueryResult`, `XrayIntentOutcome`
- Proof, skew and app manifests: `ProofReceipt`, `ProofHeaderSkew`, `ProofHeaderSkewReport`, `StalenessReport`, `PackageManifest`, `AppTaskSpec`, `AppReactionSpec`, `AppRouteSpec`, `UiNodeContract`, `ZfaPackageEntry`

Legacy JSON shapes stay available as extensions (`toPluginJson`, `toToolJson`, `fromJson` helpers), so external consumers see no wire change. Ephemeral compiler IR, `code_builder` AST holders, `GraphQLType` and private helper records remain hand-written.

## Changes

- 12 hand-written sources converted, plus 12 generated `.zorphy.dart` parts (`zorphy build` / `build_runner`).
- 12 generated contract test suites under `test/contracts/src/**`, and 7 paired tests updated for the generated surface.
- `Manifest._listEquals` / `_mapEquals` and other hand-maintained collection equality implementations removed; derived symbol lists moved to the `ManifestSymbols` extension.
- Constructors of `AppTaskSpec`, `AppReactionSpec`, `AppRouteSpec` and `ExternalPluginConfig` renamed so Zorphy mirrors the unnamed constructor.

## Verification

- `dart analyze --fatal-infos` → clean.
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every hand-written source has a paired asserting test.
- `dart test -j 2` → 2804 passed, 1 skipped, 10 failed. All 10 failures reproduce on untouched `master` at `48bc0df`:
  - `test/app/app_compiles_clean_test.dart` (3) + `test/app/zik_zak_spike_acceptance_test.dart` (1): fixture `pub get` conflict `sqlite3 ^2.9.0` vs `^3.0.0`.
  - `test/plugins/usecase/usecase_compiles_clean_test.dart` (4): pre-existing emitted-code analyze failures.
  - `test/mcp/zfa_mcp_server_protocol_test.dart` (1): recorded MCP session golden drifts at byte 9212 on master too.
  - `test/dda/durable_task_compiles_clean_test.dart` (1): `override_on_non_overriding_member` warning in emitted code, identical on master.
- Every converted source is already in a mutation scope manifest or `mutation-scope-exempt.txt`; no new hand-written `lib/` source was added.

Assessment: `.specify/chores/zorphy-wave1-conversions/assessment.md`
Implementation record: `.specify/chores/zorphy-wave1-conversions/implement.md`

## Deviations

- `ZfaLayerSpec`, `VerifyResult`, `StalenessProbeResult`, `XrayStoreRecord` and the `AppManifest` reader stay hand-written: `Object?` keys / all-nullable shapes have no generated wire codec, or they are not boundary types.
- The `FileOperation` data/I-O split is deferred to a separate change.

Closes #609.
