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

/// The post-#141 method spec from arrrrny/zuraffa_codegen#2609: the 14 typed
/// helpers the browser_rpc emitter must reproduce (issue #2609 gap 3).
const BrowserRpcSpec post141Spec = BrowserRpcSpec(
  capability: 'BrowserRpc',
  version: '1.0.0',
  methods: [
    BrowserRpcMethodSpec(
      name: 'profile_list',
      description: 'List profiles.',
      arguments: [
        BrowserRpcArgumentSpec(
          name: 'includeDisabled',
          type: 'bool',
          required: false,
        ),
      ],
      resultContract: 'ProfileList',
    ),
    BrowserRpcMethodSpec(
      name: 'profile_create',
      description: 'Create a profile.',
      arguments: [BrowserRpcArgumentSpec(name: 'name', type: 'String')],
      resultContract: 'Profile',
    ),
    BrowserRpcMethodSpec(
      name: 'profile_update',
      description: 'Update a profile.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'name', type: 'String'),
        BrowserRpcArgumentSpec(name: 'enabled', type: 'bool'),
      ],
      resultContract: 'Profile',
    ),
    BrowserRpcMethodSpec(
      name: 'profile_delete',
      description: 'Delete a profile.',
      arguments: [BrowserRpcArgumentSpec(name: 'profileId', type: 'String')],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'profile_activate',
      description: 'Activate a profile.',
      arguments: [BrowserRpcArgumentSpec(name: 'profileId', type: 'String')],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'session_list',
      description: 'List sessions.',
      arguments: [
        BrowserRpcArgumentSpec(
          name: 'profileId',
          type: 'String',
          required: false,
        ),
      ],
      resultContract: 'SessionList',
    ),
    BrowserRpcMethodSpec(
      name: 'session_harvest',
      description: 'Harvest a session.',
      arguments: [BrowserRpcArgumentSpec(name: 'profileId', type: 'String')],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'session_restore',
      description: 'Restore a session.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'sessionId', type: 'String'),
      ],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'session_delete',
      description: 'Delete a session.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'sessionId', type: 'String'),
      ],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'recipe_list',
      description: 'List recipes.',
      arguments: [
        BrowserRpcArgumentSpec(
          name: 'profileId',
          type: 'String',
          required: false,
        ),
      ],
      resultContract: 'RecipeList',
    ),
    BrowserRpcMethodSpec(
      name: 'recipe_save',
      description: 'Save a recipe.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'name', type: 'String'),
      ],
      resultContract: 'Recipe',
    ),
    BrowserRpcMethodSpec(
      name: 'recipe_delete',
      description: 'Delete a recipe.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'recipeId', type: 'String'),
      ],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'recipe_replay',
      description: 'Replay a recipe.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'profileId', type: 'String'),
        BrowserRpcArgumentSpec(name: 'recipeId', type: 'String'),
      ],
      resultContract: 'void',
    ),
    BrowserRpcMethodSpec(
      name: 'markdown_convert',
      description: 'Convert HTML to markdown.',
      arguments: [
        BrowserRpcArgumentSpec(name: 'html', type: 'String'),
        BrowserRpcArgumentSpec(
          name: 'maxInputBytes',
          type: 'int',
          required: false,
        ),
      ],
      resultContract: 'String',
    ),
  ],
);
