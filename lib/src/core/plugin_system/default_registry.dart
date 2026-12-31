/// The default plugin registry the generator ships with.
///
/// Both discoverability surfaces — `zfa catalog --json` (the CLI) and the
/// `zuraffa_catalog` MCP tool — build their catalog from this one registry, so
/// the two never disagree on the plugin set (issue #60). Every built-in emitter
/// is registered with empty inputs; the catalog's symbol sections come from the
/// resolved inputs, while the registry fixes the contractIds and capabilities
/// an agent can rely on.
library;

import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';
import 'package:zuraffa_codegen/src/make/dda_make_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presenter/presenter_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skin/skin_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

/// A registry holding every built-in emitter with empty inputs.
PluginRegistry zfaDefaultRegistry() {
  final registry = PluginRegistry();
  registry.registerAll([
    EntityPlugin(entities: const []),
    UseCasePlugin(usecases: const []),
    AgentToolsPlugin(packs: const []),
    BrowserRpcPlugin(spec: const BrowserRpcSpec(capability: 'Example')),
    RepositoryPlugin(entities: const []),
    DataSourcePlugin(dataSources: const []),
    ServicePlugin(services: const []),
    ProviderPlugin(providers: const []),
    RoutePlugin(),
    StatePlugin(),
    ViewPlugin(),
    ControllerPlugin(),
    PresenterPlugin(),
    DynamicUiPlugin(),
    PresentationTestPlugin(),
    DiPlugin(entities: const []),
    MockPlugin(entities: const []),
    CachePlugin(entities: const []),
    SyncPlugin(entities: const []),
    SqlitePlugin(entities: const []),
    StrategyPlugin(entities: const []),
    // ZCG-010 ecosystem emitters (issue #44). `Capability.ui` is shared, so
    // the TUI screen registers beside the view/controller plugins that also
    // emit UI; Form, Skin and Theme carry their own capabilities.
    FormPlugin(spec: const FormSpec(entity: 'Example')),
    SkinPlugin(),
    ThemePlugin(spec: const ThemeSpec()),
    TuiPlugin(screen: const TuiScreen(name: 'Example')),
    ModulePlugin(module: const ModuleSpec(name: 'example')),
    PackagePlugin(
      package: const PackageSpec(
        name: 'example',
        mode: PackageSpec.defaultMode,
      ),
    ),
    SkeletonPlugin(skeleton: const SkeletonSpec(name: 'example')),
    PlatformPlugin(platform: const PlatformSpec(name: 'example')),
    I18nPlugin(
      spec: const I18nSpec(className: 'AppStrings', defaultLocale: 'en'),
    ),
    // The durable DDA emitter, wired by `zfa make dda.durable` (#1405) and
    // missing here — registering it catalogs it and keeps its runner order off
    // the fallback rank (issue #2203). It provides/depends on no capabilities.
    DdaMakePlugin(plugin: DurableDdaPlugin()),
  ]);
  return registry;
}
