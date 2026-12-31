import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/federated_plugin_audit.dart';

const _spec = FederatedPluginSpec(
  name: 'share',
  platforms: [
    FederatedPlatform.android,
    FederatedPlatform.ios,
    FederatedPlatform.web,
  ],
);

/// Writes the emitted workspace into a unique temp tree.
Directory _materialize({FederatedPluginSpec spec = _spec}) {
  final root = Directory.systemTemp.createTempSync('zfa019_');
  addTearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });
  for (final operation in FederatedWorkspaceEmitter(spec: spec).plan()) {
    final file = File(p.join(root.path, operation.path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(operation.content!);
  }
  return root;
}

/// Writes the emitted workspace with its app-facing package at the audit
/// root instead of `packages/<name>` — the fleet federated layout
/// (`zuraffa_agent`: root package + platform family under `packages/`).
Directory _materializeRootAppFacing() {
  final root = _materialize();
  final app = Directory(p.join(root.path, 'packages', 'share'));
  for (final name in ['lib', 'test']) {
    Directory(p.join(app.path, name)).renameSync(p.join(root.path, name));
  }
  File(p.join(app.path, 'api.txt')).renameSync(p.join(root.path, 'api.txt'));

  final appPubspec = File(p.join(app.path, 'pubspec.yaml')).readAsStringSync();
  final workspaceBlock = File(p.join(root.path, 'pubspec.yaml'))
      .readAsLinesSync()
      .skipWhile((line) => line != 'workspace:')
      .takeWhile((line) => line == 'workspace:' || line.startsWith('  '))
      .where((line) => line != '  - packages/share')
      .join('\n');
  File(p.join(root.path, 'pubspec.yaml'))
      .writeAsStringSync('${appPubspec.trimRight()}\n$workspaceBlock\n');
  app.deleteSync(recursive: true);
  return root;
}

List<String> _findings(Directory root) => [
  for (final finding in FederatedPluginAudit(root: root.path).findings())
    '${finding.path}|${finding.message}',
];

void _expectFinding(Directory root, String needle) {
  expect(_findings(root).join('\n'), contains(needle));
}

void _edit(Directory root, String relativePath, String Function(String) edit) {
  final file = File(p.join(root.path, relativePath));
  file.writeAsStringSync(edit(file.readAsStringSync()));
}

/// Writes a minimal tree from [files] (relative path → content).
Directory _tree(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('zfa019_tree_');
  addTearDown(() => root.deleteSync(recursive: true));
  for (final entry in files.entries) {
    final file = File(p.join(root.path, entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  return root;
}

void main() {
  group('FederatedPluginAudit (ZFA019)', () {
    test('the generator output is clean', () {
      expect(_findings(_materialize()), isEmpty);
    });

    test('a tree that is not a federated workspace is silent', () {
      final root = Directory.systemTemp.createTempSync('zfa019_plain_');
      addTearDown(() => root.deleteSync(recursive: true));
      File(p.join(root.path, 'pubspec.yaml'))
        ..createSync(recursive: true)
        ..writeAsStringSync('name: ordinary_package\n');
      Directory(p.join(root.path, 'lib', 'src')).createSync(recursive: true);
      File(p.join(root.path, 'lib', 'src', 'thing.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync('final class Thing {}\n');

      expect(_findings(root), isEmpty);
    });

    test('an unendorsed platform implementation is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) =>
            source.replaceFirst('        default_package: share_android\n', ''),
      );

      _expectFinding(root, 'endorses "nothing" instead of "share_android"');
    });

    test('a missing app-facing package is reported', () {
      final root = _materialize();
      File(p.join(root.path, 'packages', 'share', 'pubspec.yaml')).deleteSync();

      _expectFinding(root, 'has no app-facing package named "share"');
    });

    test('an app-facing package at the audit root is clean', () {
      expect(_findings(_materializeRootAppFacing()), isEmpty);
    });

    test('an unendorsed implementation at the audit root is reported', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'pubspec.yaml',
        (source) =>
            source.replaceFirst('        default_package: share_android\n', ''),
      );

      _expectFinding(root, 'endorses "nothing" instead of "share_android"');
    });

    test('a ZfaModule at the audit root without stop() is reported', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n'
            '}\n',
      );

      _expectFinding(root, 'does not override stop()');
    });

    test('a ZfaModule that owns no platform contract needs no stop()', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '}\n',
      );

      expect(_findings(root), isEmpty);
    });

    test(
      'a ZfaModule receiving the contract through a re-export is graded',
      () {
        final root = _materializeRootAppFacing();
        _edit(
          root,
          'lib/src/share_module.dart',
          (_) =>
              "import 'package:zuraffa_core/zuraffa_core.dart';\n"
              "import 'package:share_api/share_api.dart';\n\n"
              'final class ShareModule extends ZfaModule {\n'
              '  const ShareModule();\n\n'
              "  @override\n  String get id => 'share';\n"
              '  SharePlatform get platform => SharePlatform.instance;\n'
              '}\n',
        );

        _expectFinding(root, 'does not override stop()');
      },
    );

    test('a ZfaModule mentioning unrelated Platform types is not graded', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'lib/src/share_module.dart',
        (_) =>
            "import 'dart:io';\n"
            "import 'package:flutter/foundation.dart';\n"
            "import 'package:flutter/services.dart';\n"
            "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
            '// The PlatformException from the last run is handled upstream.\n'
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  TargetPlatform get desktop => TargetPlatform.linux;\n'
            '  bool get isAndroid => Platform.isAndroid;\n'
            '  PlatformException? lastError;\n'
            '}\n',
      );

      expect(_findings(root), isEmpty);
    });

    test('a drifted audit-root version is reported', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'pubspec.yaml',
        (source) => source.replaceFirst('version: 0.1.0', 'version: 0.2.0'),
      );

      _expectFinding(root, 'not in lockstep');
    });

    test('a root package not named after the plugin still reports', () {
      final root = _materializeRootAppFacing();
      _edit(
        root,
        'pubspec.yaml',
        (source) => source.replaceFirst('name: share\n', 'name: share_agent\n'),
      );

      _expectFinding(root, 'has no app-facing package named "share"');
    });

    test('the workspace root package is a member and is audited', () {
      final root = _materialize();
      _edit(
        root,
        'pubspec.yaml',
        (source) =>
            '${source.trimRight()}\n'
            'dependency_overrides:\n'
            '  share_platform_interface:\n'
            '    path: packages/share_platform_interface\n',
      );

      _expectFinding(root, 'commits dependency_overrides');
    });

    test('an auxiliary member is not audited as a platform implementation', () {
      final root = _materialize();
      final auxiliary = Directory(
        p.join(root.path, 'packages', 'share_example'),
      )..createSync(recursive: true);
      File(p.join(auxiliary.path, 'pubspec.yaml'))
        ..createSync()
        ..writeAsStringSync('name: share_example\nversion: 0.1.0\n');
      _edit(
        root,
        'pubspec.yaml',
        (source) => source.replaceFirst(
          '  - packages/share_web\n',
          '  - packages/share_web\n  - packages/share_example\n',
        ),
      );

      expect(_findings(root), isEmpty);
    });

    test('a misnamed platform interface is reported', () {
      final root = _materialize();
      final interface = Directory(
        p.join(root.path, 'packages', 'share_platform_interface'),
      );
      interface.renameSync(p.join(root.path, 'packages', 'share_platform'));
      _edit(
        root,
        'pubspec.yaml',
        (source) => source.replaceAll(
          'packages/share_platform_interface',
          'packages/share_platform',
        ),
      );
      _edit(
        root,
        'packages/share_platform/pubspec.yaml',
        (source) => source.replaceFirst(
          'name: share_platform_interface',
          'name: share_platform',
        ),
      );

      _expectFinding(
        root,
        'must be named "share_platform_interface", found share_platform',
      );
    });

    test('a platform interface without a verified token is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share_platform_interface/lib/src/share_platform.dart',
        (_) => 'abstract class SharePlatform {}\n',
      );

      _expectFinding(root, 'declares no verifyToken');
    });

    test('drifted member versions are reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share_ios/pubspec.yaml',
        (source) => source.replaceFirst('version: 0.1.0', 'version: 0.2.0'),
      );

      _expectFinding(root, 'not in lockstep');
    });

    test('a committed dependency override is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share_web/pubspec.yaml',
        (source) =>
            '$source\ndependency_overrides:\n  share_platform_interface:\n    path: ../share_platform_interface\n',
      );

      _expectFinding(root, 'commits dependency_overrides');
    });

    test('a v7 constraint on the v8 line is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) => source.replaceFirst(
          'zuraffa_core: ^8.0.0-dev.38',
          'zuraffa_core: ^7.1.0',
        ),
      );

      _expectFinding(root, 'a v7/v2 constraint on the v8 line');
    });

    test('a ZfaModule without stop() disposal is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n'
            '}\n',
      );

      _expectFinding(root, 'does not override stop()');
    });

    test(
      'a ZfaModule.stop() that does not dispose the platform is reported',
      () {
        final root = _materialize();
        _edit(
          root,
          'packages/share/lib/src/share_module.dart',
          (_) =>
              "import 'package:zuraffa_core/zuraffa_core.dart';\n"
              "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
              'final class ShareModule extends ZfaModule {\n'
              '  const ShareModule();\n\n'
              "  @override\n  String get id => 'share';\n"
              '  @override\n'
              '  Future<void> stop() async {\n'
              '    // the platform contract is left running\n'
              '    SharePlatform.instance;\n'
              '  }\n'
              '}\n',
        );

        _expectFinding(root, 'does not dispose the platform contract');
      },
    );

    test('a missing launch CI is reported', () {
      final root = _materialize();
      File(p.join(root.path, '.github', 'workflows', 'ci.yml')).deleteSync();

      _expectFinding(root, 'no hardened launch CI');
    });

    test(
      'a missing launch CI still reports the mutation and local-gate gaps',
      () {
        final root = _materialize();
        File(p.join(root.path, '.github', 'workflows', 'ci.yml')).deleteSync();
        File(p.join(root.path, '.github', 'workflows', 'mutation.yml'))
            .deleteSync();
        File(p.join(root.path, 'scripts', 'local_ci.sh')).deleteSync();

        final joined = _findings(root).join('\n');
        expect(joined, contains('no hardened launch CI'));
        expect(joined, contains('the mutation gate is not wired'));
        expect(
          joined,
          contains('no local gate: scripts/local_ci.sh is missing'),
        );
      },
    );

    test('an unpinned reusable workflow in the launch CI is reported', () {
      final root = _materialize();
      _edit(
        root,
        '.github/workflows/ci.yml',
        (source) => source.replaceFirst(
          RegExp(r'@[0-9a-f]{40}$', multiLine: true),
          '@master',
        ),
      );

      _expectFinding(root, 'SHA-pinned Actions (unpinned: arrrrny/zuraffa_ci');
    });

    test('a missing mutation caller is reported', () {
      final root = _materialize();
      File(p.join(root.path, '.github', 'workflows', 'mutation.yml'))
          .deleteSync();

      _expectFinding(
        root,
        'the mutation gate is not wired: missing .github/workflows/mutation.yml',
      );
    });

    test('the auditor raises ZFA019 for a drifted workspace', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) =>
            source.replaceFirst('        default_package: share_ios\n', ''),
      );

      final violations = BoundaryHygieneAuditor(root: root.path)
          .audit()
          .where((v) => v.rule == BoundaryRule.federatedPluginHygiene)
          .toList();

      expect(violations, isNotEmpty);
      expect(violations.first.code, 'ZFA019');
      expect(violations.first.path, 'packages/share/pubspec.yaml');
    });

    test('the auditor raises no ZFA019 for a clean workspace', () {
      final root = _materialize();

      final violations = BoundaryHygieneAuditor(root: root.path)
          .audit()
          .where((v) => v.rule == BoundaryRule.federatedPluginHygiene)
          .toList();

      expect(violations, isEmpty);
    });
  });

  group('ZFA019 false passes from comments and strings (issue #2086)', () {
    test('a platform interface that mentions verifyToken only in a comment is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share_platform_interface/lib/src/share_platform.dart',
        (_) =>
            '// verifyToken is the token every implementation proves it extends.\n'
            'abstract class SharePlatform {}\n',
      );

      _expectFinding(root, 'declares no verifyToken');
    });

    test(
      'a ZfaModule that mentions dispose( only in a comment is still reported',
      () {
        final root = _materialize();
        _edit(
          root,
          'packages/share/lib/src/share_module.dart',
          (_) =>
              "import 'package:zuraffa_core/zuraffa_core.dart';\n"
              "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
              'final class ShareModule extends ZfaModule {\n'
              '  const ShareModule();\n\n'
              "  @override\n  String get id => 'share';\n"
              '  SharePlatform get platform => SharePlatform.instance;\n\n'
              '  @override\n  Future<void> stop() async {\n'
              '    // TODO: dispose( the platform before the module goes away\n'
              '  }\n'
              '}\n',
        );

        _expectFinding(root, 'does not dispose the platform contract');
      },
    );

    test('a file that mentions extends ZfaModule only in a comment is not a module', () {
      final root = _materialize();
      File(p.join(root.path, 'packages', 'share', 'lib', 'zz_helper.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync(
          "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
          '// Not a module: the mention below is prose.\n'
          '// extends ZfaModule\n'
          'final class ShareHelper {\n'
          '  SharePlatform get platform => SharePlatform.instance;\n'
          '}\n',
        );

      expect(_findings(root), isEmpty);
    });
  });

  group('ZFA019 constraint ranges and hosted maps (issue #2086)', () {
    test('a range constraint spanning v7 is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) => source.replaceFirst(
          'zuraffa_core: ^8.0.0-dev.38',
          // Quoted: an unquoted `>=` is a YAML block-scalar indicator, so the
          // pubspec would not parse and the constraint would go unseen.
          "zuraffa_core: '>=6.0.0 <8.0.0'",
        ),
      );

      _expectFinding(root, 'a v7/v2 constraint on the v8 line');
    });

    test('a hosted map constraint on v7 is reported', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) => source.replaceFirst(
          'zuraffa_core: ^8.0.0-dev.38',
          'zuraffa_core:\n'
              '    hosted: https://pub.dev\n'
              '    version: ^7.1.0\n',
        ),
      );

      _expectFinding(root, 'a v7/v2 constraint on the v8 line');
    });
  });

  group('ZFA019 enclosing workspace membership (issue #2086)', () {
    test('an ancestor workspace that does not list the member is ignored', () {
      final root = _tree({
        'pubspec.yaml':
            'name: share_workspace\nversion: 0.1.0\nworkspace:\n'
            '  - packages/share_platform_interface\n',
        'packages/share_platform_interface/pubspec.yaml': 'name: share_platform_interface\nversion: 0.1.0\nresolution: workspace\n',
        'packages/share_platform_interface/lib/share_platform.dart':
            'abstract class SharePlatform {\n'
            "  static const verifyToken = 'share';\n"
            '}\n',
        'packages/member_b/pubspec.yaml':
            'name: member_b\nversion: 0.1.0\nresolution: workspace\n',
        'packages/member_b/lib/thing.dart': 'final class Thing {}\n',
      });

      // member_b declares `resolution: workspace` but the ancestor's
      // `workspace:` list does not name it, so the ancestor is not its
      // workspace: auditing member_b must be silent, not inherit the
      // ancestor's findings.
      expect(
        _findings(Directory(p.join(root.path, 'packages', 'member_b'))),
        isEmpty,
      );
    });
  });

  group('ZFA019 launch CI hardening (issue #2086)', () {
    test(
      'a commented-out permissions block does not satisfy the launch CI',
      () {
        final root = _materialize();
        _edit(
          root,
          '.github/workflows/ci.yml',
          (source) => source.replaceFirst(
            RegExp(r'^permissions:\n(?:  .*\n)+', multiLine: true),
            '# permissions:\n  #   contents: read\n',
          ),
        );

        _expectFinding(root, 'a least-privilege permissions block');
      },
    );

    test('a hardened launch CI with quoted SHAs and inline comments is not flagged', () {
      final root = _materialize();
      _edit(root, '.github/workflows/ci.yml', (source) {
        final sha = RegExp(r'@([0-9a-f]{40})').firstMatch(source)!.group(1)!;
        // Quote the whole `uses` value (a bare `@"sha"` leaves the quotes
        // literal in the scalar) and add a trailing inline comment.
        return source
            .split('\n')
            .map((line) {
              final trimmed = line.trimLeft();
              if (trimmed.startsWith('uses: ') && trimmed.contains('@$sha')) {
                final indent = line.substring(0, line.length - trimmed.length);
                final value = trimmed.substring('uses: '.length);
                return '${indent}uses: "$value" # v1';
              }
              return line;
            })
            .join('\n');
      });

      expect(_findings(root), isEmpty);
    });

    test('a commented-out mode: diff does not satisfy the mutation gate', () {
      final root = _materialize();
      _edit(
        root,
        '.github/workflows/mutation.yml',
        (source) => source.replaceFirst('mode: diff', '# mode: diff'),
      );

      _expectFinding(root, 'the mutation gate is not wired');
    });

    test('a sharded mutation workflow with a scope manifest is wired', () {
      final root = _materialize();
      _edit(
        root,
        '.github/workflows/mutation.yml',
        (source) => source.replaceFirst(
          'mode: diff',
          'mode: sharded\n      scope: mutation-scope.xml',
        ),
      );
      File(p.join(root.path, 'mutation-scope.xml')).writeAsStringSync(
        '<?xml version="1.0"?>\n'
        '<mutations version="1.2"><files><file>lib/src/a.dart</file></files></mutations>',
      );

      expect(_findings(root), isEmpty);
    });

    test('a sharded mutation workflow without a scope is still reported', () {
      final root = _materialize();
      _edit(
        root,
        '.github/workflows/mutation.yml',
        (source) => source.replaceFirst('mode: diff', 'mode: sharded'),
      );

      _expectFinding(root, 'the mutation gate is not wired');
    });

    test('a sharded mutation workflow with an unusable scope is reported', () {
      final root = _materialize();
      _edit(
        root,
        '.github/workflows/mutation.yml',
        (source) => source.replaceFirst(
          'mode: diff',
          'mode: sharded\n      scope: mutation-scope.xml',
        ),
      );
      // Exists but declares no files: the sweep would grade nothing.
      File(p.join(root.path, 'mutation-scope.xml')).writeAsStringSync(
        '<mutations version="1.2"><files></files></mutations>',
      );

      _expectFinding(root, 'the mutation gate is not wired');
    });
  });

  group('ZFA019 AST scans match names exactly, not substrings (#2302)', () {
    test('a module calling a method named like dispose is still reported', () {
      // The old text scan matched the substring `dispose(` inside any lowercase
      // identifier such as `mydispose(`; the AST scan matches the method name
      // exactly, so a module that never disposes the platform is still
      // reported. Fails on the old lexer/text scans, passes on the AST.
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n\n'
            '  @override\n  Future<void> stop() async {\n'
            '    mydispose();\n'
            '  }\n\n'
            '  void mydispose() {}\n'
            '}\n',
      );

      _expectFinding(root, 'does not dispose the platform contract');
    });

    test(
      'an interface token merely named like verifyToken is not accepted',
      () {
        // The old text scan matched the substring `verifyToken` inside
        // `myverifyToken`; the AST scan matches the identifier exactly, so the
        // interface is correctly reported for lacking a verifyToken.
        final root = _materialize();
        _edit(
          root,
          'packages/share_platform_interface/lib/src/share_platform.dart',
          (_) =>
              'abstract class SharePlatform {\n'
              "  static const myverifyToken = 'share';\n"
              '}\n',
        );

        _expectFinding(root, 'declares no verifyToken');
      },
    );

    test('a stop() that is not exactly Future<void> is not an override', () {
      // Pins the return-type precision of the stop() scan: a nullable
      // `Future<void>? stop()` does not satisfy the override (parity with the
      // old text scan, which required the exact non-nullable `Future<void>`).
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n\n'
            '  @override\n  Future<void>? stop() async {}\n'
            '}\n',
      );

      _expectFinding(root, 'does not override stop()');
    });

    test('a Future<void> helper that is not stop() is not the override', () {
      // Kills a mutant that drops the method-name check from the stop() scan:
      // only a method NAMED stop returning Future<void> is the override, so a
      // module with an unrelated Future<void> helper and no stop() is still
      // reported.
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n\n'
            '  Future<void> helper() async {}\n'
            '}\n',
      );

      _expectFinding(root, 'does not override stop()');
    });

    test('a declared dispose() counts as disposing the platform (parity)', () {
      // The old text scan matched the `dispose(` inside a declaration; the AST
      // scan counts a declaration OR an invocation, so a module that declares
      // dispose is not flagged even when stop() does not call it — parity with
      // the old scan, and it kills a mutant that kept invocations only.
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            "import 'package:share_platform_interface/share_platform_interface.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  SharePlatform get platform => SharePlatform.instance;\n\n'
            '  @override\n  Future<void> stop() async {}\n\n'
            '  void dispose() {}\n'
            '}\n',
      );

      expect(
        _findings(root),
        isNot(contains('does not dispose the platform contract')),
      );
    });

    test('a module owning the platform only via a *PlatformPort name is graded', () {
      // The port branch of _ownsPlatform: a module that mentions a v8 platform
      // port type (no interface import, no contract name) owns the contract
      // and is graded for stop(). Kills a mutant that broke the port
      // predicate (it would stop reporting).
      final root = _materialize();
      _edit(
        root,
        'packages/share/lib/src/share_module.dart',
        (_) =>
            "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
            'final class ShareModule extends ZfaModule {\n'
            '  const ShareModule();\n\n'
            "  @override\n  String get id => 'share';\n"
            '  ZfaPlatformPort get port => throw UnimplementedError();\n'
            '}\n',
      );

      _expectFinding(root, 'does not override stop()');
    });

    test(
      'an enum contract type in the interface still owns the contract (parity)',
      () {
        // Kills a mutant that drops the enum/typedef/extension-type branches of
        // the contract-name collector: a contract type declared as an enum must
        // still make a mentioning module own the contract and be graded. The
        // enum name does not start with the class contract SharePlatform, so
        // ownership here isolates the enum collection.
        final root = _materialize();
        _edit(
          root,
          'packages/share_platform_interface/lib/src/share_platform.dart',
          (source) => '$source\nenum ShareModePlatform { active }\n',
        );
        _edit(
          root,
          'packages/share/lib/src/share_module.dart',
          (_) =>
              "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
              'final class ShareModule extends ZfaModule {\n'
              '  const ShareModule();\n\n'
              "  @override\n  String get id => 'share';\n"
              '  ShareModePlatform get mode => ShareModePlatform.active;\n'
              '}\n',
        );

        _expectFinding(root, 'does not override stop()');
      },
    );
  });

  group('issue #2309 — platform contract names are cached per module pass', () {
    test('_platformContractNames is computed once in _auditModule, not per module', () {
      // Regression: the old `_ownsPlatform` called `_platformContractNames`
      // per module, re-reading every file under `platform_interface/lib/`
      // (O(M x P) disk reads). The fix computes the set once in `_auditModule`
      // and hands it to the per-module ownership check, so one workspace audit
      // scans it at most once. Read counts are not observable through the
      // public API (there is deliberately no IO seam), so the call structure
      // is pinned: one computation in `_auditModule`, none in `_ownsPlatform`.
      final unit = parseString(
        content: File('lib/src/proof/federated_plugin_audit.dart')
            .readAsStringSync(),
      ).unit;
      final auditModule = _methodBody(unit, '_auditModule');
      final ownsPlatform = _methodBody(unit, '_ownsPlatform');
      expect(auditModule, isNotNull, reason: '_auditModule must exist');
      expect(ownsPlatform, isNotNull, reason: '_ownsPlatform must exist');
      expect(
        _invocations(auditModule!, '_platformContractNames'),
        1,
        reason:
            '_auditModule must compute the contract names exactly once, '
            'before the module loop (the old code scanned per module via '
            '_ownsPlatform)',
      );
      expect(
        _invocations(ownsPlatform!, '_platformContractNames'),
        0,
        reason:
            '_ownsPlatform must use the cached names instead of scanning '
            'the platform interface per module',
      );
    });
  });
}

/// The body of the class method named [name], or null.
AstNode? _methodBody(CompilationUnit unit, String name) {
  for (final member in unit.declarations) {
    if (member case final ClassDeclaration c) {
      for (final m in c.body.members) {
        if (m case final MethodDeclaration method) {
          if (method.name.lexeme == name) return method.body;
        }
      }
    }
  }
  return null;
}

/// How many times [name] is invoked within [body].
int _invocations(AstNode body, String name) {
  var count = 0;
  void walk(AstNode node) {
    if (node is MethodInvocation && node.methodName.name == name) count++;
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(body);
  return count;
}
