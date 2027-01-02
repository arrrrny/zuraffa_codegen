// Regression test for #2742, two behaviors, proven by RUNNING the emitted seam
// in a throwaway package (the #2209 group-4 pattern):
//
//   1. a nullable optional intent field emits a JSON Schema type array
//      (`['boolean', 'null']`, `['string', 'null']`, `['integer', 'null']`)
//      instead of the bare Dart type string;
//   2. a throwing `BrowserRpcPolicy.evaluate` returns a failed
//      `BrowserRpcExecutionError` instead of escaping `dispatch`.
//
// Before the fix the emitted schema carries `'bool?'`-style bare types and the
// unwrapped `policy.evaluate` call lets the throw escape, so the harness fails
// on the unfixed tree and passes once the emitter is corrected.
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import '../../support/zuraffa_core_gate.dart';

void main() {
  test(
    'emitted nullable schema uses type arrays and a throwing policy returns '
    'BrowserRpcExecutionError',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      if (coreRoot == null || coreVersion == null) {
        markTestSkipped('zuraffa_core not resolvable from package_config.json');
        return;
      }

      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        version: '1.2.0',
        methods: [
          BrowserRpcMethodSpec(
            name: 'profile_list',
            description: 'List profiles.',
            arguments: [
              BrowserRpcArgumentSpec(
                name: 'includeDisabled',
                type: 'bool?',
                required: false,
              ),
              BrowserRpcArgumentSpec(
                name: 'profileId',
                type: 'String?',
                required: false,
              ),
            ],
            resultContract: 'ProfileList',
          ),
          BrowserRpcMethodSpec(
            name: 'browser_navigate',
            description: 'Navigate.',
            arguments: [BrowserRpcArgumentSpec(name: 'url', type: 'String')],
            mutability: 'mutating',
            risk: 'medium',
            requiredCapabilities: const [],
            resultContract: 'String',
          ),
        ],
      );

      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: browser_rpc_app\n');
      final operations = (await BrowserRpcPlugin(
        spec: spec,
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;

      final files = <String, String>{
        'pubspec.yaml':
            'name: browser_rpc_app\n'
            'publish_to: none\n'
            'environment:\n'
            '  sdk: ^3.13.0\n'
            'dependencies:\n'
            '  zuraffa_core: $coreVersion\n'
            'dependency_overrides:\n'
            '  zuraffa_core:\n'
            '    path: ${coreRoot.path}\n',
        'tool/harness.dart': _harness,
      };
      for (final operation in operations) {
        if (operation.path.startsWith('lib/')) {
          files[operation.path] = operation.content!;
        }
      }

      final temp = Directory.systemTemp.createTempSync('zcg_2742_');
      addTearDown(() => temp.deleteSync(recursive: true));

      final project = Directory('${temp.path}/p')..createSync(recursive: true);
      files.forEach((path, content) {
        final file = File('${project.path}/$path')..createSync(recursive: true);
        file.writeAsStringSync(content);
      });

      final pub = await Process.run(Platform.resolvedExecutable, [
        'pub',
        'get',
      ], workingDirectory: project.path);
      expect(pub.exitCode, 0, reason: 'pub get failed:\n${pub.stderr}');

      final result = await Process.run(
        Platform.resolvedExecutable,
        ['run', 'tool/harness.dart'],
        workingDirectory: project.path,
      );
      expect(
        result.exitCode,
        0,
        reason: 'harness failed (unfixed emitter?):\n${result.stdout}\n'
            '${result.stderr}',
      );
      expect(result.stdout, contains('DONE'));
      expect(result.stdout, isNot(contains('FAIL')));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

/// Emits-checks the two #2742 behaviors against the generated seam.
const String _harness = r'''
import 'dart:io';

import 'package:browser_rpc_app/src/domain/browser_rpc/browser_rpc_client.dart';
import 'package:browser_rpc_app/src/domain/browser_rpc/browser_rpc_capability.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

int _failures = 0;

void check(String name, bool ok, [String? detail]) {
  if (ok) {
    print('OK $name');
  } else {
    _failures++;
    print('FAIL $name ${detail ?? ''}');
  }
}

String _typeText(Object? type) =>
    type is List ? type.cast<String>().join(',') : (type?.toString() ?? '');

Map<String, Object?> _props(Map<String, Object?> schema) =>
    schema['properties']! as Map<String, Object?>;

Object? _typeOfProp(Map<String, Object?> props, String name) =>
    (props[name]! as Map<String, Object?>)['type'];

class _ThrowingPolicy implements BrowserRpcPolicy {
  @override
  Future<BrowserRpcPolicyDecision> evaluate({
    required BrowserRpcRequest request,
    required BrowserRpcCapabilityDescriptor descriptor,
    required ZfaContext ctx,
  }) async => throw StateError('policy boom');
}

void main() async {
  // (1) emitted nullable optional field -> JSON Schema type array.
  final profileList =
      browserRpcDescriptors.firstWhere((d) => d.name == 'profile_list');
  final props = _props(profileList.inputSchema);
  check(
    'includeDisabled -> ["boolean","null"]',
    _typeText(_typeOfProp(props, 'includeDisabled')) == 'boolean,null',
    'got ${_typeOfProp(props, 'includeDisabled')}',
  );
  check(
    'profileId -> ["string","null"]',
    _typeText(_typeOfProp(props, 'profileId')) == 'string,null',
    'got ${_typeOfProp(props, 'profileId')}',
  );

  // Scope guard: a non-nullable field keeps its single-string type.
  final navigate =
      browserRpcDescriptors.firstWhere((d) => d.name == 'browser_navigate');
  final navProps = _props(navigate.inputSchema);
  check(
    'url (non-nullable) stays "String"',
    _typeOfProp(navProps, 'url') == 'String',
    'got ${_typeOfProp(navProps, 'url')}',
  );

  // (2) a throwing policy.evaluate -> failed BrowserRpcExecutionError.
  final catalog = BrowserRpcCatalog(browserRpcDescriptors);
  final capabilities = catalog.capabilitySet(
    version: '1.0.0',
    transport: BrowserRpcTransport.embedded,
  );
  final dispatcher = BrowserRpcDispatcher(
    catalog: catalog,
    policy: _ThrowingPolicy(),
    handlers: {'browser_navigate': (args) async => 'never'},
  );
  try {
    final response = await dispatcher.dispatch(
      request: BrowserRpcRequest(
        capability: 'browser_navigate',
        arguments: {'url': 'x'},
      ),
      capabilities: capabilities,
      ctx: ZfaContext.root(),
    );
    final error = response.error;
    check(
      'throwing policy -> BrowserRpcExecutionError',
      error is BrowserRpcExecutionError &&
          error.message == 'policy evaluation threw',
      'got ${error.runtimeType}: ${error?.message}',
    );
  } catch (e) {
    check('throwing policy -> BrowserRpcExecutionError', false, 'escaped: $e');
  }

  if (_failures == 0) {
    print('DONE');
  } else {
    print('FAILURES: $_failures');
    exit(1);
  }
}
''';