/// Pairs with `lib/src/proof/federated_plugin_audit_workspace.dart` through
/// the shared `federated_plugin_audit.dart` library; a part is not importable
/// on its own, so the discovery mechanics are graded through the public audit.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/federated_plugin_audit.dart';

/// Writes a minimal federated fixture tree from [files] (path → content).
Directory _tree(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('workspace_discover_');
  addTearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });
  for (final entry in files.entries) {
    final file = File(p.join(root.path, entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  return root;
}

List<String> _findings(Directory root) => [
  for (final finding in FederatedPluginAudit(root: root.path).findings())
    '${finding.path}|${finding.message}',
];

void main() {
  group('federated workspace discovery', () {
    test('a declared workspace member outside packages/ is discovered', () {
      final root = _tree({
        'pubspec.yaml':
            'name: workspace_root\nworkspace:\n'
            '  - members/share_platform_interface\n'
            '  - packages/share\n',
        'members/share_platform_interface/pubspec.yaml':
            'name: share_platform_interface\nversion: 9.9.9\n',
        'packages/share/pubspec.yaml': 'name: share\nversion: 1.0.0\n',
      });
      final findings = _findings(root).join('\n');
      expect(findings, contains('not in lockstep'));
      expect(findings, contains('share=1.0.0'));
      expect(findings, contains('share_platform_interface=9.9.9'));
    });

    test('the root package joins the members without a workspace entry', () {
      // The fleet federated layout: the root IS the app-facing package and
      // `pub` forbids listing it under `workspace:`, so discovery adds it
      // from its own pubspec — member-scoped audits must see its overrides.
      final root = _tree({
        'pubspec.yaml':
            'name: share\nversion: 1.0.0\nworkspace:\n'
            '  - packages/share_platform_interface\ndependency_overrides:\n'
            '  foo: ^1.0.0\n',
        'packages/share_platform_interface/pubspec.yaml':
            'name: share_platform_interface\nversion: 1.0.0\n',
      });
      final findings = _findings(root);
      expect(
        findings.join('\n'),
        contains('commits dependency_overrides (foo)'),
      );
      expect(
        findings.where((finding) => finding.startsWith('pubspec.yaml|')),
        hasLength(1),
      );
    });

    test('a root without workspace: discovers members by layout', () {
      final root = _tree({
        'pubspec.yaml': 'name: unrelated_root\nversion: 1.0.0\n',
        'packages/share_platform_interface/pubspec.yaml':
            'name: share_platform_interface\nversion: 3.0.0\n',
      });
      expect(
        _findings(root).join('\n'),
        contains('no app-facing package named "share"'),
      );
    });

    test('an empty tree is no workspace at all', () {
      final root = Directory.systemTemp.createTempSync('workspace_empty_');
      addTearDown(() => root.deleteSync(recursive: true));
      expect(_findings(root), isEmpty);
    });

    test('a lone package with no platform member is no workspace', () {
      final root = _tree({'pubspec.yaml': 'name: ordinary_package\n'});
      expect(_findings(root), isEmpty);
    });

    test('a member-scoped audit discovers the enclosing workspace root', () async {
      final root = _tree({
        'pubspec.yaml':
            'name: share_workspace\nversion: 1.0.0\nworkspace:\n'
            '  - packages/share\n'
            '  - packages/share_platform_interface\n',
        'packages/share/pubspec.yaml':
            'name: share\nversion: 1.0.0\nresolution: workspace\n',
        'packages/share/lib/share_module.dart':
            "import 'package:share_platform_interface/share_platform.dart';\n"
            'class ShareModule extends ZfaModule {\n'
            '  @override\n'
            '  Future<void> stop() async {\n'
            '    await platform.dispose();\n'
            '  }\n'
            '}\n',
        'packages/share_platform_interface/pubspec.yaml':
            'name: share_platform_interface\nversion: 2.0.0\n'
            'resolution: workspace\n',
        'packages/share_platform_interface/lib/share_platform.dart':
            'abstract class SharePlatform {\n'
            "  static const verifyToken = 'share';\n"
            '}\n',
        'packages/share_platform_interface/lib/share_impl.dart':
            'class ShareImpl {}\n',
        '.github/workflows/ci.yml':
            'name: CI\npermissions:\n  contents: read\njobs:\n  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/'
            'reusable-federated-plugin.yml@${'a' * 40}\n',
        '.github/workflows/mutation.yml':
            'name: Mutation\njobs:\n  mutation:\n    uses: '
            'arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml@${'b' * 40}\n    with:\n      mode: diff\n',
        'scripts/local_ci.sh': '#!/bin/sh\n',
      });
      final member = p.join(root.path, 'packages', 'share_platform_interface');

      final findings = _findings(Directory(member)).join('\n');
      // ZFA019 must not demand the workspace-level launch CI inside a member.
      expect(findings, isNot(contains('no hardened launch CI')));
      expect(findings, isNot(contains('the mutation gate is not wired')));
      expect(findings, isNot(contains('no local gate')));
      expect(findings, isNot(contains('no app-facing package named "share"')));
      // …and the run really discovered the enclosing root: the workspace-level
      // version disagreement is reported against the workspace pubspec.
      expect(findings, contains('workspace members are not in lockstep'));
      expect(findings, contains('share_platform_interface=2.0.0'));

      // The member's own lib/ boundary rules are still audited, not skipped.
      final diagnostics = await BoundaryHygieneAuditor(root: member)
          .auditDirectory(Directory(p.join(member, 'lib')));
      expect(
        diagnostics.map((diagnostic) => diagnostic.code),
        contains('ZFA003'),
      );
      final messages = diagnostics
          .map((diagnostic) => diagnostic.message)
          .join('\n');
      expect(messages, isNot(contains('no hardened launch CI')));
      expect(messages, isNot(contains('no local gate')));
      expect(messages, isNot(contains('no app-facing package named')));
    });
  });

  group('issue #2309 — masking preserved (dense comment/string/escape fixture)', () {
    test('prose and string mentions of module/contract tokens do not change audit results', () {
      // Characterization guard for the #2309 scanner batching: masking must
      // stay byte-identical, so tokens inside comments and string literals
      // (line, block, single-quoted, raw, triple-quoted) must not be read as
      // code. If a batching rewrite ever leaked a string or comment into the
      // code view, the helper below would be misread as a module and this
      // test fails.
      final root = _tree({
        'pubspec.yaml':
            'name: share_workspace\nversion: 1.0.0\nworkspace:\n'
            '  - packages/share\n'
            '  - packages/share_platform_interface\n',
        'packages/share/pubspec.yaml':
            'name: share\nversion: 1.0.0\nresolution: workspace\n',
        'packages/share_platform_interface/pubspec.yaml': 'name: share_platform_interface\nversion: 1.0.0\nresolution: workspace\n',
        'packages/share_platform_interface/lib/share_platform.dart':
            'abstract class SharePlatform {\n'
            "  static const verifyToken = 'share';\n"
            '}\n',
        'packages/share/lib/src/zz_helper.dart':
            "import 'package:share_platform_interface/share_platform_interface.dart';\n"
            '// extends ZfaModule — prose, not code\n'
            '/* extends ZfaModule */\n'
            "const String single = 'extends ZfaModule';\n"
            "const raw = r'extends ZfaModule /* c */ // c';\n"
            "const triple = '''extends ZfaModule'''\n"
            'class ShareHelper {\n'
            "  String name => 'SharePlatform';\n"
            '  // SharePlatform\n'
            '}\n',
        // A real module that owns the platform by contract NAME (no direct
        // import, so it exercises the cached contract-name path) and disposes
        // it in stop().
        'packages/share/lib/src/share_module.dart':
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            'final class ShareModule extends ZfaModule {\n'
            '  SharePlatform get platform => throw UnimplementedError();\n'
            '  @override\n'
            '  Future<void> stop() async {\n'
            '    platform.dispose();\n'
            '  }\n'
            '}\n',
        '.github/workflows/ci.yml':
            'name: CI\npermissions:\n  contents: read\njobs:\n  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/'
            'reusable-federated-plugin.yml@${'a' * 40}\n',
        '.github/workflows/mutation.yml':
            'name: Mutation\njobs:\n  mutation:\n    uses: '
            'arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml@${'b' * 40}\n    with:\n      mode: diff\n',
        'scripts/local_ci.sh': '#!/bin/sh\n',
      });
      // The helper is not a module and does not own the platform; the real
      // module owns it by contract name and disposes it → no ZFA019 findings.
      expect(_findings(root), isEmpty);
    });
  });
}
