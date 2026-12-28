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
  const PluginDiscovery({this.only});

  /// When non-null, discovery keeps only the plugins whose id is in this set.
  ///
  /// A make step runs ONE emitter (`zfa make dda.durable`), so the pipeline it
  /// drives must not also emit the other plugins' files.
  final Set<String>? only;

  /// The DDA plugins, in a fixed, deterministic order.
  ///
  /// [fileSystem] is the session filesystem: the durable plugin resolves the
  /// types it references against the imports of the source it scanned.
  /// [coreVersion] is the consumer's locked `zuraffa_core` version, so the
  /// durable emitter can drop the redundant `zorphy_annotation` import from
  /// `8.0.0-dev.68` on.
  List<DdaPlugin> discover({FileSystem? fileSystem, String? coreVersion}) =>
      <DdaPlugin>[
            DIDdaPlugin(),
            RouteDdaPlugin(),
            CacheDdaPlugin(),
            MiddlewareDdaPlugin(),
            DurableDdaPlugin(fileSystem: fileSystem, coreVersion: coreVersion),
          ]
          .where((plugin) => only?.contains(plugin.id) ?? true)
          .toList(growable: false);
}
