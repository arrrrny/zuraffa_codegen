# Chore Implementation: Convert Wave 1 boundary contracts to Zorphy archetypes

- **Slug**: zorphy-wave1-conversions
- **Implemented**: 2026-12-13
- **Assessment**: ./assessment.md
- **Status**: applied

## Summary

Converted 21 boundary-facing data contracts across 12 libraries from hand-written
`@immutable` classes to Zorphy v3 `@ZorphyValue` archetypes, so `==`, `hashCode`,
`copyWith`, patch, lenses and wire codecs are generated instead of hand-maintained.
Legacy JSON shapes stay available as extensions (`toPluginJson`, `toToolJson`,
`fromJson` helpers), so external consumers see no wire change. Ephemeral compiler IR,
`code_builder` AST holders, `GraphQLType` and private helper records stay hand-written.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/core/plugin_system/zfa_plugin_contract.dart` | modified | `GeneratedFileSpec`, `ZfaPluginContract` → `@ZorphyValue`; legacy JSON under `toPluginJson` |
| `lib/src/core/plugin_system/external_plugin_loader.dart` | modified | `ExternalPluginConfig` → `@ZorphyValue`; constructor renamed, legacy JSON under `externalPluginConfigFromJson` |
| `lib/src/self_host/manifest_reader.dart` | modified | `CapabilityDescriptor`, `WidgetBridgeDescriptor`, `Manifest` → `@ZorphyValue`; derived symbol lists in `ManifestSymbols` extension; `_listEquals`/`_mapEquals` removed |
| `lib/src/mcp/xray_bridge/xray_diff.dart` | modified | `XrayTreeNode`, `XrayNodeChange`, `XrayDiff` → `@ZorphyValue` |
| `lib/src/mcp/xray_vm_bridge.dart` | modified | `XrayVmLibrary`, `XrayStoreQueryResult`, `XrayIntentOutcome` → `@ZorphyValue`; `XrayStoreRecord` kept hand-written (`Object?` key has no wire codec) |
| `lib/src/proof/proof_chain_runner.dart` | modified | `ProofReceipt` → `@ZorphyValue`; `proofReceiptFromJson` extension |
| `lib/src/cli/proof_header_skew.dart` | modified | `ProofHeaderSkew`, `ProofHeaderSkewReport` → `@ZorphyValue` |
| `lib/src/cli/binary_staleness.dart` | modified | `StalenessReport` → `@ZorphyValue`; `StalenessProbeResult` kept hand-written (all-nullable, no generated codec) |
| `lib/src/app/zfa_json.dart` | modified | `PackageManifest` → `@ZorphyValue`; legacy JSON under `packageManifestFromJson` |
| `lib/src/app/app_manifest.dart` | modified | `AppTaskSpec`, `AppReactionSpec`, `AppRouteSpec` → `@ZorphyValue`; constructors renamed so Zorphy mirrors the unnamed constructor; `AppManifest` reader kept hand-written |
| `lib/src/plugins/skin/vocabulary/ui_node_registry.dart` | modified | `UiNodeContract` → `@ZorphyValue`; lookups generated |
| `lib/src/skew/package_config_reader.dart` | modified | `ZfaPackageEntry` → `@ZorphyValue` |
| `lib/src/cli/app_command.dart`, `lib/src/mcp/zfa_mcp_server.dart`, `lib/src/mcp/capabilities/xray_capability.dart`, `lib/src/mcp/xray_bridge/xray_bridge_handlers.dart` | modified | call sites updated for renamed constructors / generated field surface |
| `lib/src/**/*.zorphy.dart` (12 files) | added | generated parts from `zorphy build` / `build_runner` |
| `test/contracts/src/**/*_zorphy_contract_test.dart` (12 files) | added | generated Zorphy contract suites |
| `test/app/zfa_json_test.dart`, `test/cli/proof_header_skew_test.dart`, `test/core/plugin_system/external_plugin_loader_test.dart`, `test/core/plugin_system/zfa_plugin_contract_test.dart`, `test/mcp/xray_bridge/xray_diff_test.dart`, `test/mcp/xray_bridge_test.dart`, `test/mcp/xray_vm_bridge_test.dart` | modified | paired tests updated for the generated surface |
| `.specify/chores/zorphy-wave1-conversions/{assessment,issue,implement,pr-body}.md` | added | chore records |

## Verification

- `dart analyze --fatal-infos` → clean across the repo.
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every hand-written source has a paired asserting test.
- `dart test -j 2` → 2804 passed, 1 skipped, 10 failed. Every failure reproduces on the untouched `master` checkout at `48bc0df`:
  - `test/app/app_compiles_clean_test.dart` (3) and `test/app/zik_zak_spike_acceptance_test.dart` (1): fixture `pub get` fails on `sqlite3 ^2.9.0` (zuraffa path) vs `^3.0.0` (fixture).
  - `test/plugins/usecase/usecase_compiles_clean_test.dart` (4): pre-existing emitted-code analyze failures.
  - `test/mcp/zfa_mcp_server_protocol_test.dart` (1): recorded MCP session golden drifts at byte 9212 on master too.
  - `test/dda/durable_task_compiles_clean_test.dart` (1): `override_on_non_overriding_member` warning in emitted code, identical on master.
- Mutation scope: every converted source is already listed in `mutation-scope.xml`, a secondary manifest, or `mutation-scope-exempt.txt`; no new hand-written `lib/` source was added, so no scope edit is required.

## Deviations from Assessment

- `ZfaLayerSpec`, `VerifyResult`, `StalenessProbeResult`, `XrayStoreRecord` and the large `AppManifest` reader were left hand-written: they need a field shape the generated codec cannot represent (`Object?` keys, all-nullable records), carry a defaulted constructor read by a barrel factory, or are not boundary types. The assessment listed them as Wave 1 targets; the shape check overrode it.
- `FileOperation` data/I-O split was not included: it changes transaction semantics and the assessment itself scoped it as a separate change.

## Follow-ups

- Wave 2 (recursive tree specs such as `RouteSpec`, `UiNode`, `DecoratorAST`) remains for a later chore.
- Re-record the MCP session golden and fix the sqlite3 fixture constraint on master in separate PRs.
