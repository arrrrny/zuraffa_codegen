import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

/// The three durable-runtime tools of the `zuraffa_catalog` MCP server
/// (action plan 24/29, #79): `zfa_generate_usecase`,
/// `zfa_generate_bootstrap` and `zfa_proof_check`.
///
/// They are additive: the server still advertises `zuraffa_catalog` and the
/// X-Ray tools, and every tool answers an `isError` result — never a thrown
/// error — for a violation, so an agent reads the finding instead of losing
/// the connection.
void main() {
  late Directory sandbox;
  late ZfaMcpServer server;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('zfa_mcp_durable_');
    server = ZfaMcpServer(workingDirectory: sandbox);
  });

  tearDown(() async {
    if (await sandbox.exists()) {
      await sandbox.delete(recursive: true);
    }
  });

  Future<Map<String, Object?>> callTool(
    Object? id,
    String name,
    Map<String, Object?> arguments,
  ) async {
    final response = (await server.handle({
      'jsonrpc': '2.0',
      'id': id,
      'method': 'tools/call',
      'params': <String, Object?>{'name': name, 'arguments': arguments},
    }))!;
    return response['result'] as Map<String, Object?>;
  }

  Map<String, Object?> structured(Map<String, Object?> result) =>
      result['structuredContent'] as Map<String, Object?>;

  group('tools/list', () {
    test(
      'advertises the three durable tools beside the existing ones',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'tools/list',
          'params': <String, Object?>{},
        }))!;

        final tools = ((response['result'] as Map)['tools'] as List)
            .cast<Map<String, Object?>>();
        final names = tools.map((tool) => tool['name'] as String).toList();

        expect(names, [
          'zuraffa_catalog',
          'zuraffa_make',
          'xray_query_store',
          'xray_dispatch_intent',
          'zfa_generate_usecase',
          'zfa_generate_bootstrap',
          'zfa_proof_check',
          'zfa_make',
          'zfa_build',
          'zfa_skin_vocabulary',
          'zfa_entity_create',
          'zfa_service_create',
          'zfa_provider_create',
          'zfa_proof_verify',
          'zfa_mutation_gate',
          'xray_tree',
          'xray_diff',
        ]);
      },
    );

    test(
      'every durable tool carries a description and an object schema',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 2,
          'method': 'tools/list',
          'params': <String, Object?>{},
        }))!;

        final tools = ((response['result'] as Map)['tools'] as List)
            .cast<Map<String, Object?>>();
        final byName = <String, Map<String, Object?>>{
          for (final tool in tools) tool['name']! as String: tool,
        };

        for (final name in const [
          'zfa_generate_usecase',
          'zfa_generate_bootstrap',
          'zfa_proof_check',
        ]) {
          final tool = byName[name]!;
          final description = tool['description']! as String;
          expect(description, isNotEmpty, reason: '$name needs a description');
          final schema = tool['inputSchema']! as Map<String, Object?>;
          expect(schema['type'], 'object', reason: '$name schema type');
          expect(
            schema['properties'],
            isA<Map<String, Object?>>(),
            reason: '$name schema properties',
          );
        }

        final useCaseSchema =
            byName['zfa_generate_usecase']!['inputSchema']!
                as Map<String, Object?>;
        expect(useCaseSchema['required'], ['name', 'inputType', 'outputType']);
      },
    );
  });

  group('zfa_generate_usecase', () {
    test('emits a standard use case as syntactically valid Dart', () async {
      final result = await callTool(10, 'zfa_generate_usecase', {
        'name': 'FetchOrder',
        'inputType': 'FetchOrderInput',
        'outputType': 'Order',
        'isDurable': false,
        'imports': <String>['../entities/order.dart'],
        'dependencies': <Object?>[
          <String, Object?>{
            'type': 'OrderRepository',
            'name': 'orderRepository',
          },
        ],
        'executeExpression': 'orderRepository.findById(input.orderId, context)',
      });

      expect(result['isError'], isFalse);
      final content = structured(result);
      expect(content['className'], 'FetchOrderUseCase');
      expect(content['isDurable'], isFalse);

      final code = content['code']! as String;
      expect(
        code,
        contains(
          'final class FetchOrderUseCase extends ZfaUseCase<FetchOrderInput, Order>',
        ),
      );
      expect(
        parseString(content: code, throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });

    test(
      'emits a durable use case with its registry helper and writes outputPath',
      () async {
        final result = await callTool(11, 'zfa_generate_usecase', {
          'name': 'OrderCheckout',
          'inputType': 'OrderCheckoutInput',
          'outputType': 'OrderReceipt',
          'isDurable': true,
          'taskVersion': 2,
          'imports': <String>['../entities/order.dart'],
          'identityFields': <String>['tenantId', 'orderId'],
          'dependencies': <Object?>[
            <String, Object?>{
              'type': 'InventoryService',
              'name': 'inventoryService',
            },
          ],
          'phases': <Object?>[
            <String, Object?>{
              'name': 'reserveInventory',
              'inputType': 'OrderCheckoutInput',
              'outputType': 'OrderReceipt',
              'executeExpression':
                  'inventoryService.reserve(phaseInput, runtime.context)',
            },
          ],
          'outputPath': 'lib/domain/usecases/order_checkout_usecase.g.dart',
        });

        expect(result['isError'], isFalse);
        final content = structured(result);
        expect(content['className'], 'OrderCheckoutUseCase');
        expect(content['isDurable'], isTrue);
        expect(content['taskName'], 'OrderCheckout');
        expect(content['taskVersion'], 2);
        expect(
          content['registryHelperName'],
          'registerOrderCheckoutDurableTask',
        );

        final writtenPath = content['writtenPath']! as String;
        expect(await File(writtenPath).exists(), isTrue);
        // writtenPath is the server's canonical (symlink-resolved) answer by
        // design, and on macOS /var is a symlink to /private/var: compare the
        // two paths after resolution so the assertion is about the location,
        // not the spelling of the temp root.
        expect(
          File(writtenPath).resolveSymbolicLinksSync(),
          File(
            p.join(
              sandbox.path,
              'lib/domain/usecases/order_checkout_usecase.g.dart',
            ),
          ).resolveSymbolicLinksSync(),
        );

        final code = content['code']! as String;
        expect(code, contains('registerOrderCheckoutDurableTask'));
        expect(
          code,
          contains("'orderId': _zfaIdentityWireValue(input.orderId)"),
        );
        expect(
          code,
          contains("'tenantId': _zfaIdentityWireValue(input.tenantId)"),
        );
        expect(
          parseString(content: code, throwIfDiagnostics: false).errors,
          isEmpty,
        );
      },
    );

    test(
      'answers ZFA009 as isError when a durable identity is missing',
      () async {
        final result = await callTool(12, 'zfa_generate_usecase', {
          'name': 'SettleInvoice',
          'inputType': 'SettleInvoiceInput',
          'outputType': 'InvoiceReceipt',
          'isDurable': true,
          'phases': <Object?>[
            <String, Object?>{
              'name': 'settle',
              'inputType': 'SettleInvoiceInput',
              'outputType': 'InvoiceReceipt',
              'executeExpression':
                  'gateway.settle(phaseInput, runtime.context)',
            },
          ],
        });

        expect(result['isError'], isTrue);
        final content = structured(result);
        expect(content['code'], 'ZFA009');
        expect(content['fixHint'].toString(), contains('--> fix:'));
        expect(content['diagnostics'], isA<List<Object?>>());
      },
    );

    test(
      'answers ZFA009 as isError when the identity reads the wall clock',
      () async {
        final result = await callTool(13, 'zfa_generate_usecase', {
          'name': 'SettleInvoice',
          'inputType': 'SettleInvoiceInput',
          'outputType': 'InvoiceReceipt',
          'isDurable': true,
          'identityExpression': "<String, Object?>{'id': input.invoiceId, 'ts': DateTime.now().millisecondsSinceEpoch}",
          'phases': <Object?>[
            <String, Object?>{
              'name': 'settle',
              'inputType': 'SettleInvoiceInput',
              'outputType': 'InvoiceReceipt',
              'executeExpression':
                  'gateway.settle(phaseInput, runtime.context)',
            },
          ],
        });

        expect(result['isError'], isTrue);
        final content = structured(result);
        expect(content['code'], 'ZFA009');
        expect(content['message'].toString(), contains('deterministic'));
      },
    );

    test(
      'answers invalid_usecase_spec as isError when a dependency is *Impl',
      () async {
        final result = await callTool(14, 'zfa_generate_usecase', {
          'name': 'FetchOrder',
          'inputType': 'FetchOrderInput',
          'outputType': 'Order',
          'isDurable': false,
          'dependencies': <Object?>[
            <String, Object?>{
              'type': 'OrderRepositoryImpl',
              'name': 'orderRepository',
            },
          ],
          'executeExpression': 'orderRepository.find(input, context)',
        });

        expect(result['isError'], isTrue);
        final content = structured(result);
        expect(content['code'], 'invalid_usecase_spec');
        expect(content['message'].toString(), contains('Impl'));
      },
    );

    test('answers invalid_arguments as isError when name is missing', () async {
      final result = await callTool(15, 'zfa_generate_usecase', {
        'inputType': 'FetchOrderInput',
        'outputType': 'Order',
      });

      expect(result['isError'], isTrue);
      expect(structured(result)['code'], 'invalid_arguments');
    });
  });

  group('zfa_generate_bootstrap', () {
    test('emits an AppBootstrap per backend with durable task registration', () async {
      for (final backend in const <String>['sqlite', 'jsonl', 'in_memory']) {
        final result = await callTool(
          'boot-$backend',
          'zfa_generate_bootstrap',
          {
            'className': 'AppBootstrap',
            'backend': backend,
            'imports': <String>['usecases/order_checkout_usecase.g.dart'],
            'tasks': <Object?>[
              <String, Object?>{'taskName': 'OrderCheckout'},
            ],
          },
        );

        expect(result['isError'], isFalse, reason: 'backend $backend');
        final content = structured(result);
        expect(content['backend'], backend);
        expect(content['registeredTasks'], <String>['OrderCheckout']);

        final code = content['code']! as String;
        expect(
          code,
          contains(
            'registerOrderCheckoutDurableTask(registry, orderCheckoutUseCase);',
          ),
        );
        expect(
          parseString(content: code, throwIfDiagnostics: false).errors,
          isEmpty,
        );
      }
    });

    test(
      'embeds the storage backend class when embedStorage is true',
      () async {
        final result = await callTool('boot-embed', 'zfa_generate_bootstrap', {
          'backend': 'sqlite',
          'embedStorage': true,
          'outputPath': 'lib/bootstrap/app_bootstrap.g.dart',
        });

        expect(result['isError'], isFalse);
        final content = structured(result);
        final code = content['code']! as String;
        expect(code, contains('final class AppBootstrap'));
        expect(code, contains('final class SqliteDurableStorage'));
        expect(await File(content['writtenPath']! as String).exists(), isTrue);
        expect(
          parseString(content: code, throwIfDiagnostics: false).errors,
          isEmpty,
        );
      },
    );

    test(
      'rejects an *Impl className and an unsupported backend as isError',
      () async {
        final impl = await callTool('boot-impl', 'zfa_generate_bootstrap', {
          'className': 'AppBootstrapImpl',
        });
        expect(impl['isError'], isTrue);
        expect(structured(impl)['code'], 'invalid_bootstrap_spec');

        final badBackend = await callTool(
          'boot-bad-backend',
          'zfa_generate_bootstrap',
          {'backend': 'hive_ce'},
        );
        expect(badBackend['isError'], isTrue);
        expect(structured(badBackend)['code'], 'invalid_arguments');
      },
    );
  });

  group('zfa_proof_check', () {
    test('answers PASS on a clean project', () async {
      final result = await callTool(20, 'zfa_proof_check', {
        'projectPath': sandbox.path,
        'strict': true,
      });

      expect(result['isError'], isFalse);
      final content = structured(result);
      expect(content['status'], 'PASS');
      expect(content['passed'], isTrue);
      expect(content['diagnostics'], isEmpty);
    });

    test('reports boundary and ZFA009 diagnostics as isError', () async {
      File(p.join(sandbox.path, 'lib', 'leaky_service.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
final class LeakyService {
  Map<String, dynamic> toJson() => <String, dynamic>{};
}

final class OrderRepositoryImpl {}

ZfaTask<Object?, Object?> buildBadTask(Object? input) => ZfaTask<Object?, Object?>(
      name: 'Bad',
      version: 1,
      input: input,
      extractIdentity: (_) => <String, Object?>{'ts': DateTime.now()},
      phases: const <ZfaTaskPhase<Object?, Object?>>[],
    );
''');

      final result = await callTool(21, 'zfa_proof_check', {
        'projectPath': sandbox.path,
        'strict': true,
      });

      expect(result['isError'], isTrue);
      final content = structured(result);
      expect(content['status'], 'FAIL');
      expect(content['passed'], isFalse);

      final diagnostics = (content['diagnostics']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final codes = diagnostics.map((d) => d['code']! as String).toSet();
      expect(
        codes,
        containsAll(<String>['ZFA003', 'ZFA009', 'ZFA011', 'ZFA012']),
      );
      for (final diagnostic in diagnostics) {
        expect(diagnostic['filePath'], isA<String>());
        expect(diagnostic['line'], isA<int>());
        expect(diagnostic['column'], isA<int>());
        expect(diagnostic['message'], isA<String>());
        expect(diagnostic['fixHint'], isA<String>());
      }
    });

    test(
      'answers project_not_found as isError when projectPath is missing',
      () async {
        final result = await callTool(22, 'zfa_proof_check', {
          'projectPath': p.join(sandbox.path, 'missing_project'),
        });

        expect(result['isError'], isTrue);
        expect(structured(result)['code'], 'project_not_found');
      },
    );
  });

  group('outputPath confinement', () {
    Future<Map<String, Object?>> generate(
      String outputPath,
    ) => callTool(30, 'zfa_generate_usecase', {
      'name': 'FetchOrder',
      'inputType': 'FetchOrderInput',
      'outputType': 'Order',
      'imports': <String>['../entities/order.dart'],
      'dependencies': <Object?>[
        <String, Object?>{'type': 'OrderRepository', 'name': 'orderRepository'},
      ],
      'executeExpression': 'orderRepository.findById(input.orderId, context)',
      'outputPath': outputPath,
    });

    test(
      'refuses a relative outputPath that escapes the working directory',
      () async {
        final escaped = File(
          p.join(
            sandbox.parent.path,
            'escaped_${p.basename(sandbox.path)}.g.dart',
          ),
        );
        if (await escaped.exists()) await escaped.delete();
        final result = await generate('../${p.basename(escaped.path)}');

        expect(result['isError'], isTrue);
        expect(result['content'].toString(), contains('outside'));
        expect(await escaped.exists(), isFalse);
      },
    );

    test(
      'refuses an absolute outputPath outside the working directory',
      () async {
        final outside = File(
          p.join(
            sandbox.parent.path,
            'absolute_${p.basename(sandbox.path)}.g.dart',
          ),
        );
        if (await outside.exists()) await outside.delete();
        final result = await generate(outside.path);

        expect(result['isError'], isTrue);
        expect(await outside.exists(), isFalse);
      },
    );

    test('refuses an outputPath that escapes through a symlink', () async {
      final outside = await Directory.systemTemp.createTemp('zfa_mcp_outside_');
      addTearDown(() async {
        if (await outside.exists()) await outside.delete(recursive: true);
      });
      await Link(p.join(sandbox.path, 'escape')).create(outside.path);

      final result = await generate('escape/linked_use_case.g.dart');

      expect(result['isError'], isTrue);
      expect(
        await File(p.join(outside.path, 'linked_use_case.g.dart')).exists(),
        isFalse,
      );
    });

    test(
      'refuses an outputPath through more than 40 chained symlinks',
      () async {
        final outside = await Directory.systemTemp.createTemp(
          'zfa_mcp_outside_',
        );
        addTearDown(() async {
          if (await outside.exists()) await outside.delete(recursive: true);
        });
        // 41 chained links: the depth cap must refuse rather than return the
        // unresolved path and let the write follow the 41st link out.
        var target = outside.path;
        for (var index = 0; index < 41; index++) {
          final link = p.join(sandbox.path, 'chain_$index');
          await Link(link).create(target);
          target = link;
        }

        final result = await generate('chain_40/linked_use_case.g.dart');

        expect(result['isError'], isTrue);
        expect(result['content'].toString(), contains('chained symlinks'));
        expect(
          await File(p.join(outside.path, 'linked_use_case.g.dart')).exists(),
          isFalse,
        );
      },
    );

    test(
      'writes an in-bounds outputPath and answers its absolute path',
      () async {
        final result = await generate('lib/domain/usecases/fetch_order.g.dart');

        expect(result['isError'], isFalse);
        final writtenPath = structured(result)['writtenPath']! as String;
        expect(
          writtenPath,
          p.join(
            await sandbox.resolveSymbolicLinks(),
            'lib/domain/usecases/fetch_order.g.dart',
          ),
        );
        expect(await File(writtenPath).exists(), isTrue);
      },
    );
  });
}
