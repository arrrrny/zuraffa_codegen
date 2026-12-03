Three of the built-in emitters do not describe application logic at all — they describe **the vocabulary an application is allowed to use**: which assets exist, which design tokens exist, and which message keys exist. The `skin`, `theme`, and `i18n` plugins turn a declaration (a `pubspec.yaml`, a token list, a locale file set) into a typed Dart surface, then turn the declaration back into a **gate** that fails the run when the tree and the declaration disagree. This page documents that system: the descriptor types that feed it, the naming and emission rules that make it deterministic, the `UiNode` contract vocabulary that sits alongside it, and the four independent verification layers that hold it in place.

## The Three Vocabularies at a Glance

Each vocabulary is a **pure function of one descriptor value to one `GenerationPlan`**. The descriptor lives in the pattern library, the plugin lives under `lib/src/plugins/<name>/`, and the emitted file paths are fixed constants rather than derived strings — which is what makes a re-run a byte-identical no-op instead of a diff.

```mermaid
graph TB
    subgraph DESCRIPTORS["Descriptor layer (core/builder/patterns)"]
        SS["SkinSpec<br/>declared / assets / fonts"]
        TS["ThemeSpec<br/>tokens: List&lt;PatternField&gt;"]
        IS["I18nSpec<br/>className / defaultLocale / messages"]
        UN["UiNode + UiNodeKind<br/>SemanticsRole"]
    end
    subgraph PLUGINS["Emitter plugins"]
        SP["SkinPlugin<br/>provides: assets"]
        TP["ThemePlugin<br/>provides: theme"]
        IP["I18nPlugin<br/>provides: i18n"]
        VX["VocabularySchemaExporter + CompositeScaffolder<br/>provides: ui"]
    end
    subgraph OUT["Emitted surface"]
        AA["lib/src/skin/app_assets.dart"]
        TH["lib/src/theme/zfa_theme_spec.dart<br/>lib/src/theme/theme_service.dart"]
        ST["lib/src/i18n/strings.dart<br/>lib/src/i18n/app_strings.dart"]
        VS["lib/src/skin/ui_vocabulary_schema.dart"]
    end
    SS --> SP --> AA
    TS --> TP --> TH
    IS --> IP --> ST
    UN --> VX --> VS
```

The prerequisite for reading the rest of this page is the plugin contract itself: `provides` / `dependsOn` capability declarations, `plan` returning `FileOperation`s, and `verify` returning a `ValidationResult` whose reasons are **collected rather than short-circuited**, so one run names every problem instead of the first. All three plugins declare empty `dependsOn` — a vocabulary is a leaf in the dependency graph, never a consumer of another plugin's output.

| Plugin | `id` | `provides` | Reads | Emits |
| --- | --- | --- | --- | --- |
| `SkinPlugin` | `skin` | `Capability.assets` | `pubspec.yaml` via the session `FileSystem` | `abstract final class AppAssets` |
| `ThemePlugin` | `theme` | `Capability.theme` | a `ThemeSpec` value | `@ZorphyValue $ZfaThemeSpec` + `ThemeService` + 2 providers |
| `I18nPlugin` | `i18n` | `Capability.i18n` | an `I18nSpec` + `assets/i18n/*.json` | `abstract interface class Strings` + `<App>Strings` |
| `VocabularySchemaExporter` | `skin.vocabulary` | `Capability.ui` | a `UiNodeRegistry` | `$UiNode` descriptors + `uiVocabulary` map |
| `CompositeScaffolder` | `skin.composite` | `Capability.ui` | a child `contractId` list | one composite surface class |

Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L34-L60) [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L28-L47) [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L41-L62) [capability.dart](lib/src/core/plugin_system/capability.dart#L25-L52) [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L5-L37)

## Descriptor-First: One Home for Every Token, Key, and Asset

The architectural rule across all three is that **the descriptor is the single source of truth and the plugin is a pure function of it**. `ThemeSpec` carries the ordered design tokens as `PatternField`s, each with an explicit Dart type string, so a token's type is declared rather than inferred; `I18nSpec` carries the ordered message set where each `I18nMessage` sets **exactly one** of `value` / `plural` / `gender`; `SkinSpec` is the only descriptor with a non-const constructor path, because it is *scanned* rather than authored. This is the same discipline the shared pattern library applies to every other emitter, and it is why the i18n and theme test suites can construct a spec inline and assert exact emitted substrings without any filesystem at all.

`SkinSpec` is deliberately three lists rather than one: `declared` keeps the raw pubspec entries, `assets` holds the resolved constants, and `fonts` the families. The separation exists because `verify` needs the **declaration** to detect a gap — a declared directory whose files have all been deleted expands to zero constants, and only the declaration can distinguish "missing asset" from "empty design system".

Sources: [theme_patterns.dart](lib/src/core/builder/patterns/theme_patterns.dart#L14-L26) [i18n_patterns.dart](lib/src/core/builder/patterns/i18n_patterns.dart#L11-L74) [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L152-L224) [common_patterns.dart](lib/src/core/builder/patterns/common_patterns.dart#L15-L28)

## Skin I: From pubspec Declaration to Typed Constants

The skin emitter's input is not a hand-written spec but the app's own manifest, read through the session's `FileSystem` abstraction — never `dart:io` directly — so the same scan runs against a real tree and an in-memory fixture. The scanner walks `flutter: assets:` and `flutter: fonts:`, normalizes separators, drops trailing slashes, and expands a directory entry (`- assets/icons/`) into one constant per file **sorted by path**, which makes the emitted member order a deterministic function of both the declaration and the tree.

```mermaid
flowchart LR
    A["pubspec.yaml"] --> B["_read + _parse<br/>SkinScanException on failure"]
    B --> C{"flutter: is a Map?"}
    C -- no --> D["const SkinSpec()<br/>empty but valid"]
    C -- yes --> E["assets entries"]
    E --> F["file → SkinAsset<br/>name via skinAssetConstantName"]
    E --> G["directory → sorted files<br/>_joinUnder re-roots path"]
    B --> H["fonts entries"]
    H --> I["SkinFont + declared font files"]
    F --> J["SkinSpec"]
    G --> J
    I --> J
    J --> K["emitAppAssets → AppAssets"]
```

Two failure modes are handled explicitly. A missing, unreadable, or non-map pubspec raises `SkinScanException` with a `fixHint`, because a silently empty `AppAssets` would turn every `AppAssets.x` reference in the consumer into a compile error instead of a red run here. And because a real filesystem resolves listed paths absolutely, `_joinUnder` re-roots each listed file under the declared directory so an absolute claim-stamp path can never leak into an emitted constant.

Sources: [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L1-L12) [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L44-L126) [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L173-L193) [file_system.dart](lib/src/core/context/file_system.dart#L13-L43)

## Skin II: Constant Naming, Reserved Words, and Collision Dedup

Constant names are derived, not configured. `skinAssetConstantName` drops the leading `assets/` segment, drops the last segment's extension, splits on every non-alphanumeric run, and lower-camel-cases the words — `assets/icons/arrow_left.svg` becomes `iconsArrowLeft`, `assets/images/logo.png` becomes `imagesLogo`. A font family goes through the same word splitter and is always suffixed `FontFamily`, so `Open Sans` becomes `openSansFontFamily`. Any name that is empty, digit-leading, or a Dart reserved word is prefixed with `asset`, which is what guarantees the emitted class always compiles regardless of what the pubspec names a file.

Because two distinct paths can derive the same identifier (`arrow_left.svg` and `arrow-left.svg` both yield `iconsArrowLeft`), and two `flutter: fonts:` entries may legally share a `family:`, the scanner threads a `usedNames` set through the whole scan and appends the first free ordinal on collision. The compiles-clean gate pins both cases by running `dart analyze` over an emitted `AppAssets` built from a colliding pubspec, which would otherwise fail with `duplicate_definition`.

Sources: [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L226-L285) [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L208-L217) [skin_compiles_clean_test.dart](test/plugins/skin/skin_compiles_clean_test.dart#L31-L55)

## Skin III: The Asset Verify Gate and the Golden Pin

`SkinPlugin.verify` closes the other half of "validated against pubspec": it re-scans the declaration and checks each entry against the tree — `exists` for a file, a non-empty recursive `list` for a directory — accumulating **one reason per gap** rather than throwing on the first. A `SkinScanException` during the verify scan is converted into a failure result, so a vanished pubspec is a red run with a fix hint, not an aborted process.

The emitted bytes are pinned twice: once as an inline literal inside the plugin suite, and once as a checked-in fixture pair (`test/fixtures/skin/pubspec.yaml` plus `app_assets.golden.dart`) that the test scans through `InMemoryFileSystem`. That golden is the artifact that makes a change to the emitted shape a deliberate, reviewed edit.

```dart
/// Typed asset constants scanned from pubspec.yaml — generated, do not edit.
abstract final class AppAssets {
  static const String imagesLogo = 'assets/images/logo.png';
  static const String iconsArrowLeft = 'assets/icons/arrow_left.svg';
  static const String interFontFamily = 'Inter';
}
```

Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L97-L133) [skin_plugin_test.dart](test/plugins/skin/skin_plugin_test.dart#L100-L126) [app_assets.golden.dart](test/fixtures/skin/app_assets.golden.dart#L1-L15) [pubspec.yaml](test/fixtures/skin/pubspec.yaml#L1-L16)

## The Skin Vocabulary: `UiNode` Contracts and the ZFA008 Audit

Alongside the asset emitter, `lib/src/plugins/skin/vocabulary/` implements a second, unrelated concern: the **contract vocabulary** for v8's polymorphic `UiNode`. `UiNodeRegistry` is the in-memory authority, indexing `UiNodeContract` values by their stable `contractId` (e.g. `zfa.button`) and rejecting a duplicate id so a contract can never be shadowed by a second declaration. It is pure Dart: it names no Flutter or `nocterm` symbol, because the v8 `UiNode` AST lives in `zuraffa_ui` and the generator's input contract must be a plain descriptor rather than a re-declared kernel type.

The vocabulary exists to make accessibility **emitted, not optional**. `UiNodeKind.isInteractive` is the single source of truth for which kinds are a11y-bearing (`button`, `iconButton`, `textField`), and `UiNode.needsSemanticsLabel` derives the label requirement from kind plus `excludeFromSemantics` plus a non-blank label — so a caller cannot forget a flag and silently drop the requirement. `SemanticsAudit` walks the tree depth-first and reports one `ZFA008` diagnostic per offending node with a dotted node path and a remediation hint; a `UiNodeKind.custom` node is opaque and non-interactive, so it passes exactly when its `contractId` appears in the registry's `registeredContractIds` set. That set is the join point between the vocabulary authority and the audit.

Sources: [ui_node_registry.dart](lib/src/plugins/skin/vocabulary/ui_node_registry.dart#L1-L37) [ui_node_registry.dart](lib/src/plugins/skin/vocabulary/ui_node_registry.dart#L39-L80) [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L17-L60) [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L95-L150) [semantics_audit.dart](lib/src/core/diagnostics/semantics_audit.dart#L62-L122)

## Payload Validation and Schema Export

`UiPayloadValidator` audits a `UiPayload` — a contract node bound to data and visibility — against the registry on three axes: the `contractId` must be known, the binding URI's scheme must be one of `store` / `ui` / `domain`, and a `visibleWhen` expression must have balanced parentheses. The balance check is a depth counter that also rejects a closing paren with no opener, and the outcome is an accumulating `ValidationOutcome` whose `valid` is simply "no errors" — the same collect-everything shape as `ValidationResult`.

`VocabularySchemaExporter` emits the registry as a deterministic schema library: an abstract `$UiNode` descriptor root with a `const` positional constructor, plus a top-level `uiVocabulary` method returning a `const <String, $UiNode>{}` map literal built entirely from `code_builder` literals. `CompositeScaffolder` emits the complementary surface — a `final class` exposing `List<String> childContracts` — and names its output file by converting the PascalCase surface name to snake_case with an explicit code-unit scan, so no Flutter or `nocterm` import is ever required.

| Component | Kind | Output path | Capability |
| --- | --- | --- | --- |
| `UiNodeRegistry` | pure-Dart authority | — | — |
| `UiPayloadValidator` | pure-Dart validator | — | — |
| `VocabularySchemaExporter` | plugin (`skin.vocabulary`) | `lib/src/skin/ui_vocabulary_schema.dart` | `ui` |
| `CompositeScaffolder` | plugin (`skin.composite`) | `lib/src/skin/<surface_snake>.dart` | `ui` |

Sources: [payload_validator.dart](lib/src/plugins/skin/vocabulary/payload_validator.dart#L43-L89) [vocabulary_schema_exporter.dart](lib/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart#L36-L138) [composite_scaffolder.dart](lib/src/plugins/skin/vocabulary/composite_scaffolder.dart#L41-L87)

## Theme: A `@ZorphyValue` Token Root Plus a Reactive Service

The theme emitter plans **two colocated files** from one `ThemeSpec`. `zfa_theme_spec.dart` holds an `abstract class $ZfaThemeSpec` annotated `@ZorphyValue()`, with one `final` field per token and a positional field-formal constructor — zorphy generates the concrete `ZfaThemeSpec` from the annotation, so the token set is the source of truth and never a hand-maintained mirror. `theme_service.dart` imports that spec relatively and declares an `abstract interface class ThemeService` with `spec`, `mode`, `highContrast`, a `Stream<String> platformBrightness`, and the two writers `setOverride` / `clearOverride`.

Two concrete providers implement the interface, both `final` and both constructed through a shared `_provider` helper so their shape cannot drift. `SystemThemeProvider` follows the injected platform-brightness stream and treats both override writers as no-ops by design; `OverrideThemeProvider` holds a mutable `_mode`, returns it from `mode`, writes it in `setOverride`, and resets it to `'system'` in `clearOverride`. Both `highContrast` getters and the override provider's empty platform stream are documented placeholders, which is why the compiles-clean gate appends a minimal concrete `ZfaThemeSpec` stub to the spec file — the one symbol the generator expects a sibling generator to supply.

Sources: [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L1-L16) [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L49-L89) [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L91-L201) [theme_compiles_clean_test.dart](test/plugins/theme/theme_compiles_clean_test.dart#L9-L53)

## i18n: Typed Getters, ICU Bodies, and a Reactive Locale

The i18n emitter turns each `I18nMessage` into a **typed member whose signature encodes the message shape**: a plain message becomes `String get greeting`, a plural becomes `String itemCount(int count)`, and a gender message becomes `String welcomeBack(String gender)`. The `Strings` interface is `abstract interface` and additionally declares a `locale` getter; the `<App>Strings` implementation is a `final class` holding a `final ZfaSignal<String> activeLocale` seeded from `spec.defaultLocale` through a named optional constructor parameter, with `locale` reading `activeLocale.value` and `setLocale` writing it.

Plural and gender bodies are emitted as `Intl.plural(count, …)` and `Intl.gender(gender, …)` calls whose named arguments are rendered from the case map. The one subtlety is placeholder interpolation: `{count}` is rewritten to `${count}` **only for a plural body**, because a gender method's sole parameter is `gender` and interpolating `count` there would emit an undefined identifier that fails the consumer's `dart analyze`. `validate` runs before planning and rejects a message that sets zero or two payloads, an unknown plural case key outside `zero/one/two/few/many/other`, and an unknown gender case key outside `female/male/other` — all reported together as one `ValidationResult`.

Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L1-L22) [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L120-L188) [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L292-L354) [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L77-L118) [i18n_patterns.dart](lib/src/core/builder/patterns/i18n_patterns.dart#L34-L74)

## The Identical-Keys Gate

`I18nPlugin.verify` is the strictest of the three vocabulary gates: every locale file under `assets/i18n/` must declare **exactly** the default locale's key set. It decodes each JSON file defensively — malformed JSON, a non-object top level, or a non-string value each become a named reason rather than a thrown `FormatException` — then reports missing keys and unknown keys per offending locale, sorted for stable output.

```mermaid
flowchart TD
    A["verify(context)"] --> B["assets/i18n/&lt;defaultLocale&gt;.json"]
    B --> C{"exists?"}
    C -- no --> F1["FAIL: default locale file missing"]
    C -- yes --> D["_decodeLocale → referenceKeys"]
    D --> E{"error?"}
    E -- yes --> F2["FAIL: named decode reason"]
    E -- no --> G["list + sort *.json"]
    G --> H{"keys == referenceKeys?"}
    H -- missing --> F3["FAIL: missing keys, sorted"]
    H -- extra --> F4["FAIL: unknown keys, sorted"]
    H -- equal --> I["ValidationResult.success()"]
```

Because a second plan over an existing tree produces `FileOperationType.create` operations, `ConflictDetector` reports "File already exists" — a re-run is an explicit conflict, never a silent overwrite.

Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L190-L282) [i18n_verify_test.dart](test/plugins/i18n/i18n_verify_test.dart#L7-L60) [i18n_plugin_test.dart](test/plugins/i18n/i18n_plugin_test.dart#L338-L358)

## Registration, Capability Conflict, and the MCP Surface

Only `I18nPlugin` is registered in `zfaDefaultRegistry()`, constructed with an empty message set so the catalog can report its contractId and capability without a real localization. `SkinPlugin` and `ThemePlugin` are exported from the public barrel and constructed directly by callers. The registry's own comment records why the `ui`-providing vocabulary plugins stay out: the registry enforces **one provider per capability**, `ControllerPlugin` already provides `Capability.ui`, and registering a second `ui` provider throws `CapabilityConflictException` by design.

The vocabulary is also reachable from the agent surface: the `zfa_skin_vocabulary` MCP tool constructs a `UiNodeRegistry` and answers with the `skin.vocabulary` contractId plus the registry's (currently empty) contract list, alongside `zfa_make` and `zfa_build` in the read-only `ArchCapability` group.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L73) [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L71-L84) [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L50-L133) [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L63-L81)

## The Four Verification Layers

Every emitter in this system is held to the same rule set: 100% `package:code_builder` emission with zero `StringBuffer`, deterministic byte-identical output, and two shipped tests — a golden on a checked-in fixture and a compiles-clean gate that runs `dart analyze` on the emitted output. The vocabulary plugins add their own domain gates on top.

| Layer | What it proves | Where it lives |
| --- | --- | --- |
| Determinism | same spec/tree → identical bytes | inline `is deterministic` tests in all three suites |
| Golden pin | emitted shape changes are deliberate | `test/fixtures/skin/` + inline literals |
| Compiles-clean | emitted code is *semantically* valid, not just parseable | `skin_compiles_clean_test`, `theme_compiles_clean_test`, `i18n_compiles_clean_test` |
| Domain `verify` | declaration and tree agree | `SkinPlugin.verify`, `I18nPlugin.verify` |

The compiles-clean gates exist because substring assertions and `parseString(...).errors.isEmpty` check syntax only — an emitted service referencing an undeclared member, or an `AppAssets` with a duplicate member, would still pass green. Each gate writes the emitted files into a real temporary package and runs the analyzer; the theme and i18n fixtures declare `zuraffa` / `zuraffa_core` / `intl` dependencies, while the skin fixture needs none because `AppAssets` is pure Dart with no imports.

Sources: [AGENTS.md](AGENTS.md#L9-L16) [skin_compiles_clean_test.dart](test/plugins/skin/skin_compiles_clean_test.dart#L9-L18) [i18n_compiles_clean_test.dart](test/plugins/i18n/i18n_compiles_clean_test.dart#L8-L46) [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105) [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L27)

## Where to Go Next

The vocabulary system is best understood as the third column of the emitter catalog, so the natural next read is [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities) for the full plugin set, followed by [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library) for the `CodeBuilderFactory` / `SpecUrls` / pattern-descriptor layering these three plugins build on. For the contract those plugins implement — capability declaration, `plan`, and the collect-everything `ValidationResult` — read [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out); for why the emitted package URIs are declared in exactly one place, read [Entity Descriptors and the Kernel Input Contract](11-entity-descriptors-and-the-kernel-input-contract). The determinism discipline exercised by the golden fixture is covered in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline), and the agent-facing `zfa_skin_vocabulary` tool in [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface).