import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

/// A two-method browser RPC spec shared by the emitter part tests.
const BrowserRpcSpec demoSpec = BrowserRpcSpec(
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

/// A generation context with an empty in-memory file system.
GenerationContext browserRpcContext() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());
