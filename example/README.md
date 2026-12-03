# zuraffa_codegen example

A runnable tour of the generator's public surface. Every section exercises real
generator code and **checks** its outcome, so this is a test as much as a demo:
it exits non-zero the moment the catalog stops behaving the way this README
claims.

```bash
dart pub get
dart run
```

It depends on the generator by path (`../`), so it always runs against the
working copy in this checkout — never a published version.

## What it shows

`bin/zuraffa_codegen_example.dart` builds the same catalog
`dart run zuraffa_codegen:zfa catalog --json` prints, from two inputs:

| Step | Surface | Check |
| --- | --- | --- |
| Registry | `zfaDefaultRegistry()` | every built-in emitter is registered, one contractId each |
| Symbols | `ZfaCatalogInput`, `ZfaEntitySymbol`, `ZfaFieldSymbol`, `ZfaRouteSymbol` | the resolved `Product` entity keeps its principal key and fields |
| Derivation | `ZfaCatalog.repositories`, `.datasources` | `ProductRepository` and the remote/local/mock data sources are derived from the entity name, never declared |
| Determinism | `ZfaCatalog.fromSymbols`, `.toJsonString()` | rebuilding from the same input yields byte-identical JSON |

## Why the catalog

The generator turns `zuraffa_core` descriptors into Dart source; that needs a
project on disk. The catalog is the one surface that answers "what can a build
emit?" **without** writing anything — which is exactly why the CLI
(`zfa catalog --json`) and the `zuraffa_catalog` MCP tool both build it from the
same registry, and why it makes a self-contained example.

For the emitting side, run the CLI against a real app:

```bash
dart run zuraffa_codegen:zfa init my_app
cd my_app && dart run zuraffa_codegen:zfa verify
```
