// Regression test for #2209 group 4: the emitted fromWire factories must not
// throw TypeError on malformed wire maps. Before the fix, unchecked `as` casts
// threw; after the fix they degrade to defaults/drops. This generates the real
// client library into a throwaway package and executes the codecs.
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import '../../support/zuraffa_core_gate.dart';

void main() {
  test(
    'emitted CapabilitySet/Request/Error fromWire tolerate malformed maps',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      if (coreRoot == null || coreVersion == null) {
        markTestSkipped('zuraffa_core not resolvable from package_config.json');
        return;
      }

      final temp = Directory.systemTemp.createTempSync('zcg_fromwire_');
      addTearDown(() => temp.deleteSync(recursive: true));

      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        version: '1.2.0',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_navigate',
            description: 'Navigate the active tab.',
            arguments: [BrowserRpcArgumentSpec(name: 'url', type: 'String')],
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

      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: browser_rpc_app\n');
      final operations = (await BrowserRpcPlugin(
        spec: spec,
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;

      // Only lib/ outputs: the harness executes the codecs, it does not run the
      // emitted contract suite (which would need the test dependency).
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

      final project = Directory('${temp.path}/p')..createSync(recursive: true);
      files.forEach((path, content) {
        final file = File('${project.path}/$path')..createSync(recursive: true);
        file.writeAsStringSync(content);
      });

      final pub = await Process.run(
        Platform.resolvedExecutable,
        ['pub', 'get'],
        workingDirectory: project.path,
      );
      expect(pub.exitCode, 0, reason: 'pub get failed:\n${pub.stderr}');

      final ProcessResult result = await Process.run(
        Platform.resolvedExecutable,
        ['run', 'tool/harness.dart'],
        workingDirectory: project.path,
      );
      expect(
        result.exitCode,
        0,
        reason: 'harness crashed:\n${result.stdout}\n${result.stderr}',
      );
      expect(
        result.stdout,
        contains('DONE'),
        reason: 'expected DONE marker in harness output',
      );
      expect(
        result.stdout,
        isNot(contains('THREW')),
        reason: 'a fromWire threw on a malformed wire map:\n${result.stdout}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

/// Exercises the three emitted codecs: valid round-trips (negative control) and
/// malformed maps that must degrade instead of throwing TypeError.
const String _harness = r'''
import 'package:browser_rpc_app/src/domain/browser_rpc/browser_rpc_client.dart';

void _ok(String name, void Function() body) {
  try {
    body();
    print('OK $name');
  } catch (e) {
    print('THREW $name: $e');
  }
}

void main() {
  _ok('capabilitySet valid roundtrip', () {
    final s = CapabilitySet(
      version: '1.0.0',
      transport: BrowserRpcTransport.embedded,
      platform: 'linux',
      capabilities: {'browser.tabs'},
      availability: {'browser.tabs': BrowserRpcCapabilityAvailability.supported},
    );
    final decoded = CapabilitySet.fromWire(s.toWire());
    if (decoded.version != '1.0.0' ||
        decoded.transport != BrowserRpcTransport.embedded ||
        decoded.platform != 'linux' ||
        !decoded.capabilities.contains('browser.tabs')) {
      throw StateError('roundtrip mismatch');
    }
  });

  _ok('capabilitySet malformed degrades', () {
    final s = CapabilitySet.fromWire({
      'version': 123,
      'platform': 456,
      'capabilities': 'not-a-list',
      'availability': 'not-a-map',
      'transport': 789,
    });
    if (s.version != '' ||
        s.platform != '' ||
        s.capabilities.isNotEmpty ||
        s.availability.isNotEmpty ||
        s.transport != null) {
      throw StateError('unexpected defaults: '
          '${s.version}|${s.platform}|${s.capabilities}|'
          '${s.availability}|${s.transport}');
    }
  });

  _ok('request malformed degrades', () {
    final r = BrowserRpcRequest.fromWire(
        {'capability': 123, 'arguments': 'nope'});
    if (r.capability != '' || r.arguments.isNotEmpty) {
      throw StateError('unexpected: ${r.capability}|${r.arguments}');
    }
  });

  _ok('request valid roundtrip', () {
    final r = BrowserRpcRequest(
      capability: 'browser.navigate',
      arguments: {'url': 'https://example.com'},
    );
    final decoded = BrowserRpcRequest.fromWire(r.toWire());
    if (decoded.capability != 'browser.navigate' ||
        decoded.arguments['url'] != 'https://example.com') {
      throw StateError('request roundtrip mismatch');
    }
  });

  _ok('error malformed degrades', () {
    final e = BrowserRpcError.fromWire(
        {'code': 123, 'message': 456, 'details': 'nope'});
    if (e.message != 'browser RPC failure' || e.details.isNotEmpty) {
      throw StateError('unexpected: ${e.message}|${e.details}');
    }
    if (e is! BrowserRpcExecutionError) {
      throw StateError('wrong type: ${e.runtimeType}');
    }
  });

  _ok('error valid roundtrip', () {
    final e = BrowserRpcUnsupportedCapabilityError('nope',
        details: {'k': 'v'});
    final decoded = BrowserRpcError.fromWire(e.toWire());
    if (decoded.message != 'nope' ||
        decoded.details['k'] != 'v' ||
        decoded is! BrowserRpcUnsupportedCapabilityError) {
      throw StateError('error roundtrip mismatch');
    }
  });

  print('DONE');
}
''';