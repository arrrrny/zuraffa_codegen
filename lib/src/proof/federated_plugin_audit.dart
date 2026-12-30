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
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

import '../plugins/federated/federated_plugin_spec.dart';

part 'federated_plugin_audit_workspace.dart';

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
    final declaresToken = sources.any((source) {
      // Code, not prose: a comment or a message naming verifyToken must
      // not satisfy the contract check (#2086).
      final code = _code(source);
      return code.contains('verifyToken') || code.contains('ZfaPlatformPort');
    });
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
          // A hosted dependency is a map whose `version` holds the constraint;
          // stringifying the map would hide the constraint behind the map
          // (#2086).
          final raw = dependency.value;
          final constraint = raw is YamlMap
              ? '${raw['version'] ?? ''}'
              : '$raw';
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
        .where((source) => _code(source).contains('extends ZfaModule'))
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
      // Code, not prose: a comment or a string naming stop()/dispose( must
      // not satisfy the lifecycle checks (#2086).
      final code = _code(source);
      if (!RegExp(r'Future<void>\s+stop\s*\(').hasMatch(code)) {
        out.add((
          path: _relative(workspace.root, p.join(directory, 'lib')),
          message: 'the ZfaModule does not override stop()',
        ));
      } else if (!code.contains('dispose(')) {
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
    final mutationMissing = <String>[
      if (!mutationExists) '.github/workflows/mutation.yml',
    ];
    if (mutationExists) {
      // Parsed, not regexed: a commented-out `# mode: diff` or a commented
      // `# uses:` must not satisfy the mutation gate (#2086).
      final mutationYaml = _parseYamlMapping(mutation.readAsStringSync());
      if (mutationYaml == null) {
        mutationMissing.addAll([
          'the reusable mutation caller',
          'mode: diff',
          'a SHA-pinned mutation caller',
        ]);
      } else {
        final mutationUses = _usesRefs(mutationYaml)
            .where(
              (u) => u.contains(
                'arrrrny/zuraffa_mutation_gate/.github/workflows/'
                'reusable-mutation.yml@',
              ),
            )
            .toList();
        if (mutationUses.isEmpty) {
          mutationMissing.add('the reusable mutation caller');
        } else if (!mutationUses.every(
          (u) => RegExp(r'@[0-9a-f]{40}$').hasMatch(u),
        )) {
          mutationMissing.add('a SHA-pinned mutation caller');
        }
        if (!_hasModeDiff(mutationYaml)) mutationMissing.add('mode: diff');
      }
    }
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

  /// The pin, privilege and caller rules one `ci.yml` must satisfy, read from
  /// the parsed YAML so comments and `run:` echo strings cannot satisfy them
  /// and inline comments after a SHA stay allowed (#2086).
  void _auditCiFile(
    String path,
    String text,
    List<FederatedPluginFinding> out,
  ) {
    final ci = _parseYamlMapping(text);
    if (ci == null) {
      out.add((
        path: path,
        message:
            'the launch CI is not hardened: '
            '${p.basename(path)} does not parse as a YAML mapping',
      ));
      return;
    }
    final missing = <String>[];
    final permissions = ci['permissions'];
    if (permissions is! YamlMap) {
      missing.add('a least-privilege permissions block');
    } else if (permissions['contents'] != 'read') {
      missing.add('contents: read');
    }
    final uses = _usesRefs(ci);
    if (!uses.any(
      (u) => u.contains(
        'arrrrny/zuraffa_ci/.github/workflows/'
        'reusable-federated-plugin.yml@',
      ),
    )) {
      missing.add('the zuraffa_ci reusable workflow caller');
    }
    final unpinned = uses
        .where((u) => !RegExp(r'@[0-9a-f]{40}$').hasMatch(u))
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

  /// Parses [text] as a workflow mapping, or `null` when it is not one or does
  /// not parse — the caller then fails closed.
  static YamlMap? _parseYamlMapping(String text) {
    try {
      final parsed = loadYaml(text);
      return parsed is YamlMap ? parsed : null;
    } on YamlException {
      return null;
    }
  }

  /// Every `uses:` reference under a parsed workflow [node], at any depth
  /// (`jobs.*.uses` for reusable callers and `jobs.*.steps[].uses` for
  /// actions). Comments are absent from the AST, so a commented-out `uses:`
  /// never counts (#2086).
  static List<String> _usesRefs(dynamic node) {
    final refs = <String>[];
    if (node is YamlMap) {
      for (final entry in node.entries) {
        if (entry.key == 'uses' && entry.value is String) {
          refs.add(entry.value as String);
        } else {
          refs.addAll(_usesRefs(entry.value));
        }
      }
    } else if (node is YamlList) {
      for (final item in node) {
        refs.addAll(_usesRefs(item));
      }
    }
    return refs;
  }

  /// Whether the parsed workflow [node] sets `mode: diff` anywhere — the
  /// mutation gate's diff-mode switch, read from the AST so a commented-out
  /// `# mode: diff` does not satisfy it (#2086).
  static bool _hasModeDiff(dynamic node) {
    if (node is YamlMap) {
      for (final entry in node.entries) {
        final value = entry.value;
        if (entry.key == 'mode' && value is String && value == 'diff') {
          return true;
        }
        if (_hasModeDiff(value)) return true;
      }
    } else if (node is YamlList) {
      for (final item in node) {
        if (_hasModeDiff(item)) return true;
      }
    }
    return false;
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

  /// Whether [constraint] allows any version of major [major]: a pin on the
  /// major line (`^7.1.0`, `7.1.0`, `>=7.0.0`) or a range reaching it
  /// (`>=6.0.0 <8.0.0`). Open ends and unions recurse on their parts;
  /// unparseable constraints are not version pins.
  static bool _pinsMajor(String constraint, int major) {
    final trimmed = constraint.trim();
    if (trimmed.isEmpty) return false;
    try {
      return _allowsMajor(VersionConstraint.parse(trimmed), major);
    } on FormatException {
      return false;
    }
  }

  /// Whether the parsed [constraint] includes a version whose major is
  /// [major], walking ranges and unions so a caret above the line's first
  /// version (`^7.1.0`) and a spanning range (`>=6.0.0 <8.0.0`) are both
  /// caught, while an exclusive bound on the line (`<8.0.0` for v8) is not.
  static bool _allowsMajor(VersionConstraint constraint, int major) {
    if (constraint.isAny) return true;
    if (constraint is VersionUnion) {
      return constraint.ranges.any((range) => _allowsMajor(range, major));
    }
    if (constraint is! VersionRange) return false; // empty: allows nothing
    final min = constraint.min;
    final max = constraint.max;
    if (min != null && min.major == major) return true;
    if (max != null && max.major == major && constraint.includeMax) return true;
    if (min != null && min.major > major) return false; // starts above the line
    if (max != null && max.major < major) return false; // ends below the line
    if (min == null || max == null) {
      if (max != null && max.major == major && !constraint.includeMax) {
        return min != null && (min.major < major || min < max);
      }
      return true; // an open end reaches the line
    }
    return min.major < major && max.major > major; // bounded span across it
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
