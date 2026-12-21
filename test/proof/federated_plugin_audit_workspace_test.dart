import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';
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
Directory _materialize() {
  final root = Directory.systemTemp.createTempSync('zfa019_workspace_');
  addTearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });
  for (final operation in FederatedWorkspaceEmitter(spec: _spec).plan()) {
    final file = File(p.join(root.path, operation.path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(operation.content!);
  }
  return root;
}

List<String> _findings(Directory root) => [
  for (final finding in FederatedPluginAudit(root: root.path).findings())
    '${finding.path}|${finding.message}',
];

void _edit(Directory root, String relativePath, String Function(String) edit) {
  final file = File(p.join(root.path, relativePath));
  file.writeAsStringSync(edit(file.readAsStringSync()));
}

void main() {
  group('_Workspace discovery', () {
    test('reads the members a root pubspec declares', () {
      final root = _materialize();
      _edit(
        root,
        'packages/share_android/pubspec.yaml',
        (source) => source.replaceFirst('version: 0.1.0', 'version: 0.2.0'),
      );

      expect(_findings(root).join('\n'), contains('not in lockstep'));
    });

    test('falls back to the directory layout without a workspace block', () {
      final root = _materialize();
      _edit(
        root,
        'pubspec.yaml',
        (source) => source
            .split('\n')
            .skipWhile((line) => line != 'workspace:')
            .skipWhile((line) => line == 'workspace:' || line.startsWith('  '))
            .join('\n'),
      );
      _edit(
        root,
        'packages/share/pubspec.yaml',
        (source) =>
            source.replaceFirst('        default_package: share_android\n', ''),
      );

      expect(
        _findings(root).join('\n'),
        contains('endorses "nothing" instead of "share_android"'),
      );
    });

    test('is silent without a platform-interface member', () {
      final root = Directory.systemTemp.createTempSync('zfa019_plain_');
      addTearDown(() => root.deleteSync(recursive: true));
      File(p.join(root.path, 'pubspec.yaml'))
        ..createSync(recursive: true)
        ..writeAsStringSync('name: ordinary_package\n');

      expect(_findings(root), isEmpty);
    });
  });
}
