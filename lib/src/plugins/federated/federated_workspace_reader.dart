/// Reads an existing federated plugin workspace back into a
/// [FederatedPluginSpec] (zuraffa_codegen#751).
///
/// `zfa plugin ci` re-emits the launch CI, scripts and hooks of a workspace it
/// did not create in this process, so it needs the spec the workspace already
/// encodes: the plugin name from its `_platform_interface` member, its
/// platforms from the implementation packages, and the version and Flutter
/// mode from the app-facing pubspec. Reading is the exact inverse of
/// [FederatedWorkspaceEmitter]'s naming, so a workspace it emitted round-trips.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'federated_plugin_spec.dart';

/// Reads one federated plugin workspace.
final class FederatedWorkspaceReader {
  const FederatedWorkspaceReader();

  /// The workspace at [root], or `null` when [root] holds no
  /// `<name>_platform_interface` member to recognize it by.
  FederatedPluginSpec? read(String root) {
    final members = _members(root);
    final interfaces =
        members.keys
            .where((name) => name.endsWith('_platform_interface'))
            .toList()
          ..sort();
    if (interfaces.isEmpty) return null;
    final pluginName = interfaces.first.substring(
      0,
      interfaces.first.length - '_platform_interface'.length,
    );
    final appDirectory = members[pluginName];
    final appPubspec = appDirectory == null
        ? null
        : _pubspec(p.join(appDirectory, 'pubspec.yaml'));
    final dependencies = appPubspec?['dependencies'];
    final platforms = <FederatedPlatform>[
      for (final platform in FederatedPlatform.values)
        if (members.containsKey('${pluginName}_${platform.wireName}')) platform,
    ];
    return FederatedPluginSpec(
      name: pluginName,
      platforms: platforms,
      flutter: dependencies is YamlMap && dependencies.containsKey('flutter'),
      version:
          '${appPubspec?['version'] ?? FederatedPluginSpec.defaultVersion}',
      coreVersion:
          dependencies is YamlMap && dependencies['zuraffa_core'] is String
          ? dependencies['zuraffa_core'] as String
          : FederatedPluginSpec.defaultCoreVersion,
    );
  }

  Map<String, String> _members(String root) {
    final rootPubspec = _pubspec(p.join(root, 'pubspec.yaml'));
    final workspace = rootPubspec?['workspace'];
    final members = <String, String>{};
    if (workspace is YamlList) {
      for (final entry in workspace) {
        if (entry is! String) continue;
        final directory = p.join(root, entry);
        final pubspec = _pubspec(p.join(directory, 'pubspec.yaml'));
        final name = pubspec?['name'];
        if (name is String && pubspec != null) members[name] = directory;
      }
    }
    return members;
  }

  static YamlMap? _pubspec(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      final parsed = loadYaml(file.readAsStringSync());
      return parsed is YamlMap ? parsed : null;
    } on YamlException {
      return null;
    }
  }
}
