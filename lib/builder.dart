/// The `build_runner` entry library `build.yaml` imports.
///
/// It exposes the [makeBuilder] factory so `dart run build_runner build` drives
/// the same `MakeRunner` seam as `zfa make` and the `zuraffa_make` MCP tool
/// (zuraffa_codegen#124). Kept separate from the main barrel so a consumer that
/// only imports `package:zuraffa_codegen/zuraffa_codegen.dart` does not pull
/// `package:build` into its graph.
library;

export 'src/make/make_builder.dart';
