import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/ci/ci_scaffold.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';

const _flavor = FederatedPluginSpec(
  name: 'share',
  org: 'com.example',
  platforms: [
    FederatedPlatform.android,
    FederatedPlatform.ios,
    FederatedPlatform.web,
  ],
);

void main() {
  group('FederatedWorkspaceEmitter', () {
    final plan = const FederatedWorkspaceEmitter(spec: _flavor).plan();
    final byPath = {for (final operation in plan) operation.path: operation};

    test('emits every workspace file exactly once', () {
      expect(byPath.length, plan.length, reason: 'a path was emitted twice');
      expect(
        byPath.keys,
        containsAll(<String>[
          'pubspec.yaml',
          'scripts.yaml',
          'hooks/pre_commit.dart',
          'hooks/pre_push.dart',
          '.github/workflows/ci.yml',
          '.github/workflows/mutation.yml',
          'scripts/local_ci.sh',
          'mutation-scope.xml',
          'packages/share/pubspec.yaml',
          'packages/share/lib/share.dart',
          'packages/share/lib/src/share_module.dart',
          'packages/share/api.txt',
          'packages/share_platform_interface/pubspec.yaml',
          'packages/share_platform_interface/lib/share_platform_interface.dart',
          'packages/share_platform_interface/lib/src/share_platform.dart',
          'packages/share_platform_interface/lib/testing.dart',
          'packages/share_android/pubspec.yaml',
          'packages/share_ios/pubspec.yaml',
          'packages/share_web/pubspec.yaml',
          'tool/api_summary.dart',
        ]),
      );
      expect(plan, hasLength(32));
    });

    test('is deterministic: the same spec emits byte-identical files', () {
      final again = const FederatedWorkspaceEmitter(spec: _flavor).plan();
      expect(
        again.map((operation) => '${operation.path}\n${operation.content}'),
        plan.map((operation) => '${operation.path}\n${operation.content}'),
      );
    });

    test('the root pubspec is private and lists every member', () {
      final content = byPath['pubspec.yaml']!.content!;
      expect(content, contains('publish_to: none'));
      expect(
        content,
        contains('  zuraffa_mutation_gate: $zuraffaMutationGateConstraint'),
      );
      for (final directory in _flavor.memberDirectories) {
        expect(content, contains('  - $directory'));
      }
    });

    test('every workspace member declares the same lockstep version', () {
      final pubspecs = byPath.entries.where(
        (entry) => entry.key.endsWith('pubspec.yaml'),
      );
      expect(pubspecs, isNotEmpty);
      for (final entry in pubspecs) {
        expect(
          entry.value.content,
          contains('version: ${_flavor.version}'),
          reason: entry.key,
        );
      }
    });

    test('every workspace member opts into the workspace resolution', () {
      final members = byPath.entries.where(
        (entry) =>
            entry.key.endsWith('pubspec.yaml') && entry.key != 'pubspec.yaml',
      );
      expect(members, isNotEmpty);
      for (final entry in members) {
        expect(
          entry.value.content,
          contains('resolution: workspace'),
          reason: entry.key,
        );
      }
    });

    test('the automation tasks have an executable to run', () {
      final scripts = byPath['scripts.yaml']!.content!;
      expect(scripts, contains('mutation_test --run mutation-scope.xml'));
      expect(scripts, contains('api: dart run tool/api_summary.dart --check'));
      final root = byPath['pubspec.yaml']!.content!;
      expect(
        root,
        contains('  zuraffa_mutation_test: $mutationTestConstraint'),
      );
      expect(
        root,
        contains('  zuraffa_mutation_gate: $zuraffaMutationGateConstraint'),
      );
      expect(root, contains('  zuraffa_ci: $zuraffaCiConstraint'));
      expect(root, isNot(contains('  mutation_test: ')));
      final tool = byPath['tool/api_summary.dart']!.content!;
      expect(tool, contains("const packageName = 'share';"));
      expect(tool, contains('api.txt'));
      expect(tool, contains("arguments.contains('--check')"));
    });

    test('no pubspec commits dependency_overrides or a v7 constraint', () {
      for (final entry in byPath.entries) {
        if (!entry.key.endsWith('pubspec.yaml')) continue;
        final content = entry.value.content!;
        expect(
          content,
          isNot(contains('dependency_overrides')),
          reason: entry.key,
        );
        expect(
          content,
          isNot(matches(r'zuraffa\w*:\s*\^7\.')),
          reason: entry.key,
        );
        expect(
          content,
          isNot(matches(r'zorphy\w*:\s*\^2\.')),
          reason: entry.key,
        );
      }
    });

    test('the app-facing package endorses every platform implementation', () {
      final content = byPath['packages/share/pubspec.yaml']!.content!;
      expect(content, contains('flutter:'));
      expect(content, contains('platforms:'));
      for (final platform in _flavor.platforms) {
        expect(
          content,
          contains('default_package: ${_flavor.platformPackage(platform)}'),
          reason: platform.wireName,
        );
      }
    });

    test('every platform package implements the app-facing plugin', () {
      for (final platform in _flavor.platforms) {
        final package = _flavor.platformPackage(platform);
        final content = byPath['packages/$package/pubspec.yaml']!.content!;
        expect(content, contains('implements: share'), reason: package);
        if (platform == FederatedPlatform.web) {
          expect(
            content,
            contains('pluginClass: ${_flavor.platformClassFor(platform)}'),
            reason: package,
          );
          expect(content, contains('fileName: $package.dart'), reason: package);
          expect(content, contains('flutter_web_plugins:'), reason: package);
        } else {
          expect(
            content,
            contains('dartPluginClass: ${_flavor.platformClassFor(platform)}'),
            reason: package,
          );
          expect(content, isNot(contains('pluginClass:')), reason: package);
        }
      }
    });

    test('the module disposes the platform contract in stop()', () {
      final content =
          byPath['packages/share/lib/src/share_module.dart']!.content!;
      expect(content, contains('extends ZfaModule'));
      expect(content, contains('Future<void> stop()'));
      expect(content, contains('SharePlatform.instance.dispose()'));
      expect(content, contains('const ShareModule()'));
    });

    test('the platform interface verifies its token', () {
      final content =
          byPath['packages/share_platform_interface/lib/src/share_platform.dart']!
              .content!;
      expect(content, contains('extends PlatformInterface'));
      expect(content, contains('super(token: _token)'));
      expect(
        content,
        contains('PlatformInterface.verifyToken(instance, _token)'),
      );
      expect(content, contains('SharePlatformFailureMapper'));
    });

    test('the testing library ships a fake and the conformance checks', () {
      final content =
          byPath['packages/share_platform_interface/lib/testing.dart']!
              .content!;
      expect(content, contains('FakeSharePlatform extends SharePlatform'));
      expect(content, contains('runSharePlatformConformance'));
    });

    test('each platform implementation binds itself in registerWith', () {
      for (final platform in _flavor.platforms) {
        final package = _flavor.platformPackage(platform);
        final content =
            byPath['packages/$package/lib/src/${package}_platform.dart']!
                .content!;
        if (platform == FederatedPlatform.web) {
          expect(
            content,
            contains('static void registerWith(Registrar registrar)'),
            reason: package,
          );
        } else {
          expect(
            content,
            contains('static void registerWith()'),
            reason: package,
          );
        }
        expect(
          content,
          contains(
            'SharePlatform.instance = ${_flavor.platformClassFor(platform)}()',
          ),
          reason: package,
        );
      }
    });

    test('the launch CI is one pinned caller of the shared gates', () {
      final content = byPath['.github/workflows/ci.yml']!.content!;
      expect(content, contains('permissions:'));
      expect(content, contains('contents: read'));
      expect(
        content,
        contains(
          'uses: arrrrny/zuraffa_ci/.github/workflows/'
          'reusable-federated-plugin.yml@',
        ),
      );
      expect(content, contains('test-concurrency: 2'));
      expect(content, isNot(contains(':latest')));
      expect(content, isNot(contains('@master')));
      expect(content, isNot(contains('dart test')));
      expect(content, isNot(contains('dart analyze')));
    });

    test('the Flutter workspace also gates the app package with Flutter', () {
      final content = byPath['.github/workflows/ci.yml']!.content!;
      expect(content, contains('reusable-flutter.yml@'));
      expect(content, contains('working-directory: packages/share'));
    });

    test('the mutation caller runs the shared gate in diff mode', () {
      final content = byPath['.github/workflows/mutation.yml']!.content!;
      expect(content, contains('permissions:'));
      expect(content, contains('contents: read'));
      expect(
        content,
        contains(
          'uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
          'reusable-mutation.yml@',
        ),
      );
      expect(content, contains('mode: diff'));
      expect(content, contains('auto-scope: true'));
      expect(content, contains('auto-workspace: true'));
      expect(content, isNot(contains('@master')));
    });

    test('the local gate adapter execs zci', () {
      final content = byPath['scripts/local_ci.sh']!.content!;
      expect(content, contains('exec dart run zuraffa_ci:local_ci "\$@"'));
    });

    test('scripts.yaml and hooksman hooks are emitted', () {
      final scripts = byPath['scripts.yaml']!.content!;
      for (final task in ['format', 'analyze', 'test', 'verify', 'mutation']) {
        expect(scripts, contains(task), reason: task);
      }
      expect(
        byPath['hooks/pre_commit.dart']!.content,
        contains('PreCommitHook'),
      );
      expect(byPath['hooks/pre_push.dart']!.content, contains('PrePushHook'));
    });

    test('scripts.yaml and the pre-push hook drive a Flutter workspace with flutter test', () {
      final scripts = byPath['scripts.yaml']!.content!;
      expect(scripts, contains('flutter test'));
      expect(scripts, isNot(contains('dart test -j 2 packages')));
      final prePush = byPath['hooks/pre_push.dart']!.content!;
      expect(prePush, contains('flutter test'));
      expect(prePush, isNot(contains('dart test -j 2 packages')));
    });

    test('descriptions are YAML-quoted so special characters survive', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        description: 'A share plugin: v2 # with specials',
      );
      final plan = const FederatedWorkspaceEmitter(spec: spec).plan();
      final byPath = {
        for (final operation in plan) operation.path: operation.content!,
      };

      for (final path in ['pubspec.yaml', 'packages/share/pubspec.yaml']) {
        expect(
          byPath[path],
          contains('description: "A share plugin: v2 # with specials"'),
          reason: path,
        );
        final parsed = loadYaml(byPath[path]!);
        expect(
          parsed['description'],
          'A share plugin: v2 # with specials',
          reason: path,
        );
      }
    });

    test('duplicate platforms are emitted once', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        platforms: [
          FederatedPlatform.android,
          FederatedPlatform.android,
          FederatedPlatform.ios,
        ],
      );
      final plan = const FederatedWorkspaceEmitter(spec: spec).plan();
      final paths = plan.map((operation) => operation.path).toList();

      expect(
        paths.toSet().length,
        paths.length,
        reason: 'a path was emitted twice',
      );
      expect(paths, contains('packages/share_android/pubspec.yaml'));
      expect(paths, contains('packages/share_ios/pubspec.yaml'));

      final byPath = {for (final operation in plan) operation.path: operation};
      final root = byPath['pubspec.yaml']!.content!;
      expect(
        root.split('packages/share_android').length - 1,
        1,
        reason: 'root listed the android member once',
      );
      expect(
        root.split('packages/share_ios').length - 1,
        1,
        reason: 'root listed the ios member once',
      );

      final appPubspec = byPath['packages/share/pubspec.yaml']!.content!;
      expect(
        appPubspec.split('share_android: ^').length - 1,
        1,
        reason: 'dependency declared once',
      );
      expect(appPubspec, contains('share_ios: ^0.1.0'));
    });

    test('every Dart artifact carries the generated header', () {
      for (final entry in byPath.entries) {
        if (!entry.key.endsWith('.dart')) continue;
        expect(
          entry.value.content,
          startsWith('// GENERATED BY zuraffa_codegen'),
          reason: entry.key,
        );
        expect(
          entry.value.content,
          isNot(contains('\u0000')),
          reason: entry.key,
        );
      }
    });

    test('the mutation scope names a real emitted file and gates Flutter with flutter test', () {
      final content = byPath['mutation-scope.xml']!.content!;
      expect(
        content,
        contains(
          '<file>packages/share_platform_interface/lib/src/share_platform.dart</file>',
        ),
      );
      expect(content, contains('flutter test'));
      expect(content, isNot(contains('dart test -j 2 packages')));
    });

    group('pure-Dart workspace', () {
      const dartSpec = FederatedPluginSpec(
        name: 'ffi_bridge',
        flutter: false,
        platforms: [FederatedPlatform.linux, FederatedPlatform.web],
      );
      final dartPlan = const FederatedWorkspaceEmitter(spec: dartSpec).plan();
      final dartPaths = dartPlan.map((operation) => operation.path).toSet();

      test('emits the runtime platform selection instead of endorsed deps', () {
        expect(
          dartPaths,
          containsAll(<String>[
            'packages/ffi_bridge/lib/src/ffi_bridge_platform_selection.dart',
            'packages/ffi_bridge/lib/src/ffi_bridge_platform_selection_io.dart',
            'packages/ffi_bridge/lib/src/ffi_bridge_platform_selection_web.dart',
            'packages/ffi_bridge/lib/src/ffi_bridge_platform_selection_stub.dart',
          ]),
        );
        final pubspec = dartPlan
            .firstWhere(
              (operation) =>
                  operation.path == 'packages/ffi_bridge/pubspec.yaml',
            )
            .content!;
        expect(pubspec, isNot(contains('flutter:')));
        expect(pubspec, contains('ffi_bridge_linux:'));
        expect(pubspec, contains('ffi_bridge_web:'));
      });

      test('the pure-Dart workspace calls no Flutter gate', () {
        final content = dartPlan
            .firstWhere(
              (operation) => operation.path == '.github/workflows/ci.yml',
            )
            .content!;
        expect(content, isNot(contains('reusable-flutter.yml')));
      });

      test('the module registers the selected platform at start', () {
        final module = dartPlan
            .firstWhere(
              (operation) =>
                  operation.path ==
                  'packages/ffi_bridge/lib/src/ffi_bridge_module.dart',
            )
            .content!;
        expect(module, contains('registerFfiBridgePlatform();'));
      });

      test('the io selection registers the host platform', () {
        final io = dartPlan
            .firstWhere(
              (operation) => operation.path == 'packages/ffi_bridge/lib/src/ffi_bridge_platform_selection_io.dart',
            )
            .content!;
        expect(io, contains('Platform.isLinux'));
        expect(io, contains('FfiBridgeLinux.registerWith();'));
      });

      test('the pure-Dart mutation scope targets the interface package', () {
        final content = dartPlan
            .firstWhere((operation) => operation.path == 'mutation-scope.xml')
            .content!;
        expect(
          content,
          contains('dart test -j 2 packages/ffi_bridge_platform_interface'),
        );
      });

      test('the pure-Dart scripts.yaml keeps the full dart test command', () {
        final scripts = dartPlan
            .firstWhere((operation) => operation.path == 'scripts.yaml')
            .content!;
        expect(scripts, contains('dart test -j 2 packages'));
      });
    });
  });
}
