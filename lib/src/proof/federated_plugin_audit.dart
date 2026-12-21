/// The `ZFA019` federated-plugin workspace audit (zuraffa_codegen#751).
///
/// `BoundaryHygieneAuditor` proves one file at a time; a federated plugin is
/// proved across a whole workspace, where the defects are disagreements
/// *between* files: an unendorsed platform package, a platform interface that
/// forgot its token, a member version that drifted, a committed override, a
/// `ZfaModule` whose `stop()` leaks the platform, or a launch CI that is not
/// hardened. This audit owns that tree-level reading and reports one
/// [FederatedPluginFinding] per disagreement.
///
/// A tree that is not a federated plugin workspace finds nothing: the audit
/// keys on a `<name>_platform_interface` member, so every ordinary package and
/// app repository stays silent.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../plugins/federated/federated_plugin_spec.dart';

/// One `ZFA019` finding: the repo-relative [path] it is attributed to and the
/// [message] naming the disagreement.
typedef FederatedPluginFinding = ({String path, String message});

/// Audits [root] as a federated plugin workspace.
final class FederatedPluginAudit {
  /// Creates the audit over [root].
  const FederatedPluginAudit({required this.root});

  /// The workspace root to audit.
  final String root;

  /// The workspace findings, sorted by `(path, message)`; empty when [root] is
  /// not a federated plugin workspace or it is clean.
  List<FederatedPluginFinding> findings() {
    final workspace = _Workspace.discover(root);
    if (workspace == null) return const [];
    final out = <FederatedPluginFinding>[];
    _auditInterface(workspace, out);
    _auditEndorsement(workspace, out);
    _auditLockstep(workspace, out);
    _auditDependencies(workspace, out);
    _auditModule(workspace, out);
    _auditLaunchCi(workspace, out);
    out.sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      return byPath != 0 ? byPath : a.message.compareTo(b.message);
    });
    return List.unmodifiable(out);
  }

  void _auditInterface(_Workspace workspace, List<FederatedPluginFinding> out) {
    final expected = '${workspace.pluginName}_platform_interface';
    if (!workspace.members.containsKey(expected)) {
      final found =
          workspace.members.keys
              .where((name) => name.contains('platform'))
              .toList()
            ..sort();
      out.add((
        path: 'pubspec.yaml',
        message:
            'the platform interface package must be named "$expected", '
            'found ${found.isEmpty ? 'none' : found.join(', ')}',
      ));
      return;
    }
    final directory = workspace.members[expected]!;
    final sources = _dartSources(p.join(directory, 'lib'));
    final declaresToken = sources.any(
      (source) =>
          source.contains('verifyToken') || source.contains('ZfaPlatformPort'),
    );
    if (!declaresToken) {
      out.add((
        path: _relative(workspace.root, p.join(directory, 'lib')),
        message:
            'the platform interface declares no verifyToken (or '
            'ZfaPlatformPort): every implementation could replace the '
            'contract without proving it extends it',
      ));
    }
  }

  void _auditEndorsement(
    _Workspace workspace,
    List<FederatedPluginFinding> out,
  ) {
    final appPubspec = workspace.appFacingPubspec;
    final appPath = p.join(
      workspace.appFacingDirectory ?? workspace.root,
      'pubspec.yaml',
    );
    if (appPubspec == null) {
      out.add((
        path: _relative(workspace.root, appPath),
        message:
            'the workspace has no app-facing package named '
            '"${workspace.pluginName}"',
      ));
      return;
    }
    final dependencies = appPubspec['dependencies'];
    final isFlutter =
        dependencies is YamlMap && dependencies.containsKey('flutter');
    final flutter = appPubspec['flutter'];
    final plugin = flutter is YamlMap ? flutter['plugin'] : null;
    final platforms = plugin is YamlMap ? plugin['platforms'] : null;
    final implementations = workspace.members.keys.where(
      (name) => _platformOf(workspace.pluginName, name) != null,
    );
    if (isFlutter && platforms is! YamlMap) {
      out.add((
        path: _relative(workspace.root, appPath),
        message:
            'the app-facing package is a Flutter plugin but declares no '
            'flutter.plugin.platforms block to endorse its implementations',
      ));
      return;
    }
    if (platforms is! YamlMap) return;
    for (final implementation in implementations) {
      final platform = _platformOf(workspace.pluginName, implementation)!;
      final entry = platforms[platform];
      final endorsed = entry is YamlMap ? entry['default_package'] : null;
      if (endorsed != implementation) {
        out.add((
          path: _relative(workspace.root, appPath),
          message:
              'the "$platform" platform endorses '
              '"${endorsed ?? 'nothing'}" instead of "$implementation"',
        ));
      }
    }
  }

  void _auditLockstep(_Workspace workspace, List<FederatedPluginFinding> out) {
    final versions = <String, Object?>{
      for (final entry in workspace.pubspecs.entries)
        entry.key: entry.value['version'],
    };
    final appPubspec = workspace.appFacingPubspec;
    if (appPubspec != null &&
        !workspace.pubspecs.containsKey(workspace.pluginName)) {
      versions[workspace.pluginName] = appPubspec['version'];
    }
    final declared = versions.values.whereType<Object>().toSet();
    if (declared.length == 1 && !versions.values.contains(null)) return;
    out.add((
      path: 'pubspec.yaml',
      message:
          'workspace members are not in lockstep: '
          '${(versions.entries.toList()..sort((a, b) => a.key.compareTo(b.key))).map((entry) => '${entry.key}=${entry.value ?? '<none>'}').join(', ')}',
    ));
  }

  void _auditDependencies(
    _Workspace workspace,
    List<FederatedPluginFinding> out,
  ) {
    for (final entry in workspace.pubspecs.entries) {
      final path = _relative(
        workspace.root,
        p.join(workspace.members[entry.key]!, 'pubspec.yaml'),
      );
      final overrides = entry.value['dependency_overrides'];
      if (overrides is YamlMap && overrides.isNotEmpty) {
        out.add((
          path: path,
          message:
              'commits dependency_overrides '
              '(${overrides.keys.join(', ')}): a workspace resolves its '
              'members by path, an override pins them to one machine',
        ));
      }
      for (final section in const [
        'dependencies',
        'dev_dependencies',
        'dependency_overrides',
      ]) {
        final dependencies = entry.value[section];
        if (dependencies is! YamlMap) continue;
        for (final dependency in dependencies.entries) {
          final name = '${dependency.key}';
          final constraint = '${dependency.value}';
          final v7 = name.startsWith('zuraffa') && _pinsMajor(constraint, 7);
          final v2 =
              (name == 'zorphy' || name == 'zorphy_annotation') &&
              _pinsMajor(constraint, 2);
          if (v7 || v2) {
            out.add((
              path: path,
              message:
                  'declares "$name: $constraint" — a v7/v2 constraint on the '
                  'v8 line',
            ));
          }
        }
      }
    }
  }

  void _auditModule(_Workspace workspace, List<FederatedPluginFinding> out) {
    final directory = workspace.appFacingDirectory;
    if (directory == null) return;
    final sources = _dartSources(p.join(directory, 'lib'));
    final modules = sources
        .where((source) => source.contains('extends ZfaModule'))
        .toList();
    if (modules.isEmpty) {
      out.add((
        path: _relative(workspace.root, p.join(directory, 'lib')),
        message:
            'the app-facing package declares no ZfaModule (extends ZfaModule) '
            'to own the plugin lifecycle',
      ));
      return;
    }
    for (final source in modules) {
      // A module that never names the platform contract owns no platform
      // lifecycle: `ZfaModule.stop()` is a no-op default, so there is nothing
      // to override or dispose (zuraffa_agent's package module registers
      // descriptors and reactions only, #1267).
      if (!_ownsPlatform(workspace, source)) continue;
      if (!RegExp(r'Future<void>\s+stop\s*\(').hasMatch(source)) {
        out.add((
          path: _relative(workspace.root, p.join(directory, 'lib')),
          message: 'the ZfaModule does not override stop()',
        ));
      } else if (!source.contains('dispose(')) {
        out.add((
          path: _relative(workspace.root, p.join(directory, 'lib')),
          message:
              'the ZfaModule.stop() does not dispose the platform contract',
        ));
      }
    }
  }

  void _auditLaunchCi(_Workspace workspace, List<FederatedPluginFinding> out) {
    final workflows = p.join(workspace.root, '.github', 'workflows');
    final ci = File(p.join(workflows, 'ci.yml'));
    final path = _relative(workspace.root, ci.path);
    if (!ci.existsSync()) {
      out.add((
        path: path,
        message:
            'no hardened launch CI: .github/workflows/ci.yml is missing '
            '(a SHA-pinned caller of zuraffa_ci and the mutation gate)',
      ));
    } else {
      _auditCiFile(path, ci.readAsStringSync(), out);
    }

    final mutation = File(p.join(workflows, 'mutation.yml'));
    final mutationPath = _relative(workspace.root, mutation.path);
    final mutationExists = mutation.existsSync();
    final mutationText = mutationExists ? mutation.readAsStringSync() : '';
    final mutationMissing = <String>[
      if (!mutationExists) '.github/workflows/mutation.yml',
      if (mutationExists &&
          !mutationText.contains(
            'arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml@',
          ))
        'the reusable mutation caller',
      if (mutationExists && !mutationText.contains('mode: diff')) 'mode: diff',
      if (mutationExists &&
          !RegExp(
            r'arrrrny/zuraffa_mutation_gate/\.github/workflows/'
            r'reusable-mutation\.yml@[0-9a-f]{40}$',
            multiLine: true,
          ).hasMatch(mutationText))
        'a SHA-pinned mutation caller',
    ];
    if (mutationMissing.isNotEmpty) {
      out.add((
        path: mutationPath,
        message:
            'the mutation gate is not wired: missing '
            '${mutationMissing.join('; ')}',
      ));
    }

    final localCi = File(p.join(workspace.root, 'scripts', 'local_ci.sh'));
    if (!localCi.existsSync()) {
      out.add((
        path: _relative(workspace.root, localCi.path),
        message: 'no local gate: scripts/local_ci.sh is missing',
      ));
    }
  }

  /// The pin, privilege and caller rules one `ci.yml` must satisfy.
  void _auditCiFile(
    String path,
    String text,
    List<FederatedPluginFinding> out,
  ) {
    final missing = <String>[
      if (!text.contains('permissions:')) 'a least-privilege permissions block',
      if (!text.contains('contents: read')) 'contents: read',
      if (!text.contains(
        'arrrrny/zuraffa_ci/.github/workflows/'
        'reusable-federated-plugin.yml@',
      ))
        'the zuraffa_ci reusable workflow caller',
    ];
    final unpinned = RegExp(r'uses:\s*([^\s#]+)')
        .allMatches(text)
        .map((m) => m.group(1)!)
        .where((action) => !RegExp(r'@[0-9a-f]{40}$').hasMatch(action))
        .toList();
    if (unpinned.isNotEmpty) {
      missing.add('SHA-pinned Actions (unpinned: ${unpinned.join(', ')})');
    }
    if (missing.isNotEmpty) {
      out.add((
        path: path,
        message: 'the launch CI is not hardened: missing ${missing.join('; ')}',
      ));
    }
  }

  /// Whether [source] participates in the workspace's platform contract: it
  /// imports the platform interface package, names one of the contract types
  /// that package declares (`SharePlatform`, `SharePlatformFailure`), or names
  /// a v8 platform port (`ZuraffaAgentPlatformPort`). Only a module that owns
  /// the contract has a platform lifecycle to dispose.
  static bool _ownsPlatform(_Workspace workspace, String source) {
    if (_platformImport(workspace).hasMatch(_code(source, keepStrings: true))) {
      return true;
    }
    final code = _code(source);
    if (_platformPort.hasMatch(code)) return true;
    return _platformContractNames(workspace)
        .any((name) => RegExp('\\b${RegExp.escape(name)}\\w*').hasMatch(code));
  }

  /// The import (or export) of the workspace's platform interface package.
  static RegExp _platformImport(_Workspace workspace) => RegExp(
    '^\\s*(?:import|export)\\s+[\'"]package:'
    '${RegExp.escape(workspace.pluginName)}_platform_interface/',
    multiLine: true,
  );

  /// The platform contract type names the interface package itself declares
  /// (`SharePlatform`, `SharePlatformFailure`, `FakeSharePlatform`), read from
  /// its own sources. A module naming one of them owns the contract; a module
  /// naming an unrelated SDK type (`TargetPlatform`, `PlatformException`) does
  /// not.
  static Set<String> _platformContractNames(_Workspace workspace) {
    final directory =
        workspace.members['${workspace.pluginName}_platform_interface'];
    if (directory == null) return const {};
    return {
      for (final source in _dartSources(p.join(directory, 'lib')))
        for (final match in _declaredType.allMatches(_code(source)))
          if (!match.group(1)!.startsWith('_') &&
              match.group(1)!.contains('Platform'))
            match.group(1)!,
    };
  }

  static final RegExp _declaredType = RegExp(
    r'\b(?:abstract\s+|base\s+|final\s+|sealed\s+|interface\s+)*'
    r'(?:class|mixin|enum|typedef|extension\s+type)\s+([A-Za-z_]\w*)',
  );

  /// A platform contract port (`ZfaPlatformPort`, `ZuraffaAgentPlatformPort`):
  /// the v8 kernel shape no unrelated SDK type uses.
  static final RegExp _platformPort = RegExp(r'\b[A-Z]\w*PlatformPort\b');

  /// [source] with comments removed, and string literals blanked unless
  /// [keepStrings] is set. Contract checks read code, never prose: a comment
  /// or a message naming `PlatformException` must not count as naming the
  /// platform contract.
  static String _code(String source, {bool keepStrings = false}) {
    final chunks = <String>[];
    var index = 0;
    while (index < source.length) {
      final char = source[index];
      if (char == '/' && source.startsWith('//', index)) {
        final end = source.indexOf('\n', index);
        index = end < 0 ? source.length : end;
        continue;
      }
      if (char == '/' && source.startsWith('/*', index)) {
        final end = source.indexOf('*/', index + 2);
        index = end < 0 ? source.length : end + 2;
        chunks.add(' ');
        continue;
      }
      if (char == "'" || char == '"') {
        final start = index;
        final raw = index > 0 && source[index - 1] == 'r';
        final triple = source.startsWith(char + char + char, index);
        final delimiter = triple ? char + char + char : char;
        var cursor = index + delimiter.length;
        while (cursor < source.length) {
          if (!raw && source[cursor] == r'\') {
            cursor += 2;
            continue;
          }
          if (source.startsWith(delimiter, cursor)) {
            cursor += delimiter.length;
            break;
          }
          cursor++;
        }
        index = cursor > source.length ? source.length : cursor;
        chunks.add(keepStrings ? source.substring(start, index) : ' ');
        continue;
      }
      chunks.add(char);
      index++;
    }
    return chunks.join();
  }

  /// Whether [constraint] pins major version [major].
  static bool _pinsMajor(String constraint, int major) {
    final normalized = constraint.trim().replaceAll(RegExp(r'^[\^>=<\s]+'), '');
    return normalized.startsWith('$major.');
  }

  /// The platform token in [member] (`share_android` → `android`), or `null`
  /// when [member] is not an implementation of [plugin].
  static String? _platformOf(String plugin, String member) {
    final prefix = '${plugin}_';
    if (!member.startsWith(prefix)) return null;
    final suffix = member.substring(prefix.length);
    return FederatedPlatform.values.any(
          (platform) => platform.wireName == suffix,
        )
        ? suffix
        : null;
  }

  /// Every Dart source under [directory], sorted, as raw text. Bounded to the
  /// package's own `lib/` tree.
  static List<String> _dartSources(String directory) {
    final dir = Directory(directory);
    if (!dir.existsSync()) return const [];
    final files =
        dir
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return [for (final file in files) file.readAsStringSync()];
  }

  static String _relative(String root, String path) =>
      p.relative(path, from: root).replaceAll(r'\', '/');
}

/// The federated workspace discovered at a root.
final class _Workspace {
  const _Workspace({
    required this.root,
    required this.pluginName,
    required this.members,
    required this.pubspecs,
  });

  final String root;
  final String pluginName;

  /// Package name → absolute directory.
  final Map<String, String> members;

  /// Package name → parsed pubspec.
  final Map<String, YamlMap> pubspecs;

  /// The app-facing package directory: the `<pluginName>` workspace member
  /// when one exists under `packages/`, else the audit root itself when its
  /// own package is named `<pluginName>` (the fleet federated layout).
  String? get appFacingDirectory {
    final member = members[pluginName];
    if (member != null) return member;
    return _readPubspec(p.join(root, 'pubspec.yaml'))?['name'] == pluginName
        ? root
        : null;
  }

  /// The app-facing package pubspec, or `null` when no package is named
  /// `<pluginName>`.
  YamlMap? get appFacingPubspec {
    final directory = appFacingDirectory;
    if (directory == null) return null;
    return pubspecs[pluginName] ??
        _readPubspec(p.join(directory, 'pubspec.yaml'));
  }

  static _Workspace? discover(String root) {
    final declared = _workspaceMembers(root);
    final members = Map<String, String>.of(
      declared.isNotEmpty ? declared : _directoryMembers(root),
    );
    // The workspace root is a package like any other, but `pub` rejects it as
    // a `workspace:` entry ("workspace members must be subdirectories"), so
    // it can only ever be a member by discovery. Include it whenever its
    // pubspec is readable so member-scoped audits see it too.
    final rootName = _readPubspec(p.join(root, 'pubspec.yaml'))?['name'];
    if (rootName is String) members.putIfAbsent(rootName, () => root);
    if (members.isEmpty) return null;
    final interfaces =
        members.keys
            .where((name) => name.endsWith('_platform_interface'))
            .toList()
          ..sort();
    // A workspace whose interface package is misnamed (`_platform` instead of
    // `_platform_interface`) is still recognized, so the naming disagreement is
    // reportable instead of silently read as "not a federated workspace".
    final misnamed = interfaces.isEmpty
        ? (members.keys.where((name) => name.endsWith('_platform')).toList()
            ..sort())
        : const <String>[];
    final candidates = interfaces.isEmpty ? misnamed : interfaces;
    if (candidates.isEmpty) return null;
    final suffix = interfaces.isEmpty ? '_platform' : '_platform_interface';
    final pluginName = candidates.first.substring(
      0,
      candidates.first.length - suffix.length,
    );
    final pubspecs = <String, YamlMap>{};
    for (final entry in members.entries) {
      final pubspec = _readPubspec(p.join(entry.value, 'pubspec.yaml'));
      if (pubspec != null) pubspecs[entry.key] = pubspec;
    }
    return _Workspace(
      root: root,
      pluginName: pluginName,
      members: members,
      pubspecs: pubspecs,
    );
  }

  /// Members declared by the root pubspec's `workspace:`.
  static Map<String, String> _workspaceMembers(String root) {
    final pubspec = _readPubspec(p.join(root, 'pubspec.yaml'));
    final workspace = pubspec?['workspace'];
    if (workspace is! YamlList) return const {};
    final members = <String, String>{};
    for (final entry in workspace) {
      if (entry is! String) continue;
      final directory = p.join(root, entry);
      final memberPubspec = _readPubspec(p.join(directory, 'pubspec.yaml'));
      final name = memberPubspec?['name'];
      if (name is String && memberPubspec != null) {
        members[name] = directory;
      }
    }
    return members;
  }

  /// Members found by layout, for a workspace root that does not declare
  /// `workspace:` (an older plugin repository).
  static Map<String, String> _directoryMembers(String root) {
    for (final base in [p.join(root, 'packages'), root]) {
      final directory = Directory(base);
      if (!directory.existsSync()) continue;
      final members = <String, String>{};
      for (final entity in directory.listSync()) {
        if (entity is! Directory) continue;
        final pubspec = _readPubspec(p.join(entity.path, 'pubspec.yaml'));
        final name = pubspec?['name'];
        if (name is String && pubspec != null) members[name] = entity.path;
      }
      if (members.isNotEmpty) return members;
    }
    return const {};
  }

  static YamlMap? _readPubspec(String path) {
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
