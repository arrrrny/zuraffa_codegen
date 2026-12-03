This page explains how zuraffa_codegen turns typed `code_builder` specs into deterministic Dart source, and how the transaction layer formats, validates, and commits that source safely. It focuses on the emission seam and formatting pipeline used by built-in plugins.

## Emission Pipeline Overview
The architecture separates **spec construction** from **source emission** and **disk commit**. Plugins call factory/pattern helpers to build specs, then pass those specs to `CodeBuilderFactory.emit` to get source text for `FileOperation` content. The transaction later formats every Dart payload through `SourceFormatter` before writes, which makes formatting a pre-commit gate rather than a post-write cleanup.

```mermaid
flowchart LR
  A[Plugin plan] --> B[Factory + Pattern Specs]
  B --> C[CodeBuilderFactory.emit]
  C --> D[FileOperation content]
  D --> E[GenerationTransaction validate]
  E --> F[SourceFormatter format all Dart]
  F --> G[Atomic write or rollback]
```

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L106), [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L44-L57), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L157)

## The Single Emission Choke Point
`CodeBuilderFactory.emit` is intentionally the only conversion point from `Spec` to text. It creates a null-safety-aware `DartEmitter`, renders the spec to a sink, then formats the rendered source with `DartFormatter` at the latest language version. If formatting fails because the fragment is not a full compilation unit, it returns the unformatted rendered source instead of failing emission.

This design gives deterministic output for a fixed spec and formatter version while keeping fragment emission usable for helper-level tests. It also enforces the repository rule that generated code is not assembled through manual string concatenation.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L106), [pubspec.yaml](pubspec.yaml#L8-L19)

## Typed Spec Construction Before Emission
Factories and shared patterns build all structural code shapes before emission. Common helpers construct classes, methods, fields, parameter placement, and typed references in one place, reducing shape drift across plugins. `SpecLibrary` centralizes package URI selection for emitted symbols so import origins remain stable and auditable.

The `buildMethod` helper explicitly routes positional parameters to required parameters and named parameters to optional parameters, avoiding invalid `[int count]` output for ordinary positional inputs. `buildConstField` requires an assignment to prevent invalid uninitialized constants.

| Builder Concern | Helper | Determinism Impact |
|---|---|---|
| Class shape | `buildClass` | Stable modifier and member ordering |
| Method parameters | `buildMethod` | Correct required vs optional placement |
| Constants | `buildConstField` | No uninitialized `static const` |
| Imports | `SpecLibrary` | Single-source package URIs |

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L12-L85), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L54), [common_patterns.dart](lib/src/core/builder/patterns/common_patterns.dart#L30-L97)

## Transaction Formatting Gate
`GenerationTransaction` treats formatting as a validation phase before mutation. During commit it first validates conflicts, then formats all `.dart` operations, and only afterward applies writes. Any format error aborts before the first write, preserving all-or-nothing behavior.

For `append` operations, formatting is performed against the **resolved file content**, not the fragment alone. This is crucial for fragments like a lone closing brace that are valid only in file context. The formatted resolved content is stored as an update operation while preserving plan evidence for rollback correctness.

| Stage | Behavior | Failure Mode |
|---|---|---|
| Validate | Duplicate and drift checks | Stop before format/write |
| Format all | Dart payload formatting | Abort batch before writes |
| Apply | Sequential writes | Rollback applied operations |

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L53-L85), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L94-L194), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L114-L154)

## Formatting Seam and Diagnostics
`SourceFormatter` is the narrow seam used by transactions. The production implementation `DartFormatterSeam` delegates to `dart_style` with latest language version and optional path metadata for diagnostics. Tests can substitute a fake formatter to verify orchestration without invoking the real formatter.

This seam provides two benefits: deterministic production formatting and high-speed, deterministic unit testing of transaction behavior. The formatter API also makes parse failures explicit, which the transaction converts into batch failure messages.

Sources: [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L27), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L107-L117)

## Determinism and Validity Gates
The test suite pins both determinism and validity. Factory tests assert that identical specs emit identical bytes, while golden tests pin exact emitted source for representative service and use-case outputs. A separate validity gate parses emitted plugin outputs and checks structural invariants that commonly break compilation.

The no-`StringBuffer` conformance scan enforces that emission paths remain `code_builder`-based across `lib/` and `bin/`, with only a documented tool-runner exemption. Together these gates protect deterministic formatting from regressions in both style and structure.

| Gate | What It Protects |
|---|---|
| Same-spec emit test | Byte stability |
| Golden emission tests | Exact method/class body shape |
| Structural validity test | Parseability and key compile invariants |
| StringBuffer scan | No manual emission path |

Sources: [code_builder_factory_test.dart](test/core/builder/code_builder_factory_test.dart#L36-L111), [emitted_factory_golden_test.dart](test/core/builder/factories/emitted_factory_golden_test.dart#L20-L137), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L35), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L80)

## Practical Mental Model
Treat emission as a pure transformation: **spec in, deterministic source out**. Treat transaction commit as a guarded delivery process: **validate, format, then write**. If you add a new plugin or factory, build specs through existing factory/pattern helpers, emit through `CodeBuilderFactory.emit`, and let `GenerationTransaction` handle formatting and atomicity.

For the next step, continue with [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities), then review [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library) for deeper factory design patterns.