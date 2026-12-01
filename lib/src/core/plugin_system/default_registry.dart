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
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presenter/presenter_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

/// A registry holding every built-in emitter with empty inputs.
PluginRegistry zfaDefaultRegistry() {
  final registry = PluginRegistry();
  registry.registerAll([
    EntityPlugin(entities: const []),
    UseCasePlugin(usecases: const []),
    RepositoryPlugin(entities: const []),
    DataSourcePlugin(dataSources: const []),
    ServicePlugin(services: const []),
    ProviderPlugin(providers: const []),
    RoutePlugin(),
    StatePlugin(),
    ViewPlugin(),
    ControllerPlugin(),
    PresenterPlugin(),
    DiPlugin(entities: const []),
    MockPlugin(entities: const []),
    CachePlugin(entities: const []),
    SyncPlugin(entities: const []),
    SqlitePlugin(entities: const []),
    StrategyPlugin(entities: const []),
    I18nPlugin(
      spec: const I18nSpec(className: 'AppStrings', defaultLocale: 'en'),
    ),
  ]);
  return registry;
}
