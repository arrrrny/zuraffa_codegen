/// zuraffa_codegen — the hand-written generator of the Zuraffa v8 framework.
///
/// Reads `zuraffa_core` descriptor types and emits 100% `code_builder`
/// output. Dev-time-only dependency; never ships in a runtime import graph.
library;

export 'src/cli/catalog_command.dart';
export 'src/cli/zfa_cli.dart';
export 'src/core/builder/factories/route_factory.dart';
export 'src/core/builder/factories/vpc_factory.dart';
export 'src/core/builder/patterns/vpc_patterns.dart';
export 'src/core/catalog/zfa_catalog.dart';
export 'src/core/context/context_store.dart';
export 'src/core/context/file_system.dart';
export 'src/core/context/progress_reporter.dart';
export 'src/core/errors/zfa_misuse_error.dart';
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
export 'src/core/plugin_system/zfa_plugin_contract.dart';
export 'src/core/transaction/conflict_detector.dart';
export 'src/core/transaction/file_operation.dart';
export 'src/core/transaction/generation_transaction.dart';
export 'src/core/transaction/source_formatter.dart';
export 'src/core/transaction/transaction_result.dart';
export 'src/dda/compiler/ast_scanner.dart';
export 'src/dda/compiler/build_pipeline.dart';
export 'src/dda/compiler/decorator_dispatcher.dart';
export 'src/dda/compiler/plugin_discovery.dart';
export 'src/dda/compiler/zorphy_decorator_plugin.dart';
export 'src/dda/models/decorator_ast.dart';
export 'src/dda/plugins/cache/cache_dda_plugin.dart';
export 'src/dda/plugins/di/di_dda_plugin.dart';
export 'src/dda/plugins/middleware/middleware_dda_plugin.dart';
export 'src/dda/plugins/route/route_dda_plugin.dart';
export 'src/plugins/cache/cache_plugin.dart';
export 'src/plugins/datasource/datasource_plugin.dart';
export 'src/plugins/di/di_plugin.dart';
export 'src/plugins/emitter_support.dart';
export 'src/plugins/entity/entity_plugin.dart';
export 'src/plugins/entity_descriptor.dart';
export 'src/plugins/mock/mock_plugin.dart';
export 'src/plugins/provider/provider_plugin.dart';
export 'src/plugins/repository/repository_plugin.dart';
export 'src/plugins/service/service_plugin.dart';
export 'src/plugins/sqlite/sqlite_plugin.dart';
export 'src/plugins/strategy/strategy_plugin.dart';
export 'src/plugins/sync/sync_plugin.dart';
export 'src/plugins/usecase/usecase_plugin.dart';
export 'src/version.dart';
