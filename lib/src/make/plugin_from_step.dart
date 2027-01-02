/// Builds a concrete plugin instance from a [MakeStep].
///
/// `zfaDefaultRegistry()` registers every emitter with **empty** inputs, which
/// is what the catalog needs but useless for running one: a step carries a
/// target and a payload, so this is the adapter between the two
/// (zuraffa_codegen#124).
///
/// A plugin that is not wired yet fails loudly with exit `2` instead of
/// planning nothing. Silent no-ops are the defect this whole wave exists to
/// remove — `state` currently plans zero operations and reports success
/// (zuraffa_codegen#126).
library;

import 'dart:io';

import '../core/context/file_system.dart';

import 'package:analyzer/dart/ast/ast.dart'
    show
        ClassDeclaration,
        CompilationUnit,
        FieldDeclaration,
        MethodDeclaration,
        PartDirective;
import 'package:path/path.dart' as p;

import '../cli/cli_runner.dart';
import '../core/ast/entity_field_resolver.dart';
import '../core/ast/file_parser.dart';
import '../core/builder/factories/store_binding_factory.dart';
import '../core/builder/factories/usecase_factory.dart';
import '../core/builder/patterns/common_patterns.dart';
import '../core/builder/patterns/form_patterns.dart';
import '../core/builder/patterns/i18n_patterns.dart';
import '../core/builder/patterns/service_patterns.dart';
import '../core/builder/patterns/theme_patterns.dart';
import '../core/builder/patterns/usecase_patterns.dart';
import '../core/builder/patterns/vpc_patterns.dart';
import '../core/builder/shared/entity_key.dart';
import '../core/builder/shared/naming.dart';
import '../core/plugin_system/plugin_interface.dart';
import '../dda/plugins/durable/durable_dda_plugin.dart';
import '../plugins/agent_tools/agent_tools_plugin.dart';
import '../plugins/browser_rpc/browser_rpc_plugin.dart';
import '../plugins/cache/cache_plugin.dart';
import '../plugins/controller/controller_plugin.dart';
import '../plugins/datasource/datasource_plugin.dart';
import '../plugins/dynamic_ui/dynamic_ui_plugin.dart';
import '../plugins/dynamic_ui/dynamic_ui_spec.dart';
import '../plugins/di/di_plugin.dart';
import '../plugins/entity/entity_plugin.dart';
import '../plugins/entity_descriptor.dart';
import '../plugins/form/form_plugin.dart';
import '../plugins/i18n/i18n_plugin.dart';
import '../plugins/mock/mock_plugin.dart';
import '../plugins/mock/port_spec.dart';
import '../plugins/module/module_plugin.dart';
import '../plugins/package/package_plugin.dart';
import '../plugins/platform/platform_plugin.dart';
import '../plugins/presenter/presenter_plugin.dart';
import '../plugins/presentation_test/presentation_test_plugin.dart';
import '../plugins/presentation_test/presentation_test_spec.dart';
import '../plugins/provider/provider_plugin.dart';
import '../plugins/repository/repository_plugin.dart';
import '../plugins/route/route_plugin.dart';
import '../plugins/service/service_plugin.dart';
import '../plugins/skeleton/skeleton_plugin.dart';
import '../plugins/skin/skin_plugin.dart';
import '../plugins/sqlite/sqlite_plugin.dart';
import '../plugins/state/state_plugin.dart';
import '../plugins/strategy/strategy_plugin.dart';
import '../plugins/sync/sync_plugin.dart';
import '../plugins/theme/theme_plugin.dart';
import '../plugins/tui/tui_plugin.dart';
import '../plugins/usecase/usecase_plugin.dart';
import '../plugins/view/view_plugin.dart';
import 'dda_make_plugin.dart';
import 'make_step.dart';
import 'package_config_lookup.dart';

part 'plugin_from_step_wiring.dart';
part 'plugin_from_step_specs.dart';
part 'plugin_from_step_ui_specs.dart';
part 'plugin_from_step_entities.dart';
part 'plugin_from_step_agents.dart';
part 'plugin_from_step_agents_spec.dart';
part 'plugin_from_step_phase_args.dart';
part 'plugin_from_step_names.dart';
part 'plugin_from_step_dependencies.dart';

/// Constructs the plugin [step] names, or throws [CliUsageException].
///
/// The exception is the contract: an unknown or unwired plugin is a grammar
/// problem (exit `2`), never a quiet success.
