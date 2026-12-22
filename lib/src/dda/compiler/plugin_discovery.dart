/// Stage 2 of the DDA pipeline: discover the DDA plugins to dispatch to.
///
/// Discovery is a pure, deterministic list — the same four plugins in the same
/// order every run — so the generated output is byte-identical for the same
/// input. The [DecoratorDispatcher] consumes exactly this set.
library;

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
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
  ///
  /// [fileSystem] is the session filesystem: the durable plugin resolves the
  /// types it references against the imports of the source it scanned.
  List<DdaPlugin> discover({FileSystem? fileSystem}) => <DdaPlugin>[
    DIDdaPlugin(),
    RouteDdaPlugin(),
    CacheDdaPlugin(),
    MiddlewareDdaPlugin(),
    DurableDdaPlugin(fileSystem: fileSystem),
  ];
}
