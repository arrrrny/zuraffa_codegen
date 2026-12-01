/// A deterministic, JSON-able inventory of a generation run's symbols.
///
/// `zfa catalog --json` is the discoverability surface an agent reads to learn
/// what a build can emit without reverse-engineering the plugin graph. The
/// catalog is derived from a [PluginRegistry] and is fully ordered: plugins,
/// capabilities and contractIds are sorted, so the same registry always
/// produces byte-identical JSON.
library;

import 'dart:convert';

import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

/// The full symbol set a registry can emit, in a stable order.
class ZfaCatalog {
  /// A catalog over [plugins], [capabilities] and [contractIds], each sorted.
  const ZfaCatalog({
    required this.plugins,
    required this.capabilities,
    required this.contractIds,
  });

  /// Builds a catalog from [registry], sorting every section.
  factory ZfaCatalog.fromRegistry(PluginRegistry registry) {
    final plugins =
        registry.plugins
            .map(
              (p) => <String, Object?>{
                'id': p.id,
                'name': p.name,
                'provides': p.provides.map((c) => c.name).toList()..sort(),
                'dependsOn': p.dependsOn.map((c) => c.name).toList()..sort(),
              },
            )
            .toList()
          ..sort((a, b) => (a['id']! as String).compareTo(b['id']! as String));

    final capabilities = registry.capabilities.map((c) => c.name).toList()
      ..sort();

    final contractIds = registry.plugins.map((p) => p.id).toList()..sort();

    return ZfaCatalog(
      plugins: plugins,
      capabilities: capabilities,
      contractIds: contractIds,
    );
  }

  /// One entry per plugin: its id, name, provided and required capabilities.
  final List<Map<String, Object?>> plugins;

  /// Every capability the registry's plugins provide, sorted.
  final List<String> capabilities;

  /// One stable contractId per plugin, sorted.
  final List<String> contractIds;

  /// This catalog as a JSON object.
  Map<String, Object?> toJson() => {
    'plugins': plugins,
    'capabilities': capabilities,
    'contractIds': contractIds,
  };

  /// This catalog as indented JSON text.
  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());
}
