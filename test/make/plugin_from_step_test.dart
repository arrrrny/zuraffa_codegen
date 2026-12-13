import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// `pluginFromStep` is the adapter between a [MakeStep] and a concrete plugin
/// (zuraffa_codegen#124). An unknown or unwired plugin must fail loudly with
/// exit `2`, never plan nothing and report success (#126).
void main() {
  group('pluginFromStep', () {
    test('builds an entity plugin for entity:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(plugin.id, 'entity');
    });

    test('builds a repository plugin for repository:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'repository', target: 'Product'),
      );
      expect(plugin.id, 'repository');
    });

    test('builds an agent-tools plugin from a pack step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'agent_tools',
          target: 'BrowserToolPack',
          spec: const {
            'agent': 'zuraffa_browser',
            'description': 'Browser tools.',
            'tools': [
              {
                'name': 'browser_open',
                'description': 'Open a tab.',
                'arguments': {'url': 'String'},
                'outputType': 'String',
              },
            ],
          },
        ),
      );
      expect(plugin, isA<AgentToolsPlugin>());
      expect(plugin.id, 'agent_tools');
      final pack = (plugin as AgentToolsPlugin).packs.single;
      expect(pack.name, 'BrowserToolPack');
      expect(pack.agent, 'zuraffa_browser');
      expect(pack.tools.single.name, 'browser_open');
      expect(pack.tools.single.intentName, 'BrowserOpenIntent');
      expect(pack.tools.single.arguments.single.name, 'url');
    });

    test('builds a usecase plugin from a fully specified step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {
            'identityFields': ['id'],
            'phases': [
              {
                'name': 'run',
                'inputType': 'UpdateProductIntent',
                'outputType': 'Product',
                'serviceField': '_service',
                'executeMethod': 'run',
              },
            ],
          },
        ),
      );
      expect(plugin.id, 'usecase');
    });

    test('a phase carries its call convention and arguments', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'identityFields': ['taskId'],
            'dependencies': ['PoolTaskRepository'],
            'phases': [
              {
                'name': 'claim',
                'inputType': 'ClaimTaskIntent',
                'outputType': 'PoolTask',
                'serviceField': 'repository',
                'executeMethod': 'getById',
                'call': 'context',
                'arguments': ['stepInput.taskId'],
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      final phase = plugin.usecases.single.phases.single;
      expect(phase.call, DurablePhaseCall.context);
      expect(phase.arguments, ['stepInput.taskId']);
    });

    test('an empty phase arguments list means no leading arguments', () {
      // A capability method that takes only the trailing context
      // (`count(ZfaContext ctx)`): `[]` is intentional, distinct from an
      // absent entry, which leaves the arguments to be inferred.
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'CountTasks',
          spec: const {
            'identityFields': ['taskId'],
            'dependencies': ['PoolTaskRepository'],
            'phases': [
              {
                'name': 'count',
                'inputType': 'CountTasksIntent',
                'outputType': 'TaskCount',
                'serviceField': 'repository',
                'executeMethod': 'count',
                'call': 'context',
                'arguments': <String>[],
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.phases.single.arguments, isEmpty);
    });

    test('an absent phase call is inferred, an unknown one is refused', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ClaimTask',
          spec: const {
            'identityFields': ['taskId'],
            'phases': [
              {
                'name': 'claim',
                'inputType': 'ClaimTaskIntent',
                'outputType': 'PoolTask',
                'serviceField': 'repository',
                'executeMethod': 'getById',
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.phases.single.call, isNull);
      expect(plugin.usecases.single.phases.single.arguments, isNull);

      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'ClaimTask',
            spec: const {
              'identityFields': ['taskId'],
              'phases': [
                {
                  'name': 'claim',
                  'inputType': 'ClaimTaskIntent',
                  'outputType': 'PoolTask',
                  'serviceField': 'repository',
                  'executeMethod': 'getById',
                  'call': 'guessed',
                },
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('guessed'),
          ),
        ),
      );
    });

    test(
      'builds an ephemeral usecase plugin when no durable structure is given',
      () {
        // zuraffa_codegen#486: a spec without identityFields/phases is the
        // ephemeral archetype, not a usage error.
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'NavigateUrl',
            spec: const {
              'intentType': 'NavigateUrlIntent',
              'outputType': 'BrowserTabDocument',
              'kind': 'use',
              'dependencies': ['BrowserEngineDriver'],
            },
          ),
        ) as UseCasePlugin;
        final spec = plugin.usecases.single;
        expect(spec.durable, isFalse);
        expect(spec.kind, UseCaseKind.use);
        expect(spec.identityFields, isEmpty);
        expect(spec.phases, isEmpty);
        expect(spec.intentType, 'NavigateUrlIntent');
        expect(spec.outputType, 'BrowserTabDocument');
      },
    );

    test('a durable spec still requires identityFields and phases', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'UpdateProduct',
            spec: const {'durable': true},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('a partial durable structure names the missing half', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'UpdateProduct',
            spec: const {
              'identityFields': ['id'],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('phases'),
          ),
        ),
      );
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'UpdateProduct',
            spec: const {
              'phases': [
                {
                  'name': 'run',
                  'inputType': 'UpdateProductIntent',
                  'outputType': 'Product',
                  'serviceField': '_service',
                  'executeMethod': 'run',
                },
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('identityFields'),
          ),
        ),
      );
    });

    test('an explicit durable: false with identityFields is rejected', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'UpdateProduct',
            spec: const {
              'durable': false,
              'identityFields': ['id'],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('an explicit durable: false may declare one phase to wire the body', () {
      // zuraffa_codegen#574: the ephemeral archetype had no way to declare the
      // port call it should generate, and durable structure with
      // `durable: false` was refused.
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ReadNavigationState',
          spec: const {
            'durable': false,
            'intentType': 'ReadNavigationStateIntent',
            'outputType': 'NavigationState',
            'kind': 'use',
            'dependencies': ['WebViewPlatformPort'],
            'phases': [
              {
                'name': 'run',
                'inputType': 'ReadNavigationStateIntent',
                'outputType': 'NavigationState',
                'serviceField': '_webViewPlatformPort',
                'executeMethod': 'readNavigationState',
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      final spec = plugin.usecases.single;
      expect(spec.durable, isFalse);
      expect(spec.phases, hasLength(1));
      expect(spec.identityFields, isEmpty);
    });

    test('an ephemeral spec wires at most one phase', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'ReadNavigationState',
            spec: const {
              'durable': false,
              'intentType': 'ReadNavigationStateIntent',
              'outputType': 'NavigationState',
              'phases': [
                {
                  'name': 'first',
                  'inputType': 'ReadNavigationStateIntent',
                  'outputType': 'NavigationState',
                  'serviceField': '_port',
                  'executeMethod': 'read',
                },
                {
                  'name': 'second',
                  'inputType': 'ReadNavigationStateIntent',
                  'outputType': 'NavigationState',
                  'serviceField': '_port',
                  'executeMethod': 'read',
                },
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('one phase'),
          ),
        ),
      );
    });

    test('an ephemeral phase must match the intent and output types', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'ReadNavigationState',
            spec: const {
              'durable': false,
              'intentType': 'ReadNavigationStateIntent',
              'outputType': 'NavigationState',
              'phases': [
                {
                  'name': 'run',
                  'inputType': 'OtherIntent',
                  'outputType': 'NavigationState',
                  'serviceField': '_port',
                  'executeMethod': 'read',
                },
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('inputType'),
          ),
        ),
      );
    });

    test('an ephemeral phase is refused for a non-async kind', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'ReadNavigationState',
            spec: const {
              'durable': false,
              'intentType': 'ReadNavigationStateIntent',
              'outputType': 'NavigationState',
              'kind': 'sync',
              'phases': [
                {
                  'name': 'run',
                  'inputType': 'ReadNavigationStateIntent',
                  'outputType': 'NavigationState',
                  'serviceField': '_port',
                  'executeMethod': 'read',
                },
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('kind'),
          ),
        ),
      );
    });

    test('a non-boolean durable is rejected, never inferred around', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'UpdateProduct',
            spec: const {'durable': 'true'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('parses an explicit replaySafe: true through the make spec', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Counter',
          spec: const {
            'fields': {'id': 'String'},
            'intents': [
              {'name': 'Ping', 'replaySafe': true},
            ],
          },
        ),
      ) as EntityPlugin;
      final intent = plugin.entities.single.intents.single;
      expect(intent.name, 'Ping');
      expect(intent.replaySafe, isTrue);
    });

    test('parses the entity spec imports list and the project root '
        '(issue #498)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'ImportProbe',
          spec: const {
            'archetype': 'value',
            'fields': {'state': 'NavigationState'},
            'imports': ['../navigation_state/navigation_state.dart'],
          },
        ),
        root: '/tmp/shop_app',
      ) as EntityPlugin;
      expect(plugin.root, '/tmp/shop_app');
      expect(plugin.entities.single.imports, [
        '../navigation_state/navigation_state.dart',
      ]);
    });

    test('parses schemaVersion and migrateWireName through the make spec '
        '(issue #525)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Profile',
          spec: const {
            'principalKey': 'profileId',
            'fields': {'profileId': 'String'},
            'schemaVersion': 2,
            'migrateWireName': 'migrateProfile',
          },
        ),
      ) as EntityPlugin;
      final entity = plugin.entities.single;
      expect(entity.schemaVersion, 2);
      expect(entity.migrateWireName, 'migrateProfile');
    });

    test('parses a composite principalKey list through the make spec '
        '(issue #537)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'CookieRecord',
          spec: const {
            'principalKey': ['profileId', 'domain', 'path', 'name'],
            'fields': {
              'profileId': 'String',
              'domain': 'String',
              'path': 'String',
              'name': 'String',
            },
          },
        ),
      ) as EntityPlugin;
      expect(plugin.entities.single.principalKey, [
        'profileId',
        'domain',
        'path',
        'name',
      ]);
    });

    test('parses schemaVersion and migrateWireName on a hierarchy branch '
        '(issue #525)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Account',
          spec: const {
            'fields': {'id': 'String'},
            'hierarchy': [
              {
                'name': 'AdminProfile',
                'fields': {'role': 'String'},
                'schemaVersion': 3,
                'migrateWireName': 'migrateAdminProfile',
              },
            ],
          },
        ),
      ) as EntityPlugin;
      final branch = plugin.entities[1];
      expect(branch.name, 'AdminProfile');
      expect(branch.schemaVersion, 3);
      expect(branch.migrateWireName, 'migrateAdminProfile');
    });

    test('rejects a non-integer schemaVersion, quoting the value '
        '(issue #525)', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'Profile',
            spec: const {
              'fields': {'id': 'String'},
              'schemaVersion': 'two',
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains("'two'"),
          ),
        ),
      );
    });

    test('rejects a migrateWireName that is not a Dart identifier '
        '(issue #525)', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'Profile',
            spec: const {
              'fields': {'id': 'String'},
              'migrateWireName': 'not a symbol',
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains("'not a symbol'"),
          ),
        ),
      );
    });

    test('rejects a non-string migrateWireName (issue #525)', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'Profile',
            spec: const {
              'fields': {'id': 'String'},
              'migrateWireName': 2,
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects a malformed entity imports list', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'ImportProbe',
            spec: const {
              'fields': {'id': 'String'},
              'imports': 'oops',
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('parses a @ZorphyValue hierarchy from the make spec (issue #306)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'UiNode',
          spec: const {
            'archetype': 'value',
            'path': 'lib/src/ast/ui_node.dart',
            'discriminator': 'nodeType',
            'explicitSubTypes': ['LayoutUiNode'],
            'fields': {'contractId': 'String'},
            'hierarchy': [
              {
                'name': 'LayoutUiNode',
                'implements': 'UiNode',
                'fields': {'children': 'List<UiNode>'},
              },
              {'name': 'StackUiNode', 'implements': 'LayoutUiNode'},
            ],
          },
        ),
      ) as EntityPlugin;

      expect(plugin.entities, hasLength(3));
      final root = plugin.entities.first;
      expect(root.name, 'UiNode');
      expect(root.archetype, ZorphyArchetype.value);
      expect(root.path, 'lib/src/ast/ui_node.dart');
      expect(root.discriminator, 'nodeType');
      expect(root.explicitSubTypes, ['LayoutUiNode']);

      final intermediate = plugin.entities[1];
      expect(intermediate.path, 'lib/src/ast/ui_node.dart');
      expect(intermediate.implementsType, 'UiNode');
      expect(intermediate.archetype, ZorphyArchetype.value);

      final leaf = plugin.entities[2];
      expect(leaf.name, 'StackUiNode');
      expect(leaf.implementsType, 'LayoutUiNode');
      expect(leaf.fields, isEmpty);
    });

    test('parses the root intent replaySafe from the make spec', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Ping',
          spec: const {
            'archetype': 'intent',
            'replaySafe': true,
            'fields': {'id': 'String'},
          },
        ),
      ) as EntityPlugin;
      final root = plugin.entities.single;
      expect(root.archetype, ZorphyArchetype.intent);
      expect(root.replaySafe, isTrue);
    });

    test('parses a branch intent from the make spec', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'UiNode',
          spec: const {
            'archetype': 'value',
            'hierarchy': [
              {
                'name': 'LayoutUiNode',
                'implements': 'UiNode',
                'intents': [
                  {'name': 'Focus', 'replaySafe': true},
                ],
              },
            ],
          },
        ),
      ) as EntityPlugin;
      final branch = plugin.entities[1];
      expect(branch.intents.single.name, 'Focus');
      expect(branch.intents.single.replaySafe, isTrue);
    });

    test('throws on a hierarchy entry that is not an object', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'UiNode',
            spec: const {
              'archetype': 'value',
              'hierarchy': [42],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('hierarchy[0]'),
          ),
        ),
      );
    });

    test('throws on a hierarchy entry without a name', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'UiNode',
            spec: const {
              'archetype': 'value',
              'hierarchy': [
                {'implements': 'UiNode'},
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('without a "name"'),
          ),
        ),
      );
    });

    test('throws on a non-string explicitSubTypes entry', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'Shape',
            spec: const {
              'archetype': 'union',
              'explicitSubTypes': ['Circle', 7],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('defaults replaySafe to false when the make spec omits it', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Counter',
          spec: const {
            'fields': {'id': 'String'},
            'intents': [
              {'name': 'Ping'},
            ],
          },
        ),
      ) as EntityPlugin;
      expect(plugin.entities.single.intents.single.replaySafe, isFalse);
    });

    test('builds a state plugin for state:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'state', target: 'Product'),
      );
      expect(plugin.id, 'state');
    });

    test('passes a state step entityPath override through to the plugin', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'state',
          target: 'Product',
          spec: const {'entityPath': 'lib/src/domain/model/product.dart'},
        ),
      ) as StatePlugin;

      expect(plugin.entityPath, 'lib/src/domain/model/product.dart');
    });

    test('builds a di plugin for di:Product', () {
      final plugin = pluginFromStep(MakeStep(plugin: 'di', target: 'Product'));
      expect(plugin.id, 'di');
    });

    test('throws when a di step has no target', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'di')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });

    test('builds a package plugin from the step payload', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'package',
          spec: const {'name': 'demo', 'mode': 'zfa.package_mode'},
        ),
      );
      expect(plugin, isA<PackagePlugin>());
      final package = (plugin as PackagePlugin).package;
      expect(package.name, 'demo');
      expect(package.mode, 'zfa.package_mode');
    });

    test('defaults the package mode when the payload omits it', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'package', target: 'notes_package', spec: const {}),
      ) as PackagePlugin;
      expect(plugin.package.name, 'notes_package');
      expect(plugin.package.mode, 'zfa.package_mode');
    });

    test('builds a module plugin from the step payload', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'module',
          target: 'Catalog',
          spec: const {
            'features': ['product'],
            'dependsOn': ['session'],
            'descriptors': ['Product.descriptor'],
            'lifecycle': true,
          },
        ),
      ) as ModulePlugin;
      expect(plugin.module.name, 'Catalog');
      expect(plugin.module.features, ['product']);
      expect(plugin.module.dependsOn, ['session']);
      expect(plugin.module.descriptors, ['Product.descriptor']);
      expect(plugin.module.lifecycle, isTrue);
      expect(plugin.module.resolvedId, 'catalog');
    });

    test('a module step without a target is a usage error', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'module')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });

    test('builds a platform plugin from the step payload', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'platform',
          target: 'Share',
          spec: const {'channel': 'share_plugin'},
        ),
      ) as PlatformPlugin;
      expect(plugin.platform.name, 'Share');
      expect(plugin.platform.resolvedChannel, 'share_plugin');
    });

    test('rejects a package name that would escape the output directory', () {
      expect(
        () => pluginFromStep(
          MakeStep(plugin: 'package', spec: const {'name': '../escape'}),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('not a valid Dart identifier'),
          ),
        ),
      );
    });

    test('rejects a package name with a space', () {
      expect(
        () => pluginFromStep(
          MakeStep(plugin: 'package', spec: const {'name': 'My Package'}),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('not a valid Dart identifier'),
          ),
        ),
      );
    });

    test('accepts a hyphenated package name', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'package', spec: const {'name': 'ledger-book'}),
      ) as PackagePlugin;
      expect(plugin.package.name, 'ledger-book');
    });

    test('throws when a package step names no package', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'package')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a package name'),
          ),
        ),
      );
    });

    test('throws when an unwired plugin is named', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'mystery', target: 'Product')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            allOf(contains('not wired'), isNot(contains('#124'))),
          ),
        ),
      );
    });

    test('throws when a single-target plugin has no target', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'repository')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });

    test('a bare --sync repository step refuses the unknown key type', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'repository',
            target: 'Order',
            spec: const {'sync': true},
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('--sync'),
          ),
        ),
      );
    });

    test('a bare repository step without --sync keeps the String default', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'repository', target: 'Product'),
      );
      expect(plugin.id, 'repository');
    });

    test('a non-string principalKey component is a grammar error', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'repository',
            target: 'Listing',
            spec: const {
              'principalKey': ['sellerId', 42],
              'fields': {'sellerId': 'String', 'sku': 'String'},
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('non-empty field name'),
          ),
        ),
      );
    });

    test('a duplicated principalKey component is a grammar error', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'repository',
            target: 'Listing',
            spec: const {
              'principalKey': ['sku', 'sku'],
              'fields': {'sku': 'String'},
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('twice'),
          ),
        ),
      );
    });
  });

  group('defaultSpecFor', () {
    test('gives an entity step a usable default payload', () {
      final spec = defaultSpecFor(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(spec['principalKey'], 'id');
      expect(spec['fields'], isA<Map>());
    });

    test('is empty for an unknown plugin', () {
      expect(
        defaultSpecFor(MakeStep(plugin: 'mystery', target: 'Thing')),
        isEmpty,
      );
    });
  });

  group('synthesizedSpecFor', () {
    test('gives a closure-synthesized usecase a complete durable spec', () {
      final spec = synthesizedSpecFor(
        MakeStep(plugin: 'usecase', target: 'Product'),
      );
      expect(spec['outputType'], 'Product');
      expect(spec['identityFields'], isA<List>());
      expect(spec['phases'], isA<List>());
    });

    test('defers to defaultSpecFor for a non-usecase plugin', () {
      final spec = synthesizedSpecFor(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(spec['fields'], isA<Map>());
    });
  });

  group('dependencyTargetFor', () {
    test('uses the usecase outputType for a synthesized entity', () {
      final target = dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {'outputType': 'Product'},
        ),
      );
      expect(target, 'Product');
    });

    test('falls back to the step target when no outputType is declared', () {
      final target = dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      );
      expect(target, 'UpdateProduct');
    });

    test('forwards the step target for a non-entity provider', () {
      final target = dependencyTargetFor(
        providerId: 'repository',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      );
      expect(target, 'UpdateProduct');
    });
  });
}
