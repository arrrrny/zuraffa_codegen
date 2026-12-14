import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the browser RPC emitter (AGENTS.md rule 15).
///
/// The unit suite asserts substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics. This gate plans the real emitter output into a
/// throwaway package that resolves the actual `zuraffa_core` (and `test`, which
/// the emitted contract suite imports), then runs `dart analyze` over it.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_browser_rpc_compile'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test(
    'emitted browser RPC libraries compile against the real kernel',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      final testRoot = resolvedPackageRoot('test');
      if (coreRoot == null || coreVersion == null || testRoot == null) {
        markTestSkipped(
          'zuraffa_core or test not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved dependencies',
        );
        return;
      }

      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        version: '1.2.0',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_navigate',
            description: 'Navigate the active tab.',
            arguments: [
              BrowserRpcArgumentSpec(name: 'url', type: 'String'),
              BrowserRpcArgumentSpec(
                name: 'width',
                type: 'int',
                required: false,
              ),
            ],
            mutability: 'mutating',
            risk: 'medium',
            requiredCapabilities: ['browser.tabs'],
            resultContract: 'NavigationResult',
          ),
          BrowserRpcMethodSpec(
            name: 'browser_snapshot',
            description: 'Read the page as text.',
          ),
        ],
      );

      const packageName = 'browser_rpc_app';
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: $packageName\n');
      final operations = (await BrowserRpcPlugin(
        spec: spec,
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;

      final files = <String, String>{
        // The consuming repo gates on `flutter analyze --fatal-infos`
        // (flutter_lints). The two rules below are the ones that caught the
        // emitted seam (#649): they are analyzer built-ins, so the throwaway
        // package needs no lint package to resolve them.
        'analysis_options.yaml':
            'linter:\n'
            '  rules:\n'
            '    - annotate_overrides\n'
            '    - use_super_parameters\n',
        'pubspec.yaml':
            'name: $packageName\n'
            'publish_to: none\n'
            'environment:\n'
            '  sdk: ^3.13.0\n'
            'dependencies:\n'
            '  zuraffa_core: $coreVersion\n'
            'dev_dependencies:\n'
            '  test:\n'
            '    path: ${testRoot.path}\n'
            'dependency_overrides:\n'
            '  zuraffa_core:\n'
            '    path: ${coreRoot.path}\n',
      };
      for (final operation in operations) {
        files[operation.path] = operation.content!;
      }

      final report = await PooledCompilesCleanGate(
        processes: const LocalZfaProcessManager(),
        workspace: temp,
        concurrency: 1,
      ).run([CompilesCleanFixture(name: 'browser_rpc', files: files)]);

      final outcome = report.outcomes.single;
      expect(
        outcome.pubGet?.exitCode,
        0,
        reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
      );
      expect(
        outcome.analyze?.exitCode,
        0,
        reason:
            'emitted output does not compile:\n${outcome.analyze?.stdout}\n'
            '${outcome.analyze?.stderr}',
      );
      expect(report.passed, isTrue, reason: report.describe());

      // The emitted contract suite is the deliverable, so run it: both
      // transports are instantiated and must pass the same shared cases.
      final contract = await Process.run(Platform.resolvedExecutable, [
        'test',
        'test/domain/browser_rpc/browser_rpc_contract_test.dart',
      ], workingDirectory: '${temp.path}/browser_rpc');
      expect(
        contract.exitCode,
        0,
        reason:
            'the emitted contract suite failed:\n'
            '${contract.stdout}\n${contract.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
