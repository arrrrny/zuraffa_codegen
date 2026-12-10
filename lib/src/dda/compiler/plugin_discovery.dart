/// Stage 2 of the DDA pipeline: discover the DDA plugins to dispatch to.
///
/// Discovery is a pure, deterministic list — the same four plugins in the same
/// order every run — so the generated output is byte-identical for the same
/// input. The [DecoratorDispatcher] consumes exactly this set.
library;

import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/plugins/cache/cache_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/di/di_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/middleware/middleware_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/route/route_dda_plugin.dart';

/// Discovers the built-in DDA plugins.
class PluginDiscovery {
  const PluginDiscovery();

  /// The DDA plugins, in a fixed, deterministic order.
  List<DdaPlugin> discover() => <DdaPlugin>[
    DIDdaPlugin(),
    RouteDdaPlugin(),
    CacheDdaPlugin(),
    MiddlewareDdaPlugin(),
    DurableDdaPlugin(),
  ];
}
