The **skin**, **theme**, and **i18n** plugins are the three emitters that together produce an app's *design-system surface* under the ZCG-010 umbrella: the typed asset constants and font families a call site references instead of string literals, the reactive theme spec and service, and the typed localization interface with its ICU plural/gender messages. Each is a `ZuraffaCodegenPlugin` that obeys the same contract as every other emitter — capabilities in, a `GenerationPlan` out, and a `verify`/`validate` gate that turns a broken declaration into a red run rather than a runtime failure — yet each solves a distinct problem: skin *scans* the pubspec to derive its spec, while theme and i18n receive their spec by constructor and are pure functions of it. This page dissects the descriptors each plugin builds from, the files each emits, and the fail-closed gates that make a renamed asset, a dropped translation key, or an unlabelled control a build error instead of a shipped defect. Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L1-L20), [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L1-L16), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L1-L22)

## The Three Emitters at a Glance
All three plugins are `ZuraffaCodegenPlugin` implementations, so they share one lifecycle: `plan` reads the tree through the session's `FileSystem` and returns file operations without ever writing, and `verify` runs last to assert the committed tree matches intent — a failed verify is a red run, never a silent pass. What separates them is *where the spec comes from* and *which capability they provide*. `SkinPlugin` is the only one that reads the tree to build its own spec (via the pubspec scanner); `ThemePlugin` and `I18nPlugin` take an immutable spec value in their constructors and emit a pure function of it. The diagram below shows the shared shape and the one asymmetry that matters.

```mermaid
graph TD
    subgraph Inputs
        PUB[pubspec.yaml]
        TS[ThemeSpec value]
        IS[I18nSpec value]
        REG[UiNodeRegistry value]
    end
    subgraph Plugins["ZuraffaCodegenPlugin implementations"]
        SK[SkinPlugin<br/>provides assets]
        TH[ThemePlugin<br/>provides theme]
        I18[I18nPlugin<br/>provides i18n]
        VX[VocabularySchemaExporter / CompositeScaffolder<br/>provide ui]
    end
    subgraph Emitted["Emitted files (100% code_builder)"]
        AA[lib/src/skin/app_assets.dart<br/>abstract final class AppAssets]
        THS[lib/src/theme/zfa_theme_spec.dart<br/>@ZorphyValue $ZfaThemeSpec]
        THR[lib/src/theme/theme_service.dart<br/>ThemeService + 2 providers]
        STR[lib/src/i18n/strings.dart<br/>abstract interface class Strings]
        APS[lib/src/i18n/app_strings.dart<br/>final class AppStrings]
        VSC[lib/src/skin/ui_vocabulary_schema.dart<br/>$UiNode descriptors]
    end
    PUB -->|scan| SK --> AA
    TS --> TH --> THS
    TH --> THR
    IS --> I18 --> STR
    I18 --> APS
    REG --> VX --> VSC
```

The table records the concrete contract each plugin declares — its capability, its spec source, the files it plans, and the gate that closes the loop. Note that every plugin declares `dependsOn: {}`: none of the three needs another capability planned first, which is why they order freely in a run. Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L46-L60), [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L36-L47), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L51-L62), [capability.dart](lib/src/core/plugin_system/capability.dart#L35-L52)

| Plugin | `provides` | Spec source | Emitted file(s) | Gate |
| --- | --- | --- | --- | --- |
| `SkinPlugin` | `Capability.assets` | Scans `pubspec.yaml` | `lib/src/skin/app_assets.dart` | `verify`: declared asset/dir/font missing from tree |
| `ThemePlugin` | `Capability.theme` | `ThemeSpec` (constructor) | `zfa_theme_spec.dart`, `theme_service.dart` | none (pure emission) |
| `I18nPlugin` | `Capability.i18n` | `I18nSpec` (constructor) | `strings.dart`, `app_strings.dart` | `validate` (payload/case keys) + `verify` (identical keys) |
| `VocabularySchemaExporter` | `Capability.ui` | `UiNodeRegistry` | `lib/src/skin/ui_vocabulary_schema.dart` | none (pure emission) |
| `CompositeScaffolder` | `Capability.ui` | child `contractId` list | `lib/src/skin/<surface>.dart` | none (pure emission) |

## Skin: Typed Asset Constants Validated Against the Pubspec
The skin plugin exists to make a renamed or deleted asset a **compile error rather than a runtime "unable to load asset"**. It emits one colocated file, `lib/src/skin/app_assets.dart`, holding an `abstract final class AppAssets` whose `static const String` members are the assets the `pubspec.yaml` declares — one per asset, one per file of a declared directory, plus one constant per font family. `abstract` marks it a namespace that is never instantiated, and `final` forbids a consumer from extending a generated constant holder. The emitted bytes are a pure function of the scanned spec, so a golden fixture pins them exactly. Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L1-L19), [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L62-L95)

The `PubspecAssetScanner` is the engine that turns a `pubspec.yaml` into a `SkinSpec`, and its defining discipline is that it reads the file **through the session's `FileSystem`, never `dart:io` directly** — the same injectable filesystem that makes a generation run testable without a temp directory. It parses the `flutter: assets:` and `flutter: fonts:` sections, and a declared directory entry (the trailing-slash form `- assets/icons/`) is *expanded* through the same filesystem and sorted by path, so the emitted constant set is a deterministic function of both the declaration and the tree. A missing or unparsable pubspec is a `SkinScanException` carrying a `--> fix:` hint, because a silently empty `AppAssets` would turn every `AppAssets.x` reference in the consumer into a compile error instead of a red run here. Sources: [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L1-L12), [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L58-L94), [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L128-L156)

The `SkinSpec` deliberately keeps the **declaration** alongside the resolved constants, because `verify` needs the declaration to detect a gap: a declared directory whose files are all gone expands to zero constants, and only the retained `SkinAssetDeclaration` can say that the empty expansion is a *missing asset* rather than an empty design system. `verify` re-scans the declaration and fails the run naming **every** gap — a missing file or an empty declared directory — instead of stopping at the first. Sources: [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L152-L224), [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L107-L133)

Constant names are derived mechanically so the emitted class always compiles. `skinAssetConstantName` drops the leading `assets/` segment and the file extension, then camel-cases the remaining words; `skinFontFamilyConstantName` always suffixes `FontFamily`. A name that cannot be a Dart identifier — empty, digit-leading, or a reserved word — is prefixed with `asset`, and the scanner's `_uniqueName` appends an ordinal when two paths collapse to the same identifier (for example `arrow_left.svg` and `arrow-left.svg` both deriving `iconsArrowLeft`). The compiles-clean gate exercises exactly these collisions to prove the deduplication holds. Sources: [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L226-L285), [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L208-L217), [skin_compiles_clean_test.dart](test/plugins/skin/skin_compiles_clean_test.dart#L31-L55)

The checked-in golden fixture makes the derivation concrete: a pubspec declaring `assets/images/logo.png`, the directory `assets/icons/`, `assets/data/seed.json`, and two font families emits exactly the constants below — directory files sorted by path, fonts last. Sources: [pubspec.yaml](test/fixtures/skin/pubspec.yaml#L1-L16), [app_assets.golden.dart](test/fixtures/skin/app_assets.golden.dart#L1-L15)

```dart
/// Typed asset constants scanned from pubspec.yaml — generated, do not edit.
abstract final class AppAssets {
  static const String imagesLogo = 'assets/images/logo.png';
  static const String iconsArrowLeft = 'assets/icons/arrow_left.svg';
  static const String iconsStar = 'assets/icons/star.svg';
  static const String dataSeed = 'assets/data/seed.json';
  static const String interFontFamily = 'Inter';
  static const String openSansFontFamily = 'Open Sans';
}
```

## The Skin Vocabulary: A Pure-Dart Authority for UI Contracts
Alongside the asset emitter, the skin plugin ships a **vocabulary authority** — a set of pure-Dart components that name no Flutter or `nocterm` symbol and reduce the v8 polymorphic `UiNode` to a generator-facing contract. The `UiNodeRegistry` is the single source of truth: it indexes every `UiNodeContract` by its stable `contractId` (e.g. `zfa.button`) and **rejects a duplicate id**, so a contract can never be shadowed by a second declaration. Its `registeredContractIds` view is the exact set the ZFA008 a11y audit consults to decide whether a custom widget is known. Sources: [ui_node_registry.dart](lib/src/plugins/skin/vocabulary/ui_node_registry.dart#L1-L14), [ui_node_registry.dart](lib/src/plugins/skin/vocabulary/ui_node_registry.dart#L39-L80)

Two consumers read that authority. The `UiPayloadValidator` checks a `UiPayload` three ways — the `contractId` names a known contract, every binding URI uses a known scheme (`store:`, `ui:`, `domain:`), and a `visibleWhen` expression has balanced parentheses — returning a `ValidationOutcome` that accumulates every violation rather than short-circuiting. The `VocabularySchemaExporter` emits the registry as a deterministic schema library: one `$UiNode` descriptor per contract and a `const <String, $UiNode>{...}` map, built entirely from `code_builder` literals with no string assembly. The `CompositeScaffolder` composes child `contractId`s into one `final` surface class exposing a `const childContracts` list. Sources: [payload_validator.dart](lib/src/plugins/skin/vocabulary/payload_validator.dart#L1-L12), [payload_validator.dart](lib/src/plugins/skin/vocabulary/payload_validator.dart#L43-L90), [vocabulary_schema_exporter.dart](lib/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart#L1-L8), [composite_scaffolder.dart](lib/src/plugins/skin/vocabulary/composite_scaffolder.dart#L1-L16)

```mermaid
classDiagram
    class UiNodeContract {
        +String contractId
        +String kind
        +List~String~ bindings
        +String? visibleWhen
    }
    class UiNodeRegistry {
        +List~String~ contractIds
        +Set~String~ registeredContractIds
        +register(node)
        +resolve(id) UiNodeContract?
        +knows(id) bool
    }
    class UiPayload {
        +String contractId
        +String? binding
        +String? visibleWhen
    }
    class UiPayloadValidator {
        +Set~String~ knownSchemes
        +validate(payload) ValidationOutcome
    }
    class SemanticsAudit {
        +audit(root, registeredContractIds)$ List~ZfaDiagnostic~
    }
    UiNodeRegistry "1" o-- "*" UiNodeContract : indexes by contractId
    UiPayloadValidator --> UiNodeRegistry : checks against
    UiPayloadValidator ..> UiPayload : validates
    SemanticsAudit ..> UiNodeRegistry : reads registeredContractIds
```

The vocabulary's most consequential tie-in is the **ZFA008 semantics audit**. Accessibility is *emitted, not optional*: an interactive `UiNode` (button, iconButton, textField) that omits `semanticsLabel` yields one `ZfaDiagnostic` per offending node, and a `UiNodeKind.custom` node passes exactly when its `contractId` is in the registry's `registeredContractIds` — an unregistered custom widget is an unknown widget and fails. This is why the registry and the audit share the same authority: the vocabulary decides what is *known*, and the audit decides what is *labelled*. The full rule set (ZFA001–ZFA007 and the two architecture axes) is covered in [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes). Sources: [semantics_audit.dart](lib/src/core/diagnostics/semantics_audit.dart#L1-L9), [semantics_audit.dart](lib/src/core/diagnostics/semantics_audit.dart#L107-L122), [skin_patterns.dart](lib/src/core/builder/patterns/skin_patterns.dart#L138-L150)

One registry constraint is worth flagging for anyone wiring these into a run: the `ui`-providing plugins (`VocabularySchemaExporter`, `CompositeScaffolder`, and `TuiPlugin`) are **exported from the barrel but not registered in the default registry**, because that registry enforces one provider per capability and `ControllerPlugin` already provides `Capability.ui` — registering a second `ui` provider throws `CapabilityConflictException` by design. The default registry therefore fixes the `contractId`s and capabilities an agent can rely on without tripping that guard. Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L56-L71)

## Theme: A `@ZorphyValue` Token Spec and a Reactive Service
The theme plugin emits the design-system theme surface as two colocated files for one `ThemeSpec`. The first, `zfa_theme_spec.dart`, is a `@ZorphyValue` **abstract root** whose `final` fields are the design tokens (color / typography / spacing) and whose positional field-formal constructor zorphy turns into the concrete value class — so the token set is the source of truth, never a hand-maintained mirror. The `ThemeSpec` itself is just an ordered list of `PatternField` tokens, each carrying its Dart type on the field (color tokens typically `int`, typography and spacing `double`/`String`) so the type is never inferred. Sources: [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L1-L16), [theme_patterns.dart](lib/src/core/builder/patterns/theme_patterns.dart#L1-L26), [common_patterns.dart](lib/src/core/builder/patterns/common_patterns.dart#L12-L28)

The second file, `theme_service.dart`, is an `abstract interface class ThemeService` with a reactive `mode`, a `highContrast` flag and a `platformBrightness` source, plus the two providers the issue names. `SystemThemeProvider` follows the injected platform-brightness source and treats `setOverride`/`clearOverride` as intentional no-ops (it has no explicit mode of its own); `OverrideThemeProvider` holds an explicit `_mode`, returns it from `mode`, and clears it back to `'system'`. Both `highContrast` getters are documented placeholders pending high-contrast token wiring, and the override provider emits an empty platform stream — the docs in the emitted code say so explicitly rather than hiding the gap. Sources: [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L70-L164)

```mermaid
graph LR
    subgraph zfa_theme_spec
        ZV["@ZorphyValue()<br/>abstract class $ZfaThemeSpec<br/>final int primary;<br/>final String fontFamily;<br/>final double spacingSmall;"]
    end
    subgraph theme_service
        TS["abstract interface class ThemeService"]
        SYS["final class SystemThemeProvider<br/>mode => 'system'<br/>overrides = no-ops"]
        OVR["final class OverrideThemeProvider<br/>setOverride -> _mode = mode<br/>clearOverride -> _mode = 'system'"]
    end
    ZV -. imported by .-> TS
    TS <|.. SYS
    TS <|.. OVR
```

Because the theme plugin is a pure function of its `ThemeSpec`, an empty token list still emits a valid value class — the plan test asserts this — and both files parse as valid Dart with zero `StringBuffer`. The concrete value class is generated downstream by zorphy from the `@ZorphyValue` annotation, which is what keeps the token set in exactly one place. Sources: [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L166-L201), [theme_plugin_test.dart](test/plugins/theme/theme_plugin_test.dart#L48-L77)

## i18n: A Typed Strings Interface with ICU Messages
The i18n plugin emits the typed localization surface as two colocated files for one `I18nSpec`. `strings.dart` is an `abstract interface class Strings` with one typed member per message key, so a consumer writes `strings.greeting` instead of a stringly-typed `'greeting'` lookup. `app_strings.dart` is a `final class <App>Strings implements Strings` holding a reactive `ZfaSignal<String> activeLocale` (seeded with the default locale via an optional *named* constructor parameter), a `locale` convenience getter, a `setLocale` writer, and the ICU bodies the interface declares. Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L1-L22), [i18n_patterns.dart](lib/src/core/builder/patterns/i18n_patterns.dart#L34-L74)

The shape of each interface member is determined by which of the three message payloads it carries — exactly one of `value`, `plural`, or `gender`. A plain message becomes a `String get`; a plural message becomes `String method(int count)` backed by `Intl.plural(...)`; a gender message becomes `String method(String gender)` backed by `Intl.gender(...)`. A subtle correctness rule lives in the body renderer: a `{count}` placeholder is interpolated to `${count}` **only** for a plural body, because a gender body's only parameter is `gender` and interpolating `count` there would emit an undefined identifier that fails the consumer's `dart analyze`. Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L292-L354), [i18n_patterns.dart](lib/src/core/builder/patterns/i18n_patterns.dart#L11-L54)

| Message payload | Interface member | Implementation body | Selector |
| --- | --- | --- | --- |
| `value: 'Hello'` | `String get greeting;` | `return 'Hello';` | none |
| `plural: {one, other}` | `String itemCount(int count);` | `return Intl.plural(count, …);` | `int count` |
| `gender: {female, male, other}` | `String welcomeBack(String gender);` | `return Intl.gender(gender, …);` | `String gender` |

The plugin contributes two gates. `validate` runs first and rejects a message that sets more than one payload (or none), and rejects any plural case key outside `{zero, one, two, few, many, other}` or gender case key outside `{female, male, other}` — the fixed parameter sets `intl` 0.20.x accepts. `verify` runs last and enforces the **identical-keys** contract: every locale file under `assets/i18n/` must declare the exact same key set as the default locale, or the run is red with one reason per offending locale. Crucially, `verify` never throws on bad input — malformed JSON, a non-object top level, or a non-string value (the nested ICU sub-message shape) each become a readable reason naming the file, so a translator dropping a key fails the build instead of shipping a runtime fallback. Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L64-L118), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L190-L234), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L247-L282)

```mermaid
graph TD
    V[validate] -->|exactly one payload| V1{value / plural / gender}
    V -->|case keys in intl set| V2{plural: zero..other<br/>gender: female/male/other}
    P[plan] --> P1[lib/src/i18n/strings.dart]
    P --> P2[lib/src/i18n/app_strings.dart]
    VER[verify] -->|default locale exists| VER1[decode base key set]
    VER1 -->|per locale file| VER2{missing keys?}
    VER2 -->|yes| F[red run: one reason per locale]
    VER2 -->|extra keys?| F
    VER2 -->|malformed / non-string| F
    VER2 -->|all match| OK[ValidationResult.success]
```

A re-run over an existing tree is an **explicit conflict, never a silent overwrite**: the plan emits `FileOperation.create` for both files, and the `ConflictDetector` reports `File already exists` — the same atomic-commit discipline every emitter shares, detailed in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback). Sources: [i18n_plugin_test.dart](test/plugins/i18n/i18n_plugin_test.dart#L338-L358), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L29)

## Shared Discipline: Determinism, Fail-Closed Gates, and the `--> fix:` Line
Three cross-cutting rules bind all of these emitters together, inherited from the package constitution. First, emission is **100% `package:code_builder` with zero `StringBuffer`** — the conformance gate fails a `lib/` source that instantiates one, and each plugin's plan test asserts the absence. Second, output is **deterministic**: same input yields byte-identical output, with no timestamps, absolute paths, or hash-order iteration, so golden tests can pin the exact bytes. Third, every generator ships **two tests** — a golden on a checked-in fixture and a `compiles-clean` test that runs `dart analyze` on the emitted output — because the per-plugin substring and `parseString(...).errors.isEmpty` assertions check syntax, never semantics, and would let a duplicate member or a non-constant value pass green. Sources: [AGENTS.md](AGENTS.md#L8-L15), [skin_compiles_clean_test.dart](test/plugins/skin/skin_compiles_clean_test.dart#L9-L18), [skin_plugin_test.dart](test/plugins/skin/skin_plugin_test.dart#L89-L104)

The **fail-closed** posture is the second shared trait: `SkinPlugin.verify` fails on a missing declared asset, `I18nPlugin.verify` fails on a dropped key, and `I18nPlugin.validate` fails on an ill-formed message — each collecting *every* reason instead of stopping at the first, because `ValidationResult` accumulates reasons rather than short-circuiting. The third shared trait is the **`--> fix:` line** as an API: `SkinScanException` prints a one-line remedy under its message, and every `ZfaDiagnostic` (including ZFA008) carries a `fixHint` — the same convention the CLI's exit protocol exposes, covered in [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line). Sources: [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L7-L38), [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L35-L42), [semantics_audit.dart](lib/src/core/diagnostics/semantics_audit.dart#L29-L60)

## Where These Plugins Sit in the Registry and the Barrel
For discoverability, `I18nPlugin` is registered in the default registry with an empty `I18nSpec` (className `AppStrings`, default locale `en`), which is the single registry both `zfa catalog --json` and the `zuraffa_catalog` MCP tool build their catalog from — so the two never disagree on the plugin set. `SkinPlugin` and `ThemePlugin` are exported from the barrel but not in the default registry (skin because it scans a pubspec that the empty-input registry does not carry, theme because it requires a populated `ThemeSpec`), and the `ui`-providing vocabulary plugins are excluded to avoid the one-provider-per-capability conflict noted earlier. The barrel exports the three pattern descriptors, all three plugins, and the four vocabulary components, so an integrator can construct any of them directly. Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L9), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L68-L70), [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L18-L20)

The agent-facing contract these plugins expose — the capabilities, `contractId`s, and symbols an external tool can rely on — is the same surface described in [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server), and the plugin contract they all implement is dissected in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out). The referenced package URIs (`zuraffa_core`, `zorphy_annotation`) that the emitted files import are centralized in `SpecUrls`, so a symbol's origin is declared in exactly one place. Sources: [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L33), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65)

## Suggested Reading Progression
Having traced how the design-system surface is emitted and gated, the natural next steps are the sibling artifact domains and the trust machinery that validates them: continue to [Data Layer Plugins: Datasources, SQLite, Cache, Migrations, and Sync](17-data-layer-plugins-datasources-sqlite-cache-migrations-and-sync) for the persistence emitters, or step back to [State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring) to see how the `ui`-capable controller relates to the vocabulary authority. To understand how the golden and compiles-clean gates generalize across every plugin, read [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates); to see how the `--> fix:` line and fail-closed verdicts surface to an operator, read [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line).