import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

import '../support/consumer_package.dart';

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

    test('builds a browser-rpc plugin from a declaration step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'browser_rpc',
          target: 'BrowserRpc',
          spec: const {
            'version': '1.2.0',
            'methods': [
              {
                'name': 'browser_navigate',
                'description': 'Navigate the active tab.',
                'arguments': [
                  {'name': 'url', 'type': 'String'},
                ],
                'mutability': 'mutating',
                'risk': 'medium',
                'requiredCapabilities': ['browser.tabs'],
                'resultContract': 'NavigationResult',
              },
            ],
          },
        ),
      );
      expect(plugin, isA<BrowserRpcPlugin>());
      expect(plugin.id, 'browser_rpc');
      final spec = (plugin as BrowserRpcPlugin).spec;
      expect(spec.capability, 'BrowserRpc');
      expect(spec.version, '1.2.0');
      expect(spec.methods.single.name, 'browser_navigate');
      expect(spec.methods.single.mutability, 'mutating');
      expect(spec.methods.single.requiredCapabilities, ['browser.tabs']);
    });

    test('an explicit empty transports list is not read as both', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'browser_rpc',
          target: 'BrowserRpc',
          spec: const {
            'transports': <String>[],
            'methods': [
              {'name': 'ping', 'description': 'Ping.'},
            ],
          },
        ),
      ) as BrowserRpcPlugin;
      expect(plugin.spec.transports, isEmpty);
      expect(
        plugin.spec.problems,
        contains(contains('no transport is selected')),
      );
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
      expect(phase.arguments!.single.expression, 'stepInput.taskId');
      expect(phase.arguments!.single.parameter, isNull);
    });

    test('a phase can name the context argument', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'FetchListing',
          spec: const {
            'outputType': 'Listing',
            'intentType': 'FetchListingIntent',
            'identityFields': ['id'],
            'dependencies': ['ScraperPort'],
            'phases': [
              {
                'name': 'fetch',
                'inputType': 'FetchListingIntent',
                'outputType': 'Listing',
                'serviceField': 'scraper',
                'executeMethod': 'fetchListing',
                'call': 'namedContext',
                'arguments': ['sku: intent.sku'],
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      expect(
        plugin.usecases.single.phases.single.call,
        DurablePhaseCall.namedContext,
      );
    });

    test('an explicit empty dependencies list stays empty', () {
      // zuraffa_codegen#1304: a pure-CPU use case has no injected port, so an
      // explicit `"dependencies": []` must not be replaced by a synthesized
      // `<Target>Repository` the consumer never declares.
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'SmartFilter',
          spec: const {
            'outputType': 'FilterVerdict',
            'intentType': 'ApplySmartFilterIntent',
            'dependencies': <String>[],
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.dependencies, isEmpty);
    });

    test('an absent dependencies list keeps the target repository', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'Product',
          spec: const {
            'outputType': 'Product',
            'intentType': 'UpdateProductIntent',
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.dependencies, ['ProductRepository']);
    });

    test('an explicit null dependencies entry keeps the target repository', () {
      // `containsKey` is true for an explicit null, but only a LIST is meant
      // to opt out of the legacy default (zuraffa_codegen#1304).
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'Product',
          spec: const {
            'outputType': 'Product',
            'intentType': 'UpdateProductIntent',
            'dependencies': null,
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.dependencies, ['ProductRepository']);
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

    test('an ephemeral spec chains phases that consume each other', () {
      // zuraffa_codegen#1249: each phase consumes the previous one's output.
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'ScanBarcode',
          spec: const {
            'durable': false,
            'intentType': 'ScanBarcodeIntent',
            'outputType': 'ScanResult',
            'phases': [
              {
                'name': 'scan',
                'inputType': 'ScanBarcodeIntent',
                'outputType': 'Barcode',
                'serviceField': '_scannerPort',
                'executeMethod': 'scan',
              },
              {
                'name': 'persist',
                'inputType': 'Barcode',
                'outputType': 'ScanResult',
                'serviceField': '_scanStoreRepository',
                'executeMethod': 'save',
              },
            ],
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.phases, hasLength(2));
    });

    test('an ephemeral spec refuses a phase that breaks the chain', () {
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
            allOf(contains('second'), contains('inputType')),
          ),
        ),
      );
    });

    test('parses the bodyExtension extension point', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'VerifyReceipt',
          spec: const {
            'intentType': 'VerifyReceiptIntent',
            'outputType': 'ReceiptVerdict',
            'bodyExtension': true,
          },
        ),
      ) as UseCasePlugin;
      expect(plugin.usecases.single.bodyExtension, isTrue);
    });

    test('rejects a non-boolean bodyExtension', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'VerifyReceipt',
            spec: const {'bodyExtension': 'yes'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('parses the shell surface', () {
      // zuraffa_codegen#1326: the consumer's public surface is declarative.
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'VerifyReceipt',
          spec: const {
            'intentType': 'VerifyReceiptIntent',
            'outputType': 'VerifiedReceipt',
            'kind': 'plain',
            'bodyExtension': true,
            'shell': {
              'imports': ['dart:async'],
              'parts': ['verify_receipt.zorphy.dart'],
              'typeImports': {'ZfaWalJournal': 'package:zuraffa/zuraffa.dart'},
              'fields': [
                {
                  'name': 'journal',
                  'type': 'ZfaWalJournal',
                  'parameter': 'requiredNamed',
                },
                {
                  'name': 'backpressureCapacity',
                  'type': 'int',
                  'static': true,
                  'const': true,
                  'value': '4',
                },
              ],
              'entry': {
                'name': 'call',
                'returnType': 'Future<Result<VerifiedReceipt, AppFailure>>',
                'parameters': [
                  {
                    'name': 'receiptId',
                    'type': 'String',
                    'named': true,
                    'required': true,
                  },
                  {'name': 'context', 'type': 'ZfaContext'},
                ],
              },
            },
          },
        ),
      ) as UseCasePlugin;
      final shell = plugin.usecases.single.shell!;
      expect(shell.imports, ['dart:async']);
      expect(shell.parts, ['verify_receipt.zorphy.dart']);
      expect(shell.typeImports, {
        'ZfaWalJournal': 'package:zuraffa/zuraffa.dart',
      });
      expect(shell.fields.first.parameter, UseCaseFieldParameter.requiredNamed);
      expect(shell.fields.last.isStatic, isTrue);
      expect(shell.fields.last.isConst, isTrue);
      expect(shell.fields.last.initializer, '4');
      expect(shell.entry!.name, 'call');
      expect(shell.entry!.parameters.first.required, isTrue);
      expect(shell.entry!.parameters.last.named, isFalse);
    });

    test('parses the background and plain kinds', () {
      for (final kind in ['background', 'plain']) {
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'RecordScanTelemetry',
            spec: {'kind': kind},
          ),
        ) as UseCasePlugin;
        expect(plugin.usecases.single.kind.name, kind);
      }
    });

    test('rejects a shell that is not an object', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'VerifyReceipt',
            spec: const {'shell': 'wide'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an unknown shell field parameter', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'usecase',
            target: 'VerifyReceipt',
            spec: const {
              'shell': {
                'fields': [
                  {'name': 'x', 'type': 'int', 'parameter': 'sometimes'},
                ],
              },
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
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
              'kind': 'watch',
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

    test('parses @ZorphyMock hints from the make spec (issue #616)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Profile',
          spec: const {
            'fields': {
              'id': 'String',
              'email': 'String',
              'tags': 'List<String>',
            },
            'mocks': {
              'email': 'email',
              'tags': {
                'example': ['seed-a'],
              },
            },
          },
        ),
      ) as EntityPlugin;
      final seeds = plugin.entities.single.mockSeeds;
      expect(seeds['email']!.preset, 'email');
      expect(seeds['tags']!.hasExample, isTrue);
      expect(seeds['tags']!.example, ['seed-a']);
      expect(seeds.containsKey('id'), isFalse);
    });

    test('keeps an explicit null example distinct from an absent one '
        '(issue #616)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Profile',
          spec: const {
            'fields': {'id': 'String', 'nickname': 'String?'},
            'mocks': {
              'nickname': {'example': null},
            },
          },
        ),
      ) as EntityPlugin;
      final seed = plugin.entities.single.mockSeeds['nickname']!;
      expect(seed.hasExample, isTrue);
      expect(seed.example, isNull);
    });

    test('rejects a mock for a field the archetype does not declare '
        '(issue #616)', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'entity',
            target: 'Profile',
            spec: const {
              'fields': {'id': 'String'},
              'mocks': {'missing': 'email'},
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('"missing"'),
          ),
        ),
      );
    });

    test('rejects a malformed mocks payload (issue #616)', () {
      for (final mocks in const <Object>[
        'oops',
        {'id': 2},
        {'id': <String, Object?>{}},
        {
          'id': {'preset': ''},
        },
        {
          'id': {
            'preset': 'email',
            'exmaple': [1],
          },
        },
      ]) {
        expect(
          () => pluginFromStep(
            MakeStep(
              plugin: 'entity',
              target: 'Profile',
              spec: {
                'fields': {'id': 'String'},
                'mocks': mocks,
              },
            ),
          ),
          throwsA(isA<CliUsageException>()),
          reason: 'mocks: $mocks',
        );
      }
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

    test('parses declared intent names from the make spec (issue #633)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'AgentSessionIntent',
          spec: const {
            'archetype': 'intent',
            'intentName': 'agentSession',
            'hierarchy': [
              {
                'name': 'SessionStarted',
                'implements': 'AgentSessionIntent',
                'intentName': 'sessionStarted',
                'intents': [
                  {'name': 'Focus', 'intentName': 'sessionFocus'},
                ],
              },
            ],
          },
        ),
      ) as EntityPlugin;
      expect(plugin.entities.first.intentName, 'agentSession');
      expect(plugin.entities[1].intentName, 'sessionStarted');
      expect(plugin.entities[1].intents.single.intentName, 'sessionFocus');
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

    test('an intents path that is not a string is refused', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'Product',
            spec: const {'intentsPath': 42},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('passes a controller step intentsPath through to the feature', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'controller',
          target: 'Product',
          spec: const {
            'intentsPath': 'lib/src/domain/intents/product_intents.dart',
          },
        ),
      ) as ControllerPlugin;

      expect(
        plugin.feature!.intentsPath,
        'lib/src/domain/intents/product_intents.dart',
      );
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
      expect(spec['fields'], isA<Map<String, Object?>>());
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
      expect(spec['identityFields'], isA<List<Object?>>());
      expect(spec['phases'], isA<List<Object?>>());
    });

    test('defers to defaultSpecFor for a non-usecase plugin', () {
      final spec = synthesizedSpecFor(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(spec['fields'], isA<Map<String, Object?>>());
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

  // Issue #606: `zfa catalog` lists every plugin the registry knows, but the
  // `make` dispatch refused most of them. The catalog and the dispatch are two
  // surfaces over one plugin set, so every catalogued plugin must resolve, and
  // every resolved plugin must either plan work or declare why it emits
  // nothing (the runner's Gate 1 contract).
  group('catalog and make dispatch agree (issue #606)', () {
    test('every catalogued plugin resolves through pluginFromStep', () {
      for (final plugin in zfaDefaultRegistry().plugins) {
        expect(
          () => pluginFromStep(_minimalStep(plugin.id)),
          returnsNormally,
          reason:
              'zfa catalog lists "${plugin.id}" but zfa make refuses it with '
              '"not wired"',
        );
      }
    });

    test('every catalogued plugin plans work or declares why not', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      // The usecase emitter resolves its spec types through the analyzer, so
      // the project it plans against must declare the types a default step
      // names (UpdateProduct, Product, ProductRepository) plus the backend
      // types the datasource/provider emitters emit references to.
      seedConsumerPackage(
        temp,
        types: [
          'UpdateProduct',
          'Product',
          'ProductRepository',
          'RemoteBackend',
          'DefaultBackend',
        ],
      );
      final context = GenerationContext.create(root: temp.path);
      for (final entry in zfaDefaultRegistry().plugins) {
        final plugin = pluginFromStep(_minimalStep(entry.id), root: temp.path);
        final plan = await plugin.plan(context);
        expect(
          plan.operations.isNotEmpty || plan.allowEmptyReason != null,
          isTrue,
          reason:
              '"${entry.id}" is catalogued and resolves, but plans nothing '
              '(the runner would fail it with EmptyPlanException)',
        );
      }
    });

    test('builds a service plugin from a service step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'service',
          target: 'Payment',
          spec: const {
            'methods': [
              {
                'name': 'charge',
                'inputs': {'amount': 'int'},
                'outputType': 'Receipt',
                'kind': 'stream',
              },
            ],
          },
        ),
      ) as ServicePlugin;
      final service = plugin.services.single;
      expect(service.capability, 'Payment');
      expect(service.methods.single.name, 'charge');
      expect(service.methods.single.inputs.single.name, 'amount');
      expect(service.methods.single.inputs.single.type, 'int');
      expect(service.methods.single.outputType, 'Receipt');
      expect(service.methods.single.kind, ServiceReturnKind.stream);
    });

    test('builds a provider plugin from a provider step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'provider',
          target: 'Payment',
          spec: const {'driver': 'Stripe'},
        ),
      ) as ProviderPlugin;
      expect(plugin.providers.single.driver, 'Stripe');
      expect(plugin.providers.single.capability, 'Payment');
      expect(plugin.providers.single.methods, isEmpty);
    });

    test('builds a datasource plugin from a datasource step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'datasource',
          target: 'Product',
          spec: const {'mechanism': 'Local'},
        ),
      ) as DataSourcePlugin;
      expect(plugin.dataSources.single.entityType, 'Product');
      expect(plugin.dataSources.single.mechanism, 'Local');
    });

    test('builds every entity-shaped plugin from one entity step', () {
      final mock = pluginFromStep(
        MakeStep(
          plugin: 'mock',
          target: 'Product',
          spec: const {
            'fields': {'id': 'String', 'sku': 'String'},
            'principalKey': 'sku',
            'capabilities': ['Camera'],
          },
        ),
      ) as MockPlugin;
      expect(mock.entities.single.name, 'Product');
      expect(mock.entities.single.principalKey, 'sku');
      expect(mock.entities.single.fields.map((field) => field.name), [
        'id',
        'sku',
      ]);
      expect(mock.capabilities, ['Camera']);

      for (final id in ['cache', 'sync', 'sqlite', 'strategy']) {
        final plugin = pluginFromStep(MakeStep(plugin: id, target: 'Product'));
        final entities = switch (plugin) {
          CachePlugin() => plugin.entities,
          SyncPlugin() => plugin.entities,
          SqlitePlugin() => plugin.entities,
          StrategyPlugin() => plugin.entities,
          _ => throw StateError('unexpected plugin for $id'),
        };
        expect(entities.single.name, 'Product', reason: id);
      }
    });

    test('an entity-shaped step defaults to the id/String descriptor', () {
      final cache = pluginFromStep(
        MakeStep(plugin: 'cache', target: 'Product'),
      ) as CachePlugin;
      final entity = cache.entities.single;
      expect(entity.principalKey, 'id');
      expect(entity.fields.single.name, 'id');
      expect(entity.fields.single.valueType, 'String');
    });

    test('builds an i18n plugin from an i18n step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'i18n',
          target: 'Messages',
          spec: const {
            'defaultLocale': 'tr',
            'messages': [
              {'key': 'greeting', 'value': 'Merhaba'},
            ],
          },
        ),
      ) as I18nPlugin;
      expect(plugin.spec.className, 'Messages');
      expect(plugin.spec.defaultLocale, 'tr');
      expect(plugin.spec.messages.single.key, 'greeting');
      expect(plugin.spec.messages.single.value, 'Merhaba');
    });

    test('builds a skeleton plugin from a skeleton step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'skeleton',
          target: 'Feature',
          spec: const {
            'bones': ['lib', 'test'],
          },
        ),
      ) as SkeletonPlugin;
      expect(plugin.skeleton.name, 'Feature');
      expect(plugin.skeleton.bones, ['lib', 'test']);
    });

    test('a module step plans the module facade', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'module',
          target: 'Catalog',
          spec: const {
            'features': ['product'],
          },
        ),
      ) as ModulePlugin;
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      expect(
        plan.operations.single.path,
        'lib/src/modules/catalog_module.dart',
      );
      expect(plan.operations.single.content, contains('CatalogModule'));
    });

    test('a controller step plans the controller for its feature', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'controller',
          target: 'Product',
          spec: const {
            'intents': [
              {
                'name': 'LoadProduct',
                'usecase': 'LoadProductUseCase',
                'resultType': 'Product',
                'slice': 'activeSlice',
              },
            ],
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final operation = plan.operations.single;
      expect(
        operation.path,
        'lib/src/features/product/product_controller.zfa.dart',
      );
      expect(operation.content, contains('final class ProductController'));
      expect(operation.content, contains('LoadProductUseCase'));
      expect(
        operation.content,
        contains("import 'product_ui_state.zfa.dart';"),
      );
      expect(
        operation.content,
        contains("import '../../domain/usecases/load_product_use_case.dart';"),
      );
      expect(
        operation.content,
        contains("import '../../domain/entities/product/product.dart';"),
      );
    });

    test('a controller step imports the use-case path each intent declares', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'controller',
          target: 'AgentSessionDocument',
          spec: const {
            'feature': 'agent',
            'outputRoot': 'lib/src/presentation',
            'intents': [
              {
                'name': 'PromptAgent',
                'usecase': 'PromptAgentUseCase',
                'resultType': 'AgentSessionDocument',
                'slice': 'activeSlice',
                'usecasePath':
                    'lib/src/domain/usecases/agent/prompt_agent_use_case.dart',
              },
            ],
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      expect(
        plan.operations.single.content,
        contains(
          "import '../../domain/usecases/agent/prompt_agent_use_case.dart';",
        ),
      );
    });

    test(
      'normalizes a Windows-separated usecaseRoot to a POSIX import',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_wire_');
        addTearDown(() => temp.deleteSync(recursive: true));
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'AgentSessionDocument',
            spec: const {
              'feature': 'agent',
              'usecaseRoot': r'lib\src\domain\usecases\agent',
              'intents': [
                {
                  'name': 'PromptAgent',
                  'usecase': 'PromptAgentUseCase',
                  'resultType': 'AgentSessionDocument',
                  'slice': 'activeSlice',
                },
              ],
            },
          ),
        );
        final plan = await plugin.plan(
          GenerationContext.create(root: temp.path),
        );
        expect(
          plan.operations.single.content,
          contains(
            "import '../../domain/usecases/agent/prompt_agent_use_case.dart';",
          ),
        );
      },
    );

    test(
      'a controller step derives use-case imports from usecaseRoot',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_wire_');
        addTearDown(() => temp.deleteSync(recursive: true));
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'AgentSessionDocument',
            spec: const {
              'feature': 'agent',
              'usecaseRoot': 'lib/src/domain/usecases/agent',
              'intents': [
                {
                  'name': 'PromptAgent',
                  'usecase': 'PromptAgentUseCase',
                  'resultType': 'AgentSessionDocument',
                  'slice': 'activeSlice',
                },
              ],
            },
          ),
        );
        final plan = await plugin.plan(
          GenerationContext.create(root: temp.path),
        );
        expect(
          plan.operations.single.content,
          contains(
            "import '../../domain/usecases/agent/prompt_agent_use_case.dart';",
          ),
        );
      },
    );

    test('refuses two intents that settle one slice with different types', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'AgentSessionDocument',
            spec: const {
              'intents': [
                {
                  'name': 'PromptAgent',
                  'resultType': 'AgentSessionDocument',
                  'slice': 'activeSlice',
                },
                {
                  'name': 'ApproveTool',
                  'resultType': 'bool',
                  'slice': 'activeSlice',
                },
              ],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('refuses a usecasePath that is not a safe relative Dart file', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'AgentSessionDocument',
            spec: const {
              'intents': [
                {'name': 'PromptAgent', 'usecasePath': '../outside.dart'},
              ],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'AgentSessionDocument',
            spec: const {
              'intents': [
                {
                  'name': 'PromptAgent',
                  'usecasePath':
                      'lib/src/domain/usecases/prompt_agent.dart.txt',
                },
              ],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('a state step declares the slices its intents settle', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'state',
          target: 'AgentSessionDocument',
          spec: const {
            'feature': 'agent',
            'intents': [
              {
                'name': 'ApproveTool',
                'usecase': 'ApproveToolUseCase',
                'resultType': 'bool',
                'slice': 'approveSlice',
              },
            ],
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final uiState = plan.operations.singleWhere(
        (operation) => operation.path.endsWith('agent_ui_state.zfa.dart'),
      );
      expect(uiState.content, contains('AsyncSlice<bool> get approveSlice'));
    });

    test('a view step plans the view for its feature', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'view',
          target: 'Product',
          spec: const {
            'intents': [
              {
                'name': 'LoadProduct',
                'usecase': 'LoadProductUseCase',
                'resultType': 'Product',
                'slice': 'activeSlice',
              },
            ],
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final operation = plan.operations.single;
      expect(operation.path, 'lib/src/features/product/product_view.zfa.dart');
      expect(operation.content, contains('class ProductView'));
      expect(operation.content, contains('get activeSlice'));
    });

    test('a presenter step plans the presenter for its feature', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'presenter',
          target: 'Product',
          spec: const {
            'intents': [
              {
                'name': 'LoadProduct',
                'usecase': 'LoadProductUseCase',
                'resultType': 'Product',
                'slice': 'activeSlice',
              },
            ],
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final operation = plan.operations.single;
      expect(
        operation.path,
        'lib/src/features/product/product_presenter.zfa.dart',
      );
      expect(operation.content, contains('class ProductPresenter'));
      expect(
        operation.content,
        contains("import 'product_controller.zfa.dart';"),
      );
    });

    test('a controller step honors a configurable output root', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'controller',
          target: 'Agent',
          spec: const {'outputRoot': 'lib/src/presentation'},
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      expect(
        plan.operations.single.path,
        'lib/src/presentation/agent/agent_controller.zfa.dart',
      );
    });

    test('an output root that escapes the package is refused', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'view',
            target: 'Agent',
            spec: const {'outputRoot': '../outside'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('an output root that is not a string is refused', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'view',
            target: 'Agent',
            spec: const {'outputRoot': 5},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('an output root with a backslash segment is refused', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'view',
            target: 'Agent',
            spec: const {'outputRoot': r'lib\..\outside'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test(
      'a dynamic_ui step plans the screen JSON and codec registry',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_wire_');
        addTearDown(() => temp.deleteSync(recursive: true));
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'dynamic_ui',
            target: 'AgentWorkspace',
            spec: const {
              'screenId': 'agent.workspace',
              'title': 'Agent Workspace',
              'outputRoot': 'lib/src/presentation',
              'root': {
                'nodeType': 'zfa_column_node',
                'key': 'workspace',
                'children': [
                  {
                    'nodeType': 'zfa_text_node',
                    'key': 'prompt',
                    'text': 'Ask the agent',
                  },
                ],
              },
            },
          ),
        );
        final plan = await plugin.plan(
          GenerationContext.create(root: temp.path),
        );
        expect(plan.operations.map((o) => o.path), [
          'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
          'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        ]);
        final json = plan.operations.first.content;
        expect(json, contains('"screenId": "agent.workspace"'));
        expect(json, contains('"contractId": "agent.workspace.workspace"'));
        expect(
          json,
          contains('"contractId": "agent.workspace.workspace.prompt"'),
        );
        final registry = plan.operations.last.content;
        expect(registry, contains('final class AgentWorkspaceUiCodecRegistry'));
        expect(
          registry,
          contains("r'agent.workspace.workspace': r'zfa_column_node'"),
        );
        expect(
          registry,
          contains("r'agent.workspace.workspace.prompt': r'zfa_text_node'"),
        );
      },
    );

    test('a dynamic_ui step refuses a duplicated contractId', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'dynamic_ui',
            target: 'AgentWorkspace',
            spec: const {
              'root': {
                'nodeType': 'zfa_column_node',
                'contractId': 'agent.same',
                'children': [
                  {'nodeType': 'zfa_text_node', 'contractId': 'agent.same'},
                ],
              },
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test(
      'a dynamic_ui step refuses a registry class that is no identifier',
      () {
        expect(
          () => pluginFromStep(
            MakeStep(
              plugin: 'dynamic_ui',
              target: 'AgentWorkspace',
              spec: const {
                'registryClassName': '123 Bad',
                'root': {'nodeType': 'zfa_column_node'},
              },
            ),
          ),
          throwsA(isA<CliUsageException>()),
        );
      },
    );

    test('a test step plans the generated presentation test', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'test',
          target: 'AgentWorkspace',
          spec: const {
            'screenPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            'registryClass': 'AgentWorkspaceUiCodecRegistry',
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final operation = plan.operations.single;
      expect(
        operation.path,
        'test/presentation/dynamic_ui/agent_workspace_ui_test.dart',
      );
      expect(operation.content, contains('AgentWorkspaceUiCodecRegistry'));
      expect(
        operation.content,
        contains(
          "import '../../../lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart';",
        ),
      );
    });

    test('a test step carries the visual verification options', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'test',
          target: 'AgentWorkspace',
          spec: const {
            'screenPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            'visual': true,
            'largeTextScale': 3,
            'frameBudget': 4,
            'goldenDirectory': 'test/visual_baselines',
            'registryImport': '../../../lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final content = plan.operations.single.content;
      expect(
        content,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(content, contains('SocketZfaLink<Object>'));
      expect(content, contains('renders at 3.0x text scale'));
      expect(content, contains('settles within 4 frames'));
      expect(
        content,
        contains(
          "import '../../../lib/src/presentation/dynamic_ui/"
          "agent_workspace_ui_codec_registry.dart';",
        ),
      );
      expect(
        content,
        contains("File('test/visual_baselines/agent_workspace_ui_test.png')"),
      );
    });

    test('a test step accepts a numeric frame budget and text scale', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'test',
          target: 'AgentWorkspace',
          spec: const {
            'screenPath':
                'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
            'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
            'visual': true,
            'largeTextScale': 2.5,
            'frameBudget': 4,
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      final content = plan.operations.single.content;
      expect(content, contains('renders at 2.5x text scale'));
      expect(content, contains('settles within 4 frames'));
    });

    test('a test step refuses a non-positive frame budget or text scale', () {
      for (final key in ['frameBudget', 'largeTextScale']) {
        for (final value in <Object>[0, -1, 0.0]) {
          expect(
            () => pluginFromStep(
              MakeStep(
                plugin: 'test',
                target: 'AgentWorkspace',
                spec: {
                  'screenPath': 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
                  'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
                  'visual': true,
                  key: value,
                },
              ),
            ),
            throwsA(isA<CliUsageException>()),
            reason: '$key: $value must fail the step',
          );
        }
      }
    });

    test('a test step refuses a non-numeric frame budget or text scale', () {
      for (final key in ['frameBudget', 'largeTextScale']) {
        for (final value in <Object>['4', true]) {
          expect(
            () => pluginFromStep(
              MakeStep(
                plugin: 'test',
                target: 'AgentWorkspace',
                spec: {
                  'screenPath': 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
                  'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
                  'visual': true,
                  key: value,
                },
              ),
            ),
            throwsA(isA<CliUsageException>()),
            reason: '$key: $value must fail the step',
          );
        }
      }
    });

    test('a route step plans the typed route surface', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'route',
          target: 'PoolTask',
          spec: const {
            'path': '/tasks/:id',
            'pathParameters': {'id': 'String'},
            'guards': ['AuthGuard'],
            'guardImports': {
              'AuthGuard': 'package:pool_task/guards/auth_guard.dart',
            },
          },
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      expect(plan.operations.map((operation) => operation.path), [
        'lib/src/routes/pool_task/pool_task_route_params.zfa.dart',
        'lib/src/routes/pool_task/pool_task_route.zfa.dart',
        'lib/src/routes/pool_task/pool_task_route_args.zfa.dart',
      ]);
      expect(
        plan.operations[1].content,
        contains('final class PoolTaskViewRoute'),
      );
      expect(plan.operations[1].content, contains('AuthGuard'));
      expect(
        plan.operations[1].content,
        contains("import 'package:pool_task/guards/auth_guard.dart';"),
      );
    });

    test('a route guard without its import is a usage error', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'route',
            target: 'PoolTask',
            spec: const {
              'guards': ['AuthGuard'],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            allOf(contains('AuthGuard'), contains('guardImports')),
          ),
        ),
      );
    });

    test(
      'an intent without a slice defaults to the UiState active slice',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_wire_');
        addTearDown(() => temp.deleteSync(recursive: true));
        final plugin = pluginFromStep(
          MakeStep(
            plugin: 'view',
            target: 'Product',
            spec: const {
              'intents': [
                {'name': 'LoadProduct'},
              ],
            },
          ),
        );
        final plan = await plugin.plan(
          GenerationContext.create(root: temp.path),
        );
        final content = plan.operations.single.content;
        // `activeSlice` is a member of the emitted UiState; `<intent>Slice`
        // would be a `copyWith` member it does not declare.
        expect(content, contains('get activeSlice'));
        expect(content, isNot(contains('loadProductSlice')));
      },
    );

    test('a feature override that escapes the package is a usage error', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'view',
            target: 'Product',
            spec: const {'feature': '../../..'},
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('safe path segment'),
          ),
        ),
      );
    });

    test('an intent name that is not an identifier is a usage error', () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'controller',
            target: 'Product',
            spec: const {
              'intents': [
                {'name': 'Load; drop table'},
              ],
            },
          ),
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('not a Dart identifier'),
          ),
        ),
      );
    });

    test('a state step honours the feature override', () async {
      final temp = Directory.systemTemp.createTempSync('zfa_wire_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'state',
          target: 'Product',
          spec: const {'feature': 'catalog'},
        ),
      );
      final plan = await plugin.plan(GenerationContext.create(root: temp.path));
      expect(plan.operations.map((operation) => operation.path), [
        'lib/src/features/catalog/catalog_domain_state.zfa.dart',
        'lib/src/features/catalog/catalog_ui_state.zfa.dart',
      ]);
    });

    test('an entity-shaped step without a target is a usage error', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'mock')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });
  });
}

/// The least-parameterised step each catalogued plugin can plan.
///
/// Every plugin gets the same `Product` target; only `agent_tools` needs a
/// payload, because a tool pack with no tool is its own declared misuse.
MakeStep _minimalStep(String id) => switch (id) {
  'browser_rpc' => const MakeStep(
    plugin: 'browser_rpc',
    target: 'BrowserRpc',
    spec: {
      'methods': [
        {
          'name': 'browser_navigate',
          'description': 'Navigate the active tab.',
          'arguments': [
            {'name': 'url', 'type': 'String'},
          ],
        },
      ],
    },
  ),
  'agent_tools' => const MakeStep(
    plugin: 'agent_tools',
    target: 'BrowserToolPack',
    spec: {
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
  'dynamic_ui' => const MakeStep(
    plugin: 'dynamic_ui',
    target: 'AgentWorkspace',
    spec: {
      'screenId': 'agent.workspace',
      'root': {
        'nodeType': 'zfa_column_node',
        'children': [
          {'nodeType': 'zfa_text_node'},
        ],
      },
    },
  ),
  'test' => const MakeStep(
    plugin: 'test',
    target: 'AgentWorkspace',
    spec: {
      'screenPath':
          'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
      'registryPath': 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    },
  ),
  // A DDA step scans the whole source tree and refuses a target/spec, so its
  // minimal step is untargeted; a targeted one would be refused by the wiring
  // and break the catalog/dispatch agreement test for the newly catalogued
  // dda.durable plugin (issue #2203).
  'dda.durable' => const MakeStep(plugin: 'dda.durable'),
  _ => MakeStep(plugin: id, target: 'Product'),
};
