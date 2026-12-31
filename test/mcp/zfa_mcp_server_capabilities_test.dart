import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_bridge_handlers.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  group('ZfaMcpServer tools/list (#46)', () {
    test('initialize negotiates the protocol version', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': {'protocolVersion': kZfaMcpProtocolVersion},
      }))!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], kZfaMcpProtocolVersion);
      expect(
        (result['capabilities'] as Map<String, Object?>)['tools'],
        isA<Map<String, Object?>>(),
      );
    });

    test('a notification (no id) is not answered', () async {
      final server = ZfaMcpServer();

      final response = await server.handle({
        'jsonrpc': '2.0',
        'method': 'notifications/initialized',
      });

      expect(response, isNull);
    });

    test('tools/list advertises every v8 codegen and Xray tool', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/list',
        'params': <String, Object?>{},
      }))!;

      final names = ((response['result'] as Map)['tools'] as List)
          .cast<Map<String, Object?>>()
          .map((tool) => tool['name'])
          .toList();

      expect(
        names,
        containsAll(<String>[
          'zfa_entity_create',
          'zfa_service_create',
          'zfa_provider_create',
          'zfa_make',
          'zfa_build',
          'zfa_proof_verify',
          'zfa_mutation_gate',
          'zfa_skin_vocabulary',
          'xray_query_store',
          'xray_dispatch_intent',
          'xray_tree',
          'xray_diff',
        ]),
      );
    });

    test('every advertised tool carries an object input schema', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/list',
        'params': <String, Object?>{},
      }))!;

      final tools = ((response['result'] as Map)['tools'] as List)
          .cast<Map<String, Object?>>();
      for (final tool in tools) {
        final schema = tool['inputSchema'] as Map<String, Object?>;
        expect(schema['type'], 'object', reason: '${tool['name']} schema');
        expect(schema['properties'], isA<Map<String, Object?>>());
      }
    });

    test('an unknown method yields method-not-found', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'no/such/method',
        'params': <String, Object?>{},
      }))!;

      expect((response['error'] as Map)['code'], -32601);
    });

    test('an unknown tool name yields a tool error result', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {'name': 'no_such_tool', 'arguments': <String, Object?>{}},
      }))!;

      expect((response['result'] as Map)['isError'], true);
      final text =
          ((response['result'] as Map)['content'] as List).single as Map;
      expect(jsonDecode(text['text'] as String)['isError'], true);
    });

    test(
      'a capability that throws ArgumentError is an isError result',
      () async {
        final server = ZfaMcpServer(
          capabilities: [
            _ThrowingCapability(error: ArgumentError('bad argument')),
          ],
        );

        final result = await _call(server, 'boom', {});

        expect(result['isError'], true);
        expect(_text(result)['error'], contains('bad argument'));
      },
    );

    test(
      'a capability that throws FormatException is an isError result',
      () async {
        final server = ZfaMcpServer(
          capabilities: [
            _ThrowingCapability(error: const FormatException('bad format')),
          ],
        );

        final result = await _call(server, 'boom', {});

        expect(result['isError'], true);
        expect(_text(result)['error'], contains('invalid arguments'));
      },
    );
  });

  group('ZfaMcpServer transports (#46)', () {
    test('serve answers one request line and skips a blank line', () async {
      final controller = StreamController<List<int>>();
      addTearDown(controller.close);
      final chunks = <List<int>>[];
      controller.stream.listen(chunks.add);
      final sink = IOSink(controller);
      await serve(
        input: Stream.fromIterable([
          utf8.encode('\n'),
          utf8.encode(
            '{"jsonrpc":"2.0","id":9,"method":"tools/list","params":{}}\n',
          ),
        ]),
        output: sink,
      );
      await sink.close();

      final text = utf8.decode(chunks.expand((c) => c).toList());
      final lines = text.trim().split('\n');
      expect(lines, hasLength(1));
      final response = jsonDecode(lines.single) as Map<String, Object?>;
      expect(response['id'], 9);
      expect(response['result'], isA<Map<String, Object?>>());
    });

    test(
      'handleHttp returns JSON for a request and null for a notification',
      () async {
        final server = ZfaMcpServer();

        final answered = await handleHttp(
          server,
          '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}',
        );
        expect(answered, isNotNull);
        expect((jsonDecode(answered!) as Map)['id'], 1);

        final notification = await handleHttp(
          server,
          '{"jsonrpc":"2.0","method":"notifications/initialized"}',
        );
        expect(notification, isNull);
      },
    );

    test('serve closes the X-Ray connection when the session ends', () async {
      final connection = _FakeXrayVm(() => '{}');
      final controller = StreamController<List<int>>();
      addTearDown(controller.close);
      final sink = IOSink(controller);
      controller.stream.listen((_) {});

      await serve(
        input: Stream<List<int>>.empty(),
        output: sink,
        xray: XrayVmBridge(connection: connection),
      );
      await sink.close();

      expect(connection.closed, isTrue);
    });
  });

  group('ZfaMcpServer codegen tools (#46)', () {
    test('zfa_entity_create returns the planned entity files', () async {
      final server = ZfaMcpServer();

      final result = await _call(server, 'zfa_entity_create', {
        'name': 'Product',
        'principalKey': 'id',
        'fields': [
          {'name': 'id', 'valueType': 'String'},
        ],
      });

      expect(result['isError'], isNot(true));
      final decoded = _text(result);
      expect(decoded['capability'], 'entity');
      expect(decoded['contractId'], 'entity');
      expect(decoded['operations'], isA<List<Object?>>());
    });

    test('zfa_service_create names the capability service', () async {
      final server = ZfaMcpServer();

      final decoded = _text(
        await _call(server, 'zfa_service_create', {
          'capability': 'ProductService',
        }),
      );

      expect(decoded['capability'], 'service');
      expect(decoded['contractId'], 'service');
    });

    test('zfa_provider_create carries driver and capability', () async {
      final server = ZfaMcpServer();

      final decoded = _text(
        await _call(server, 'zfa_provider_create', {
          'driver': 'rest',
          'capability': 'ProductService',
        }),
      );

      expect(decoded['capability'], 'provider');
      expect(decoded['contractId'], 'provider');
    });

    test('zfa_make plans a whole architecture stack', () async {
      final server = ZfaMcpServer();

      final decoded = _text(
        await _call(server, 'zfa_make', {
          'entity': {
            'name': 'Product',
            'principalKey': 'id',
            'fields': [
              {'name': 'id', 'valueType': 'String'},
            ],
          },
          'service': {'capability': 'ProductService'},
          'provider': {'driver': 'rest', 'capability': 'ProductService'},
        }),
      );

      expect(decoded['capability'], 'make');
      final operations = (decoded['operations'] as List).cast<String>();
      // Real planned file paths, not the input keys the stub used to echo.
      expect(
        operations,
        contains('lib/src/domain/entities/product/product.dart'),
      );
      expect(
        operations,
        contains('lib/src/domain/services/product_service_service.dart'),
      );
      expect(
        operations,
        contains('lib/src/data/providers/rest_product_service_provider.dart'),
      );
    });

    test('zfa_build runs the default registry plan', () async {
      final server = ZfaMcpServer();

      final decoded = _text(await _call(server, 'zfa_build', {}));

      expect(decoded['capability'], 'build');
      expect(decoded['contractIds'], isA<List<Object?>>());
    });

    test(
      'zfa_skin_vocabulary lists the registered UiNode vocabulary',
      () async {
        final server = ZfaMcpServer();

        final decoded = _text(await _call(server, 'zfa_skin_vocabulary', {}));

        expect(decoded['capability'], 'skin');
        expect(decoded['contractId'], 'skin.vocabulary');
      },
    );

    test('an invalid argument is a tool error, never a crash', () async {
      final server = ZfaMcpServer();

      final result = await _call(server, 'zfa_entity_create', {});

      expect(result['isError'], true);
    });
  });

  group('ZfaMcpServer proof + mutation tools (#46)', () {
    test('zfa_proof_verify reports a passing proof for a clean plan', () async {
      final server = ZfaMcpServer();

      final decoded = _text(
        await _call(server, 'zfa_proof_verify', {
          'entity': {
            'name': 'Product',
            'principalKey': 'id',
            'fields': [
              {'name': 'id', 'valueType': 'String'},
            ],
          },
        }),
      );

      expect(decoded['capability'], 'proof');
      expect(decoded['ok'], isTrue);
      expect(decoded['checks'], isA<List<Object?>>());
    });

    test(
      'zfa_mutation_gate reports the pairing verdict without a VM',
      () async {
        final server = ZfaMcpServer();

        final decoded = _text(
          await _call(server, 'zfa_mutation_gate', {'repoRoot': '.'}),
        );

        expect(decoded['capability'], 'mutation');
        expect(decoded['pairingOk'], isA<bool>());
        expect(decoded['survived'], 0);
      },
    );
  });

  group('ZfaMcpServer Xray tools (#46)', () {
    test(
      'without a bridge the Xray tools answer an actionable error',
      () async {
        final server = ZfaMcpServer();

        final result = await _call(server, 'xray_query_store', {
          'store': 'Product',
        });

        expect(result['isError'], true);
        expect(_text(result)['error'], contains('--vm-service'));
      },
    );

    test('xray_query_store returns the live records the app reports', () async {
      final server = ZfaMcpServer(
        xray: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'store': 'Product',
              'total': 1,
              'records': [
                {
                  'key': 'sku-1',
                  'value': {'id': 'sku-1'},
                },
              ],
            }),
          ),
        ),
      );

      final decoded = _text(
        await _call(server, 'xray_query_store', {
          'store': 'Product',
          'limit': 1,
        }),
      );

      expect(decoded['store'], 'Product');
      expect(decoded['count'], 1);
      expect(decoded['total'], 1);
    });

    test('xray_dispatch_intent reports the app verdict', () async {
      final server = ZfaMcpServer(
        xray: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'intent': 'AddToCart',
              'accepted': true,
              'data': {'cartId': 'c-1'},
            }),
          ),
        ),
      );

      final decoded = _text(
        await _call(server, 'xray_dispatch_intent', {
          'intent': 'AddToCart',
          'arguments': {'sku': 'sku-1'},
        }),
      );

      expect(decoded['accepted'], true);
      expect(decoded['data'], {'cartId': 'c-1'});
    });

    test('xray_tree returns the live widget tree the app reports', () async {
      final server = ZfaMcpServer(
        xray: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'root': {
                'id': 'n1',
                'name': 'Scaffold',
                'children': [
                  {'id': 'n2', 'name': 'Column'},
                ],
              },
            }),
          ),
        ),
      );

      final decoded = _text(await _call(server, 'xray_tree', {}));

      expect(decoded['capability'], 'xray-tree');
      final root = decoded['root'] as Map<String, Object?>;
      expect(root['name'], 'Scaffold');
    });

    test('xray_diff compares two live trees the app reports', () async {
      final server = ZfaMcpServer(
        xray: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'before': {'id': 'n1', 'name': 'Text'},
              'after': {'id': 'n1', 'name': 'RichText'},
            }),
          ),
        ),
      );

      final decoded = _text(await _call(server, 'xray_diff', {}));

      expect(decoded['capability'], 'xray-diff');
      final changed = (decoded['changed'] as List).cast<Map<String, Object?>>();
      expect(changed.single['id'], 'n1');
      expect(changed.single['after'], 'RichText');
    });
  });

  group('XrayBridgeHandlers (#46)', () {
    test('tree parses the app root into an XrayTreeNode', () async {
      final handler = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'root': {'id': 'n1', 'name': 'Scaffold'},
            }),
          ),
        ),
      );

      final node = await handler.tree();

      expect(node, isA<XrayTreeNode>());
      expect(node.id, 'n1');
    });

    test('diff parses before/after and computes the structural diff', () async {
      final handler = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeXrayVm(
            () => jsonEncode({
              'before': {'id': 'r', 'name': 'Old'},
              'after': {'id': 'r', 'name': 'New'},
            }),
          ),
        ),
      );

      final diff = await handler.diff();

      expect(diff.changed.single.after, 'New');
    });
  });
}

/// Calls [server] with one `tools/call` and returns the tool result map.
Future<Map<String, Object?>> _call(
  ZfaMcpServer server,
  String name,
  Map<String, Object?> arguments,
) async {
  final response = (await server.handle({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'tools/call',
    'params': {'name': name, 'arguments': arguments},
  }))!;
  return (response['result'] as Map).cast<String, Object?>();
}

/// Decodes the single text content block of a tool [result] as JSON.
Map<String, Object?> _text(Map<String, Object?> result) {
  final text = ((result['content'] as List).single as Map)['text'] as String;
  return jsonDecode(text) as Map<String, Object?>;
}

/// A capability that advertises one tool and throws [error] when it is called,
/// so the server's ArgumentError/FormatException catches can be exercised.
final class _ThrowingCapability implements McpCapability {
  _ThrowingCapability({required this.error});

  final Object error;

  @override
  List<Map<String, Object?>> get tools => [
    {
      'name': 'boom',
      'description': 'throws',
      'inputSchema': {'type': 'object'},
    },
  ];

  @override
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  ) async => throw error;
}

/// The live-VM double: answers whatever [answer] returns.
final class _FakeXrayVm implements XrayVmConnection {
  _FakeXrayVm(this.answer);

  final String Function() answer;

  bool closed = false;

  @override
  Future<List<XrayVmLibrary>> libraries() async => const [
    XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
  ];

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async => answer();

  @override
  Future<void> close() async {
    closed = true;
  }
}
