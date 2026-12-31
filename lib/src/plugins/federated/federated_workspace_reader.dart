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
    final description =
        appPubspec?['description'] is String
            ? appPubspec!['description'] as String
            : null;
    return FederatedPluginSpec(
      name: pluginName,
      org: _org(members, pluginName) ?? 'com.example',
      platforms: platforms,
      flutter: dependencies is YamlMap && dependencies.containsKey('flutter'),
      version:
          '${appPubspec?['version'] ?? FederatedPluginSpec.defaultVersion}',
      coreVersion:
          dependencies is YamlMap && dependencies['zuraffa_core'] is String
          ? dependencies['zuraffa_core'] as String
          : FederatedPluginSpec.defaultCoreVersion,
      description: description,
    );
  }

  /// The organization recorded in the Android application id of the Android
  /// implementation, or null when the workspace has none to recover it from.
  String? _org(Map<String, String> members, String pluginName) {
    final android = members['${pluginName}_android'];
    if (android == null) return null;
    final packageId =
        _pubspec(p.join(android, 'pubspec.yaml'))?['flutter']?['plugin']
            ?['platforms']?['android']?['package'];
    if (packageId is! String) return null;
    final suffix = '.$pluginName';
    return packageId.endsWith(suffix)
        ? packageId.substring(0, packageId.length - suffix.length)
        : null;
  }

  Map<String, String> _members(String root) {
    final rootPubspec = _pubspec(p.join(root, 'pubspec.yaml'));
    final members = <String, String>{};
    final rootName = rootPubspec?['name'];
    if (rootName is String) members[rootName] = root;
    final workspace = rootPubspec?['workspace'];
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
