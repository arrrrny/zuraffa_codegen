/// Registration plus topological ordering of plugins by capability.
///
/// The registry is the only place ordering is decided: a plugin's `plan` may
/// read what an earlier plugin planned, and the order is a topological sort
/// of the `dependsOn` graph — never a hand-maintained list that silently
/// drifts when a plugin is added.
library;

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';

import 'plugin_context.dart';
import 'plugin_interface.dart';
import 'plugin_lifecycle.dart';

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

  /// Registers [plugin], rejecting a duplicate id or a capability already
  /// claimed by another plugin.
  void register(ZuraffaCodegenPlugin plugin) {
    if (_byId.containsKey(plugin.id)) throw DuplicatePluginException(plugin.id);
    for (final capability in plugin.provides) {
      final existing = _providerByCapability[capability];
      if (existing != null) {
        throw CapabilityConflictException(capability, existing, plugin.id);
      }
    }
    _plugins.add(plugin);
    _byId[plugin.id] = plugin;
    for (final capability in plugin.provides) {
      _providerByCapability[capability] = plugin.id;
    }
  }

  /// Registers every plugin in [plugins].
  void registerAll(Iterable<ZuraffaCodegenPlugin> plugins) {
    for (final plugin in plugins) {
      register(plugin);
    }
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
  /// Sorts by `dependsOn` using a depth-first topological sort that reports
  /// the actual cycle instead of overflowing the stack. An unprovided
  /// dependency throws [MissingCapabilityException] before any plugin runs.
  List<ZuraffaCodegenPlugin> ordered() {
    final capabilityProvider = {
      for (final plugin in _plugins)
        for (final capability in plugin.provides) capability: plugin,
    };

    for (final plugin in _plugins) {
      for (final capability in plugin.dependsOn) {
        if (!capabilityProvider.containsKey(capability)) {
          throw MissingCapabilityException(plugin.id, capability);
        }
      }
    }

    final ordered = <ZuraffaCodegenPlugin>[];
    final done = <String>{};
    final stack = <String>[];

    void visit(ZuraffaCodegenPlugin plugin) {
      if (done.contains(plugin.id)) return;
      final index = stack.indexOf(plugin.id);
      if (index >= 0) {
        throw PluginCycleException([...stack.sublist(index), plugin.id]);
      }
      stack.add(plugin.id);
      for (final capability in plugin.dependsOn) {
        final provider = capabilityProvider[capability];
        if (provider != null) visit(provider);
      }
      stack.removeLast();
      done.add(plugin.id);
      ordered.add(plugin);
    }

    for (final plugin in _plugins) {
      visit(plugin);
    }
    return List.unmodifiable(ordered);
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
