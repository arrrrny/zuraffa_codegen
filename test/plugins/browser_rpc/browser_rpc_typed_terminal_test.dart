import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';
import 'browser_rpc_fixture.dart';

/// Behavioral proof for arrrrny/zuraffa_codegen#2609, on real emitted output.
///
/// The unit suite asserts substrings; this gate plans the post-#141 spec into a
/// throwaway package, analyzes it, then RUNS a test against the emitted client
/// that (a) calls the typed helpers with an optional argument omitted and
/// asserts the wire map does not carry the key, and (b) drives the emitted
/// bridge and embedded clients with a cancelled context and asserts a
/// transport error before any `bridge.send`/dispatch. Both are the acceptance
/// cases from the issue, observed on regenerated output rather than on the
/// emitter's text.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_browser_rpc_typed'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test(
    'emitted post-#141 client omits optional arguments and guards cancellation',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      final testRoot = resolvedPackageRoot('test');
      if (coreRoot == null || coreVersion == null || testRoot == null) {
        markTestSkipped(
          'zuraffa_core or test not resolvable from package_config.json — '
          'the behavioral gate needs the resolved dependencies',
        );
        return;
      }

      const packageName = 'browser_rpc_behavior_app';
      final operations = (await BrowserRpcPlugin(spec: post141Spec).plan(
        GenerationContext.create(fileSystem: InMemoryFileSystem()),
      )).operations;

      final files = <String, String>{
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
        for (final operation in operations) operation.path: operation.content!,
        'test/behavioral_test.dart': _behavioralSource,
      };

      final report = await PooledCompilesCleanGate(
        processes: const LocalZfaProcessManager(),
        workspace: temp,
        concurrency: 1,
      ).run([CompilesCleanFixture(name: 'post141_behavioral', files: files)]);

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
            'emitted post-#141 output does not compile:\n'
            '${outcome.analyze?.stdout}\n${outcome.analyze?.stderr}',
      );
      expect(report.passed, isTrue, reason: report.describe());

      final behavioral = await Process.run(Platform.resolvedExecutable, [
        'test',
        'test/behavioral_test.dart',
      ], workingDirectory: '${temp.path}/post141_behavioral');
      expect(
        behavioral.exitCode,
        0,
        reason:
            'the emitted post-#141 client failed the behavioral proof:\n'
            '${behavioral.stdout}\n${behavioral.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}

/// The test that runs inside the throwaway package against the emitted client.
const String _behavioralSource = '''
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:browser_rpc_behavior_app/src/domain/browser_rpc/browser_rpc_client.dart';
import 'package:browser_rpc_behavior_app/src/domain/browser_rpc/browser_rpc_capability.dart';
import 'package:browser_rpc_behavior_app/src/domain/browser_rpc/embedded_browser_rpc_client.dart';
import 'package:browser_rpc_behavior_app/src/domain/browser_rpc/bridge_browser_rpc_client.dart';

CapabilitySet _capabilities() => CapabilitySet(version: '1.0.0');

/// Records the arguments the typed helper puts on the wire.
class _RecordingClient implements BrowserRpcClient {
  _RecordingClient(this.capabilities);

  @override
  final CapabilitySet capabilities;

  Map<String, Object?>? lastArguments;

  @override
  BrowserRpcTransport get transport => BrowserRpcTransport.embedded;

  @override
  Future<BrowserRpcResponse> invoke(
    BrowserRpcRequest request,
    ZfaContext ctx,
  ) {
    lastArguments = request.arguments;
    return Future.value(BrowserRpcResponse.ok(null));
  }
}

class _RecordingBridge implements BrowserRpcBridge {
  int sendCount = 0;

  @override
  Future<Map<String, Object?>> send(Map<String, Object?> frame) async {
    sendCount++;
    return <String, Object?>{};
  }
}

class _AllowAllPolicy implements BrowserRpcPolicy {
  @override
  Future<BrowserRpcPolicyDecision> evaluate({
    required BrowserRpcRequest request,
    required BrowserRpcCapabilityDescriptor descriptor,
    required ZfaContext ctx,
  }) async => const BrowserRpcPolicyDecision.allow();
}

void main() {
  test('optional arguments are omitted from the wire when not supplied',
      () async {
    final client = _RecordingClient(_capabilities());
    final ctx = ZfaContext.root();

    await client.profileList(ctx: ctx);
    expect(client.lastArguments, isNot(contains('includeDisabled')));

    await client.sessionList(ctx: ctx);
    expect(client.lastArguments, isNot(contains('profileId')));

    await client.recipeList(ctx: ctx);
    expect(client.lastArguments, isNot(contains('profileId')));

    await client.markdownConvert(html: '<p>hi</p>', ctx: ctx);
    expect(client.lastArguments, isNot(contains('maxInputBytes')));

    // Required arguments are still always on the wire.
    await client.profileCreate(name: 'work', ctx: ctx);
    expect(client.lastArguments, contains('name'));
  });

  test('a cancelled context on the bridge fails with a transport error before '
      'bridge.send', () async {
    final bridge = _RecordingBridge();
    final client = BridgeBrowserRpcClient(
      bridge: bridge,
      capabilities: _capabilities(),
    );
    final token = CancellationToken();
    final ctx = ZfaContext.root(cancellation: token);
    token.cancel('cancelled by test');

    final response = await client.invoke(
      const BrowserRpcRequest(
        capability: 'browser_open',
        arguments: <String, Object?>{'url': 'sample'},
      ),
      ctx,
    );

    expect(response.error, isA<BrowserRpcTransportError>());
    expect(response.error!.message, 'cancelled by test');
    expect(response.error!.cause, isA<AppFailure>());
    expect(bridge.sendCount, 0);
  });

  test('a cancelled context on the embedded client fails before dispatch',
      () async {
    var handlerCalls = 0;
    final dispatcher = BrowserRpcDispatcher(
      catalog: BrowserRpcCatalog([
          BrowserRpcCapabilityDescriptor(
            name: 'browser_open',
            description: 'Open a URL.',
            inputSchema: {
              'type': 'object',
              'properties': {'url': {'type': 'string'}},
              'required': ['url'],
            },
            mutability: BrowserRpcMutability.readOnly,
            risk: BrowserRpcRisk.low,
            requiredCapabilities: <String>{},
            resultContract: 'void',
          ),
        ]),
      policy: _AllowAllPolicy(),
      handlers: {
        'browser_open': (Map<String, Object?> arguments) async {
          handlerCalls++;
          return null;
        },
      },
    );
    final client = EmbeddedBrowserRpcClient(
      dispatcher: dispatcher,
      capabilities: _capabilities(),
    );
    final token = CancellationToken();
    final ctx = ZfaContext.root(cancellation: token);
    token.cancel('cancelled by test');

    final response = await client.invoke(
      const BrowserRpcRequest(
        capability: 'browser_open',
        arguments: <String, Object?>{'url': 'sample'},
      ),
      ctx,
    );

    expect(response.error, isA<BrowserRpcTransportError>());
    expect(response.error!.message, 'cancelled by test');
    expect(handlerCalls, 0);
  });
}
''';
