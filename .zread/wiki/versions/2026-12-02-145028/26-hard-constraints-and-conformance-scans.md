In the Zuraffa v8 three-layer architecture, `zuraffa_codegen` (Layer 2) serves as the sole hand-written generator that bridges the Layer 1 kernel (`zuraffa_core`) and the Layer 3 runtime packages (`zuraffa`, `zuraffa_flutter`, and plugins). To prevent architectural drift, non-deterministic emission, or inverted dependency graphs, the repository enforces a strict set of **hard constraints** through mechanical **conformance scans**, static analyzer gates, and runtime contract guards. This page documents the non-negotiable rules defined by the architecture treaty (`arrrrny/zuraffa#2259`), how each rule is verified via Abstract Syntax Tree (AST) inspection and CI workflows, and how violations surface actionable remediation steps.

Sources: [AGENTS.md](AGENTS.md#L1-L19), [README.md](README.md#L1-L6)

## The Architecture Treaty and Non-Negotiable Rules
The authority for `zuraffa_codegen` is the Zuraffa v8 epic (`arrrrny/zuraffa#2259`), which establishes a strict separation of concerns across three independently versioned layers. Layer 1 (`zuraffa_core`) provides kernel descriptor types (`ZorphyEntityDescriptor<T>`, `@ZorphyIntent`, `ZfaTypeRegistry`). Layer 2 (`zuraffa_codegen`) is a **dev-time-only** generator that reads Layer 1 descriptors and emits `*.zfa.dart` and `*.zorphy.dart` source parts for Layer 3. Every contributor modifying this package must apply seven non-negotiable rules: resolving types strictly through the analyzer from `zuraffa_core`'s public API without regex-over-source or re-declaring kernel types; emitting 100% of code via `package:code_builder` with zero `StringBuffer`; guaranteeing byte-identical deterministic output for identical inputs; pairing every generator with both a golden fixture test and a `compiles-clean` `build_test`; writing colocated `build_to: source` parts rather than reserved mirror trees; prohibiting hand-written `lib/` files in Layer 3; and maintaining a clean `dart analyze --fatal-infos` and green `dart test` on every commit. Additionally, version policy mandates staying strictly on the prerelease-first `8.0.0-dev.N` line for `zuraffa_core` and `zorphy: ^3.0.0-dev.N`.

Sources: [AGENTS.md](AGENTS.md#L3-L18), [pubspec.yaml](pubspec.yaml#L1-L15)

## Conformance Enforcement Architecture
Conformance in `zuraffa_codegen` is enforced across three complementary layers: static AST scans executed as unit tests under `test/core/`, `test/release/`, and `test/`, dedicated GitHub Actions workflows (`.github/workflows/conformance.yml` and `.github/workflows/ci.yaml`), and runtime API guards in `lib/src/`. Rather than relying on brittle text matching, source-level scans parse Dart files using `package:analyzer` (`parseString`) and traverse the resulting `CompilationUnit` AST, ensuring that documentation comments mentioning forbidden patterns never trigger false positives while deferred imports, conditional configuration URIs, and prefixed method invocations are accurately detected.

```mermaid
graph TD
    Treaty["Architecture Treaty (arrrrny/zuraffa#2259)"]
    CI["CI Workflows (.github/workflows)"]
    Scans["AST Conformance Scans (test/core, test/release, test)"]
    Static["Static & Emitted-Dart Gates (dart analyze, dart format, compiles_clean)"]
    Runtime["Runtime & CLI Guards (ZfaMisuseError, ExitProtocol, ZfaExecutable)"]

    Treaty --> CI
    Treaty --> Scans
    Treaty --> Static
    Treaty --> Runtime

    CI -->|conformance.yml| Scans
    CI -->|ci.yaml / release.yml| Static
    Scans -->|Rule 1: Kernel Input Contract| DepBoundary["Dependency Boundary & No package:zuraffa/"]
    Scans -->|Rule 2: 100% code_builder| NoStrBuf["Zero StringBuffer Scan"]
    Scans -->|Rule 3 & 4: Role Naming & AOT| NamingAot["No *Impl Naming & No JIT zfa Spawn"]
    Static -->|Fatal Infos & Formatting| Analyzer["dart analyze --fatal-infos & dart format"]
    Static -->|Semantic Compilation| CompilesClean["compiles_clean & emitted_dart_validity Tests"]
    Runtime -->|Actionable Failures| FixProtocol["ExitProtocol (0-4) & --> fix: Hints"]
```

The table below summarizes the core hard constraints, their architectural rationale, the exact enforcement mechanisms, and the corresponding source files.

| Hard Constraint | Architectural Goal | Enforcement Mechanism | Key Source Files |
| :--- | :--- | :--- | :--- |
| **Strict Layer 2 Dependency Boundary** | Prevent Layer 2 from depending on Layer 3 runtime packages (`flutter`, `flutter_test`, `get_it`, `hive_ce`, `package:zuraffa/`) | `pubspec.yaml` inspection + AST `NamespaceDirective` walk | [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L1-L74), [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L1-L41) |
| **100% `code_builder` (Zero `StringBuffer`)** | Eliminate hand-rolled string concatenation in emission paths | AST walk for `InstanceCreationExpression` and `MethodInvocation` of `StringBuffer` | [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L1-L80), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L106) |
| **Role-Descriptive Naming (No `*Impl`)** | Name types and files after the architectural role they play (`*Generator`, `*Emitter`, `*Factory`) | AST `ClassDeclaration` inspection + snake_case file stem check | [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L1-L95) |
| **AOT Executable Spawning (No JIT `zfa`)** | Avoid Dart VM JIT startup overhead when spawning subprocesses | AST `MethodInvocation` walk + runtime `ZfaExecutable` guard | [no_jit_zfa_spawn_scan_test.dart](test/core/no_jit_zfa_spawn_scan_test.dart#L1-L139), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L1-L117) |
| **Mandatory Formatting & Zero Analyzer Fatal Infos** | Ensure deterministic, readable, and warning-free source and generated output | `dart format --set-exit-if-changed` + `dart analyze --fatal-infos` + `DartFormatterSeam` | [ci.yaml](.github/workflows/ci.yaml#L1-L44), [analysis_options.yaml](analysis_options.yaml#L1-L13), [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L27) |
| **Machine-Actionable Exit & Error Protocol** | Enable agents and CI to parse verdicts and remediation steps directly | `ExitProtocol` constants + mandatory `fixHint` in `ZfaMisuseError` | [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L50), [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L1-L27) |

Sources: [conformance.yml](.github/workflows/conformance.yml#L1-L49), [ci.yaml](.github/workflows/ci.yaml#L1-L44), [AGENTS.md](AGENTS.md#L8-L16)

## Layer 2 Dependency Boundary and Kernel Input Contract
The most fundamental architectural constraint of Layer 2 is that the generator may depend **only** on the Layer 1 kernel (`zuraffa_core`), the Zorphy toolkit (`zorphy`, `zorphy_annotation`), and dev-time/tool packages (`analyzer`, `code_builder`, `dart_style`, `build`, `glob`, `path`, `meta`, `crypto`, `vm_service`, `yaml`). Any dependency on Layer 3 runtime packages—specifically `flutter`, `flutter_test`, `get_it`, or `hive_ce`—inverts the dependency graph and is strictly forbidden in both `pubspec.yaml` (`dependencies` and `dev_dependencies`) and source code under `lib/` and `bin/`. A dedicated test verifies that `zuraffa_core` is declared as a runtime dependency in `pubspec.yaml` and that none of the four forbidden runtime packages appear in any `import` or `export` directive. To avoid false positives from doc comments, the dependency boundary scan parses each Dart file via `parseString` and inspects `unit.directives`, extracting both primary `UriBasedDirective` URIs and conditional `Configuration` URIs (`if (dart.library.io) ...`).

Sources: [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L8-L74), [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L132-L168)

A second boundary scan (`test/no_zuraffa_import_test.dart`) enforces the reverse prohibition: no file under `lib/` may import or export `package:zuraffa/...`. While Layer 3 (`zuraffa`) is permitted in `dev_dependencies` strictly so that `compiles-clean` tests can analyze emitted code against the real Layer 3 API surface, Layer 2 production source code must never reach back into Layer 3. The scan uses a regular expression over directive lines `(?:import|export)\s+[^;]*['"]package:zuraffa/` and validates that standard imports (`dart:io`), kernel imports (`package:zuraffa_core/...`), Zorphy imports (`package:zorphy/...`), and relative part exports (`src/generated.zfa.dart`) remain unimpeded.

Sources: [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L5-L41), [pubspec.yaml](pubspec.yaml#L31-L41)

## 100% `package:code_builder` Emission and Zero `StringBuffer` Scan
Inherited from the Zorphy constitution (Rule 2), every line of generated Dart code must be constructed through `package:code_builder` specs and emitted via `CodeBuilderFactory.emit`, which pipes `DartEmitter` output through `DartFormatter`. Hand-rolled string assembly using `StringBuffer` is strictly prohibited across all of `lib/` and `bin/`. The conformance scan (`test/core/no_string_buffer_codegen_test.dart`) enforces this behaviorally rather than by class-name suffix: it walks the AST of every `.dart` file under `lib/` and `bin/`, flagging both explicit constructor calls (`InstanceCreationExpression` where `constructorName.type.name.lexeme == 'StringBuffer'`) and idiomatic const-less invocations (`MethodInvocation` where `methodName.name == 'StringBuffer'`, which `analyzer` 14.x parses without a `new` keyword). Because the scan inspects the AST rather than raw text, comments and doc comments that document the prohibition are ignored. By construction, a single documented exemption exists for `lib/tdd_verify.dart`, which is the hand-written developer gate runner that tokenizes shell command lines and emits no Zuraffa code.

Sources: [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L80), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L170-L208)

Furthermore, `GenerationTransaction` enforces a mandatory formatting seam (`SourceFormatter` / `DartFormatterSeam`) prior to writing any `.dart` file to disk. Every staged `.dart` payload is formatted up front during `_formatAll`; if `dart_style` throws a `FormatterException` on any file in the batch, the transaction aborts **before** writing the first byte to disk.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L106), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L157), [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L27)

## Role-Descriptive Naming and AOT Executable Spawning Scans
Two additional AST-based conformance scans under `test/core/` enforce role clarity and Ahead-of-Time (AOT) execution hygiene. First, the **role-descriptive naming gate** (`ZCG-002` / `#2196`, enforced in `test/core/no_impl_naming_scan_test.dart`) rejects any class, mixin, or typedef under `lib/` or `bin/` whose name ends in `Impl` (matched via `RegExp(r'Impl$')` on `ClassDeclaration.namePart.typeName.lexeme`), as well as any file whose snake_case stem ends in `_impl` (matched via `RegExp(r'_impl$')`). Every type and file must be named after the role it plays—such as `FooGenerator`, `FooEmitter`, `ZfaStore`, or `BarFactory`.

Sources: [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L7-L95)

Second, the **AOT executable spawning gate** (`ZCG-002` / `#531`, enforced in `test/core/no_jit_zfa_spawn_scan_test.dart` and `lib/src/cli/zfa_executable.dart`) forbids spawning the JIT entrypoint `dart bin/zfa.dart` via `Process.run`, `Process.runSync`, or `Process.start`. The AST detector checks that a `MethodInvocation` targets `Process` or a prefixed `io.Process`, verifies that the **first** argument token is an executable resolving to `dart` (or a path ending in `/dart` or `\dart`, avoiding false positives on `git log --grep=dart`), and checks that subsequent arguments reference `bin/zfa.dart` or `p.join('bin', 'zfa.dart')`. At runtime, `ZfaExecutable.commandFor` and `ZfaExecutable.ensureCompiled` enforce this policy by compiling any `.dart` entrypoint once into `<sourceRoot>/.dart_tool/zfa_cli_bin/zfa_exe` and throwing a `ZfaMisuseError` (or `ZfaCompilationException` on compile failure) unless the explicit escape hatch `ZFA_ALLOW_JIT=1` is set.

Sources: [no_jit_zfa_spawn_scan_test.dart](test/core/no_jit_zfa_spawn_scan_test.dart#L7-L138), [zfa_executable.dart](lib/src/cli/zfa_executable.dart#L1-L154)

## AST-First Source Analysis vs. Text Regex
A core methodological constraint across both kernel utilities and conformance scans is the prohibition on unparsed regex-over-source when inspecting Dart syntax (Rule 1). All kernel AST utilities route through `FileParser.parseString`, which invokes `analysis.parseString` with `FeatureSet.latestLanguageVersion()` so that every node retains exact source offsets for non-destructive analysis and structural lookups via `NodeFinder`. Similarly, `EntityFieldResolver` uses the AST to introspect Zorphy v3 archetype annotations (`@ZorphyEntity`, `@ZorphyValue`, `@ZorphyUnion`, `@ZorphyState`, `@ZorphyIntent`) and `<Entity>Fields` constants (`ZorphyField<T, V>`) without reflection or text scraping.

| Analysis Approach | Mechanism | What It Catches | What It Avoides (False Positives / Negatives) |
| :--- | :--- | :--- | :--- |
| **AST Directive / Node Walk** | `parseString(...).unit` + recursive `AstNode` traversal | Prefixed targets (`io.Process`), conditional imports (`if (c) ...`), const-less `StringBuffer()`, class declarations | Ignores prose in `///` and `//` comments; distinguishes executable token from substring matches |
| **Raw Text Regex** | Pattern matching over raw file strings | Simple unprefixed import/export URIs (used only in `no_zuraffa_import_test.dart`) | Rejected for general syntax inspection because comments and string literals cause false alarms |
| **YAML / JSON Manifest Parse** | `loadYaml` (`pubspec.yaml`) and `jsonDecode` (`.dart_tool/package_config.json`) | Declared package dependencies, package versions, and surface floors | Avoids brittle line parsing of structured configuration files |

Sources: [file_parser.dart](lib/src/core/ast/file_parser.dart#L1-L28), [node_finder.dart](lib/src/core/ast/node_finder.dart#L1-L64), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L1-L140)

## Static Analyzer, Formatting, and Emitted-Dart Validity Gates
Beyond custom AST scans, `zuraffa_codegen` enforces strict static and semantic compilation gates on both the generator itself and the code it emits. In `analysis_options.yaml`, `unused_import`, `unused_local_variable`, and `dead_code` are elevated to `error` severity, alongside lints such as `prefer_final_locals`, `unnecessary_this`, `avoid_print`, and `prefer_single_quotes`. Both `.github/workflows/ci.yaml` and `.github/workflows/release.yml` execute `dart format --set-exit-if-changed lib bin test` and `dart analyze lib bin test --fatal-infos` on every commit and release tag.

Sources: [analysis_options.yaml](analysis_options.yaml#L1-L13), [ci.yaml](.github/workflows/ci.yaml#L29-L44), [release.yml](.github/workflows/release.yml#L32-L43)

To prevent emitters from passing substring assertions while producing semantically invalid Dart (such as missing imports, uninitialized `final` fields, or instance members emitted at library scope), two `compiles-clean` conformance suites execute the real Dart analyzer over temporary consumer packages:
1. `test/plugins/compiles_clean_test.dart` and `test/plugins/ecosystem_compiles_clean_test.dart` resolve the real Layer 3 `zuraffa` package from `package_config.json` (or the sibling monorepo checkout), run `dart pub get`, and execute `dart analyze` on the combined output of the pure-Dart emitters (`StatePlugin`, `ControllerPlugin`, `ViewPlugin`, `RoutePlugin`, `ModulePlugin`, `PackagePlugin`, `SkeletonPlugin`, `CompositeScaffolder`, and `VocabularySchemaExporter`).
2. `test/plugins/emitted_dart_validity_test.dart` parses the emitted output of all v8 plugins (`MockPlugin`, `DiPlugin`, `CachePlugin`, `SyncPlugin`, `SqlitePlugin`, `StrategyPlugin`, `UseCasePlugin`, `ServicePlugin`) and asserts structural invariants on the AST: zero top-level function declarations, full constructor or inline initialization of all non-late `final` instance fields, and valid declared targets for all index expressions (`x[...]`).

Sources: [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L11-L78), [ecosystem_compiles_clean_test.dart](test/plugins/ecosystem_compiles_clean_test.dart#L12-L98), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L35)

## Machine-Actionable Error and Exit Code Protocol
Conformance failures and runtime contract violations adhere to a strict machine-readable protocol defined in `lib/src/cli/exit_protocol.dart` and `lib/src/core/errors/zfa_misuse_error.dart`. Every non-zero CLI exit code is drawn from a fixed 5-value table (`0` for `success`, `1` for `failure`, `2` for `usage`, `3` for `drift`, and `4` for `conflict`, with legacy code `64` canonicalized to `2`), and every error or violation terminates with an actionable `--> fix: ...` prescription line. `ZfaMisuseError` enforces this at the type level by requiring a `fixHint` argument in its constructor, ensuring that plugin contract mismatches, JIT spawn refusals, and malformed payloads always tell the calling agent or developer how to resolve the issue.

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L50), [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L1-L27), [exit_protocol_test.dart](test/cli/exit_protocol_test.dart#L4-L39)

## Next Steps
Now that you understand how `zuraffa_codegen` enforces its architectural treaty and mechanical conformance scans, continue exploring the assurance and design documentation:
- **[Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline)** — Explore how byte-identical output and checked-in golden fixtures pin generator behavior.
- **[Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate)** — Learn how source-to-test pairing and mutation testing verify test effectiveness.
- **[The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification)** — See how `BoundaryHygieneAuditor` (`ZFA001`–`ZFA008`) and receipt verification compose into the full proof chain.
- **[The Three-Layer Skew Contract and Version Alignment](25-the-three-layer-skew-contract-and-version-alignment)** — Examine how `SkewContract` and `check_three_layer_version_sync.sh` maintain cross-package version and API surface parity.