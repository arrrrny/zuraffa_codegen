/// Registration plus topological ordering of plugins by capability.
///
/// The registry is the only place ordering is decided: a plugin's `plan` may
/// read what an earlier plugin planned, and the order is a topological sort
/// of the `dependsOn` graph — never a hand-maintained list that silently
/// drifts when a plugin is added.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';

import 'cycle_exception.dart';
import 'plugin_context.dart';
import 'plugin_interface.dart';
import 'plugin_lifecycle.dart';
import 'topological_sort.dart';

/// A plugin already registered twice.
class DuplicatePluginException implements Exception {
  DuplicatePluginException(this.id);
  final String id;

  @override
  String toString() =>
      'DuplicatePluginException: plugin "$id" is already '
      'registered';
}

/// Two plugins claiming the same capability.
class CapabilityConflictException implements Exception {
  CapabilityConflictException(this.capability, this.first, this.second);
  final Capability capability;
  final String first;
  final String second;

  @override
  String toString() =>
      'CapabilityConflictException: "$first" and "$second" both provide '
      '${capability.name}';
}

/// A `dependsOn` capability no registered plugin provides.
class MissingCapabilityException implements Exception {
  MissingCapabilityException(this.pluginId, this.capability);
  final String pluginId;
  final Capability capability;

  @override
  String toString() =>
      'MissingCapabilityException: plugin "$pluginId" depends on '
      '${capability.name}, which no registered plugin provides';
}

/// A cycle in the `dependsOn` graph.
class PluginCycleException implements Exception {
  PluginCycleException(this.pluginIds);
  final List<String> pluginIds;

  @override
  String toString() =>
      'PluginCycleException: dependency cycle among '
      '${pluginIds.join(', ')}';
}

/// The ordered set of plugins for one generation run.
class PluginRegistry {
  final List<ZuraffaCodegenPlugin> _plugins = [];
  final Map<String, ZuraffaCodegenPlugin> _byId = {};
  final Map<Capability, String> _providerByCapability = {};

  /// Validates [plugin] against the already-committed (or staged) registries,
  /// throwing before any state changes.
  void _validateAgainst(
    Map<String, ZuraffaCodegenPlugin> byId,
    Map<Capability, String> providerByCapability,
    ZuraffaCodegenPlugin plugin,
  ) {
    if (plugin.id.trim().isEmpty) {
      throw ArgumentError.value(plugin.id, 'id', 'plugin id must not be empty');
    }
    if (byId.containsKey(plugin.id)) throw DuplicatePluginException(plugin.id);
    for (final capability in plugin.provides) {
      final existing = providerByCapability[capability];
      if (existing != null && capability.isExclusive) {
        throw CapabilityConflictException(capability, existing, plugin.id);
      }
    }
  }

  /// Registers [plugin], rejecting an empty id, a duplicate id, or an
  /// exclusive capability already claimed by another plugin.
  ///
  /// A shared capability ([Capability.ui]) accepts several providers; the
  /// last registration answers [getById]-style provider lookups, while
  /// ordering places every dependent after all of them.
  void register(ZuraffaCodegenPlugin plugin) {
    _validateAgainst(_byId, _providerByCapability, plugin);
    _plugins.add(plugin);
    _byId[plugin.id] = plugin;
    for (final capability in plugin.provides) {
      _providerByCapability[capability] = plugin.id;
    }
  }

  /// Registers every plugin in [plugins] atomically.
  ///
  /// The whole batch is validated against a staged copy of the registries
  /// first; only if every entry passes do the staged maps replace the live
  /// ones, so a later entry failing (empty id, duplicate id, or a capability
  /// conflict) leaves the registry exactly as it was.
  void registerAll(Iterable<ZuraffaCodegenPlugin> plugins) {
    final batch = plugins.toList();
    final stagedPlugins = <ZuraffaCodegenPlugin>[..._plugins];
    final stagedById = <String, ZuraffaCodegenPlugin>{..._byId};
    final stagedProviders = <Capability, String>{..._providerByCapability};
    for (final plugin in batch) {
      _validateAgainst(stagedById, stagedProviders, plugin);
      stagedPlugins.add(plugin);
      stagedById[plugin.id] = plugin;
      for (final capability in plugin.provides) {
        stagedProviders[capability] = plugin.id;
      }
    }
    _plugins
      ..clear()
      ..addAll(stagedPlugins);
    _byId
      ..clear()
      ..addAll(stagedById);
    _providerByCapability
      ..clear()
      ..addAll(stagedProviders);
  }

  /// The plugin with [id], or null.
  ZuraffaCodegenPlugin? getById(String id) => _byId[id];

  /// Every registered plugin, in registration order.
  List<ZuraffaCodegenPlugin> get plugins => List.unmodifiable(_plugins);

  /// Every capability the registry's plugins provide.
  Set<Capability> get capabilities => Set.unmodifiable(
    _byId.values.expand((plugin) => plugin.provides).toSet(),
  );

  /// The plugins in execution order.
  ///
  /// Orders by `dependsOn` using [topologicalSort] over the capability graph,
  /// with the plugin id as the secondary sort so the tie-break is ours (not the
  /// package's DFS discovery order) and the order is byte-identical across runs
  /// and insertion orders. An unprovided dependency throws
  /// [MissingCapabilityException] before any plugin runs; a cycle throws
  /// [PluginCycleException] carrying exactly the plugin ids in the cycle.
  List<ZuraffaCodegenPlugin> ordered() {
    // A shared capability has several providers; a dependent is ordered after
    // every one of them, so the list keeps all providers rather than the last.
    final capabilityProviders = <Capability, List<ZuraffaCodegenPlugin>>{};
    for (final plugin in _plugins) {
      for (final capability in plugin.provides) {
        capabilityProviders.putIfAbsent(capability, () => []).add(plugin);
      }
    }

    for (final plugin in _plugins) {
      for (final capability in plugin.dependsOn) {
        if (!capabilityProviders.containsKey(capability)) {
          throw MissingCapabilityException(plugin.id, capability);
        }
      }
    }

    // Edge direction: `topologicalSort` places each node after the nodes with
    // edges leading to it, so an edge must point from a provider to the plugin
    // that consumes it — i.e. `edges(provider)` is the provider's dependents.
    // A Set (not a List) so a plugin depending on two capabilities the same
    // provider supplies is not pushed into the edge list twice; duplicates
    // would violate `topologicalSort`'s precondition.
    final dependents = <ZuraffaCodegenPlugin, Set<ZuraffaCodegenPlugin>>{
      for (final plugin in _plugins) plugin: <ZuraffaCodegenPlugin>{},
    };
    for (final plugin in _plugins) {
      for (final capability in plugin.dependsOn) {
        for (final provider in capabilityProviders[capability]!) {
          dependents[provider]!.add(plugin);
        }
      }
    }

    try {
      final ordered = topologicalSort<ZuraffaCodegenPlugin>(
        _plugins,
        (plugin) => dependents[plugin]!,
        secondarySort: (a, b) => a.id.compareTo(b.id),
      );
      return List.unmodifiable(ordered);
    } on CycleException<ZuraffaCodegenPlugin> catch (cycle) {
      throw PluginCycleException([for (final plugin in cycle.cycle) plugin.id]);
    }
  }

  /// Validates every plugin in execution order, merging every failure.
  Future<ValidationResult> validateAll(GenerationContext generation) async {
    final context = PluginContext(
      generation: generation,
      capabilities: capabilities,
    );
    var result = ValidationResult.success();
    for (final plugin in ordered()) {
      result = result.merge(await plugin.validate(context));
    }
    return result;
  }
}
