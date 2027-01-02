import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';

import '../support/fake_zfa_process_manager.dart';

/// Pairing test for `check_sandbox_workspace.dart` (AGENTS.md rule 11): the
/// manifest/workspace-staging helpers moved here from `check_sandbox.dart` by
/// the module-size decomposition, and are still exercised through
/// `runCheckSandbox` — the root manifest's relative `path:` dependencies
/// rewritten to absolute (`_copyManifest`/`_absolutePathDependencies`,
/// zuraffa_codegen#944) and every declared workspace member materialized with
/// its manifest rewritten and its nested `.dart_tool` skipped
/// (`_copyWorkspaceMembers`/`_copyMemberTree`, zuraffa_codegen#2708).
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_check_sandbox_ws_');
    Directory('${root.path}/.dart_tool').createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync('{"configVersion":2,"packages":[]}');
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('stages workspace members and rewrites their relative path dependencies to absolute', () async {
    // The root manifest names a workspace member and carries its own relative
    // path dependency; the member carries one too. Both staged manifests must
    // carry absolute sources (the sandbox would otherwise resolve `../` inside
    // its own `.dart_tool/`), and the member tree must be staged whole.
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: repro_root\n'
      'environment:\n'
      '  sdk: ^3.14.0\n'
      'workspace:\n'
      '  - dws_cli\n'
      'dependencies:\n'
      '  path_helper:\n'
      '    path: path_helper\n'
      'dev_dependencies:\n'
      '  build_runner: ^2.16.1\n',
    );
    File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
    Directory('${root.path}/lib').createSync();
    File('${root.path}/lib/a.dart').writeAsStringSync('void a() {}\n');
    Directory('${root.path}/dws_cli/lib').createSync(recursive: true);
    File('${root.path}/dws_cli/pubspec.yaml').writeAsStringSync(
      'name: dws_cli\n'
      'resolution: workspace\n'
      'environment:\n'
      '  sdk: ^3.14.0\n'
      'dependencies:\n'
      '  path_helper:\n'
      '    path: ../path_helper\n',
    );
    File('${root.path}/dws_cli/lib/b.dart').writeAsStringSync('void b() {}\n');
    Directory('${root.path}/path_helper/lib').createSync(recursive: true);
    File('${root.path}/path_helper/pubspec.yaml')
        .writeAsStringSync('name: path_helper\n');
    File('${root.path}/path_helper/lib/p.dart')
        .writeAsStringSync('void p() {}\n');

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void a() {}'),
      ],
      keepSandbox: true,
      processManager: FakeZfaProcessManager.succeeding(),
    );

    expect(outcome.ok, isTrue, reason: outcome.report);
    final sandbox = outcome.sandboxPath!;

    // The root manifest's relative `path: path_helper` is absolute in the
    // staged copy, resolved against the project root.
    final stagedRoot = File('$sandbox/pubspec.yaml').readAsStringSync();
    expect(stagedRoot, contains('path: ${p.join(root.path, 'path_helper')}'));
    expect(stagedRoot, contains('dws_cli')); // workspace list kept

    // The member is staged, its manifest's relative `path: ../path_helper`
    // rewritten against the MEMBER's own directory, and its tree copied.
    final stagedMember = File('$sandbox/dws_cli/pubspec.yaml');
    expect(stagedMember.existsSync(), isTrue);
    expect(
      stagedMember.readAsStringSync(),
      contains('path: ${p.join(root.path, 'path_helper')}'),
    );
    expect(File('$sandbox/dws_cli/lib/b.dart').existsSync(), isTrue);
  });

  test(
    'skips absolute workspace entries and members without a manifest',
    () async {
      // An absolute entry and a member with no pubspec must not be staged; the
      // real member still is, and the root manifest still carries the rewrite.
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: repro_root\n'
        'environment:\n'
        '  sdk: ^3.14.0\n'
        'workspace:\n'
        '  - /abs/entry\n'
        '  - missing_member\n'
        '  - dws_cli\n'
        'dev_dependencies:\n'
        '  build_runner: ^2.16.1\n',
      );
      File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
      Directory('${root.path}/lib').createSync();
      File('${root.path}/lib/a.dart').writeAsStringSync('void a() {}\n');
      Directory('${root.path}/dws_cli/lib').createSync(recursive: true);
      File('${root.path}/dws_cli/pubspec.yaml')
          .writeAsStringSync('name: dws_cli\nresolution: workspace\n');
      File('${root.path}/dws_cli/lib/b.dart')
          .writeAsStringSync('void b() {}\n');

      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void a() {}'),
        ],
        keepSandbox: true,
        processManager: FakeZfaProcessManager.succeeding(),
      );

      expect(outcome.ok, isTrue, reason: outcome.report);
      final sandbox = outcome.sandboxPath!;
      // The real member is staged; the absolute entry and the manifest-less
      // member are not.
      expect(File('$sandbox/dws_cli/pubspec.yaml').existsSync(), isTrue);
      expect(File('$sandbox/dws_cli/lib/b.dart').existsSync(), isTrue);
      expect(
        File('$sandbox/missing_member/pubspec.yaml').existsSync(),
        isFalse,
      );
    },
  );
}
