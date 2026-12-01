/// zuraffa_codegen — the hand-written generator of the Zuraffa v8 framework.
///
/// Reads `zuraffa_core` descriptor types and emits 100% `code_builder`
/// output. Dev-time-only dependency; never ships in a runtime import graph.
library;

export 'src/cli/zfa_cli.dart';
export 'src/core/builder/factories/route_factory.dart';
export 'src/core/builder/factories/vpc_factory.dart';
export 'src/core/builder/patterns/vpc_patterns.dart';
export 'src/core/context/context_store.dart';
export 'src/core/context/file_system.dart';
export 'src/core/context/progress_reporter.dart';
export 'src/core/generation/generation_context.dart';
export 'src/plugins/controller/controller_plugin.dart';
export 'src/plugins/presenter/presenter_plugin.dart';
export 'src/plugins/route/route_plugin.dart';
export 'src/plugins/state/state_plugin.dart';
export 'src/plugins/view/view_plugin.dart';
export 'src/mutation/mutation_gate.dart';
export 'src/core/plugin_system/capability.dart';
export 'src/core/plugin_system/plugin_context.dart';
export 'src/core/plugin_system/plugin_interface.dart';
export 'src/core/plugin_system/plugin_lifecycle.dart';
export 'src/core/plugin_system/plugin_registry.dart';
export 'src/core/transaction/conflict_detector.dart';
export 'src/core/transaction/file_operation.dart';
export 'src/core/transaction/generation_transaction.dart';
export 'src/core/transaction/source_formatter.dart';
export 'src/core/transaction/transaction_result.dart';
export 'src/version.dart';
