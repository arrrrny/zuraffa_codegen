import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';
import 'package:zuraffa_codegen/src/version.dart';

void main() {
  group('ZfaMcpServer (#60)', () {
    late ZfaMcpServer server;

    setUp(() {
      server = ZfaMcpServer();
    });

    test(
      'initialize returns the server identity and tool capabilities',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'initialize',
          'params': <String, Object?>{},
        }))!;

        expect(response['jsonrpc'], '2.0');
        expect(response['id'], 1);
        final result = response['result'] as Map<String, Object?>;
        expect(result['protocolVersion'], isA<String>());
        final capabilities = result['capabilities'] as Map<String, Object?>;
        expect(capabilities['tools'], isA<Map<String, Object?>>());
      },
    );

    test(
      'initialize negotiates the client protocol version when supported',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'initialize',
          'params': {'protocolVersion': kZfaMcpProtocolVersion},
        }))!;

        final result = response['result'] as Map<String, Object?>;
        expect(result['protocolVersion'], kZfaMcpProtocolVersion);
      },
    );

    test('initialize falls back to the server version when the client '
        'requests an unknown one', () async {
      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': {'protocolVersion': '1999-01-01'},
      }))!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], kZfaMcpProtocolVersion);
    });

    test('a notification (no id) is not answered', () async {
      final response = await server.handle({
        'jsonrpc': '2.0',
        'method': 'notifications/initialized',
      });

      expect(response, isNull);
    });

    test('tools/list advertises the zuraffa_catalog tool', () async {
      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/list',
        'params': <String, Object?>{},
      }))!;

      final tools = (response['result'] as Map)['tools'] as List;
      final names = tools
          .cast<Map<String, Object?>>()
          .map((t) => t['name'])
          .toList();
      expect(names, contains('zuraffa_catalog'));
      expect(names, contains('zuraffa_make'));
    });

    test('tools/call zuraffa_make plans a chain in a sandbox', () async {
      final root = Directory.systemTemp.createTempSync('zfa_mcp_make_');
      addTearDown(() => root.deleteSync(recursive: true));
      final response = (await ZfaMcpServer(workingDirectory: root).handle({
        'jsonrpc': '2.0',
        'id': 20,
        'method': 'tools/call',
        'params': {
          'name': 'zuraffa_make',
          'arguments': {
            'root': root.path,
            'dryRun': true,
            'steps': [
              {'plugin': 'entity', 'target': 'Product'},
            ],
          },
        },
      }))!;
      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], isFalse);
      final text =
          ((result['content'] as List).single as Map)['text'] as String;
      final payload = jsonDecode(text) as Map<String, Object?>;
      expect(payload['success'], isTrue);
      expect(
        (payload['operations'] as List),
        contains('lib/src/domain/entities/product/product.dart'),
      );
      expect(root.listSync(), isEmpty, reason: 'a dry-run make writes nothing');
    });

    test(
      'tools/call zuraffa_make carries the --check fix hint on a failed check',
      () async {
        final root = Directory.systemTemp.createTempSync('zfa_mcp_make_check_');
        addTearDown(() => root.deleteSync(recursive: true));
        final response = (await ZfaMcpServer(workingDirectory: root).handle({
          'jsonrpc': '2.0',
          'id': 22,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_make',
            'arguments': {
              'root': root.path,
              'check': true,
              'steps': [
                {'plugin': 'entity', 'target': 'Product'},
              ],
            },
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], isTrue);
        final text =
            ((result['content'] as List).single as Map)['text'] as String;
        final payload = jsonDecode(text) as Map<String, Object?>;
        // The bare temp root has no package config, so the check cannot
        // compile: the payload must report the check's own failure...
        expect(payload['success'], isFalse);
        expect(payload['exitCode'], 1);
        expect((payload['report'] as List).first, startsWith('make --check:'));
        // ...and the --check remediation hint, not the plain make one.
        expect(
          payload['fix'],
          'fix the emitter so the emitted slice compiles '
          '(zuraffa_codegen#121, #122, #123)',
        );
      },
    );

    group('zuraffa_make path confinement (#2061)', () {
      test('refuses a root outside the working directory', () async {
        final base = await Directory.systemTemp.createTemp('zfa_make_base_');
        final escape = await Directory.systemTemp.createTemp(
          'zfa_make_escape_',
        );
        addTearDown(() async {
          if (base.existsSync()) await base.delete(recursive: true);
          if (escape.existsSync()) await escape.delete(recursive: true);
        });
        final server = ZfaMcpServer(workingDirectory: base);
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 30,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_make',
            'arguments': {
              'root': escape.path, // absolute, outside the working directory
              'steps': [
                {'plugin': 'entity', 'target': 'Product'},
              ],
            },
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], isTrue);
        final text =
            ((result['content'] as List).single as Map)['text'] as String;
        expect(text, contains('outside the base directory'));
      });

      test('a make that exits non-zero is an isError result', () async {
        final base = await Directory.systemTemp.createTemp('zfa_make_fail_');
        addTearDown(() => base.delete(recursive: true));
        final server = ZfaMcpServer(workingDirectory: base);
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 31,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_make',
            'arguments': {
              'root': base.path, // in-base: allowed, but the check fails
              'check': true, // no package config in a bare root -> exit 1
              'steps': [
                {'plugin': 'entity', 'target': 'Product'},
              ],
            },
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], isTrue);
        final text =
            ((result['content'] as List).single as Map)['text'] as String;
        final payload = jsonDecode(text) as Map<String, Object?>;
        expect(payload['exitCode'], 1);
      });

      test('a root inside the working directory still runs', () async {
        final base = await Directory.systemTemp.createTemp('zfa_make_inbase_');
        addTearDown(() => base.delete(recursive: true));
        final server = ZfaMcpServer(workingDirectory: base);
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 32,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_make',
            'arguments': {
              'root': base.path, // in-base: allowed
              'dryRun': true,
              'steps': [
                {'plugin': 'entity', 'target': 'Product'},
              ],
            },
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(
          result['isError'],
          isNot(true),
        ); // negative control: not over-refused
      });
    });

    test(
      'tools/call zuraffa_make reports a bad step as a tool error',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 21,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_make',
            'arguments': {
              'steps': [
                {'target': 'Product'},
              ],
            },
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], isTrue);
      },
    );

    test(
      'tools/call zuraffa_catalog returns the full symbol set as JSON',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 3,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_catalog',
            'arguments': {
              'input': {
                'entities': [
                  {
                    'name': 'Product',
                    'principalKey': 'id',
                    'fields': [
                      {'name': 'id', 'valueType': 'String'},
                    ],
                  },
                ],
              },
            },
          },
        }))!;

        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], isNot(true));
        final content = result['content'] as List;
        final text = (content.single as Map)['text'] as String;
        final decoded = jsonDecode(text) as Map<String, Object?>;

        expect(
          (decoded['entities'] as List).single,
          isA<Map<String, Object?>>(),
        );
        expect(decoded['repositories'], ['ProductRepository']);
        expect(decoded['contractIds'], isA<List<Object?>>());
      },
    );

    test(
      'an unknown method yields a JSON-RPC method-not-found error',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 4,
          'method': 'no/such/method',
          'params': <String, Object?>{},
        }))!;
        final error = response['error'] as Map<String, Object?>;
        expect(error['code'], -32601);
      },
    );

    test('an unknown tool name yields a tool error result', () async {
      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {'name': 'no_such_tool', 'arguments': <String, Object?>{}},
      }))!;
      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], true);
    });

    test(
      'serve decodes a byte stream and writes one response per line',
      () async {
        final input = Stream<List<int>>.fromIterable([
          utf8.encode(
            '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}\n',
          ),
        ]);
        final buffer = StringBuffer();
        final sink = _BufferSink(buffer);
        addTearDown(sink.close);
        await serve(input: input, output: sink, server: server);
        final lines = buffer.toString().trim().split('\n');
        expect(lines, hasLength(1));
        final decoded = jsonDecode(lines.single) as Map<String, Object?>;
        expect(decoded['id'], 1);
        expect((decoded['result'] as Map)['tools'], isA<List<Object?>>());
      },
    );

    test(
      'serve answers a non-object line with -32600 Invalid Request',
      () async {
        final input = Stream<List<int>>.fromIterable([utf8.encode('42\n')]);
        final buffer = StringBuffer();
        final sink = _BufferSink(buffer);
        addTearDown(sink.close);
        await serve(input: input, output: sink, server: server);
        final decoded =
            jsonDecode(buffer.toString().trim()) as Map<String, Object?>;
        expect(decoded['id'], isNull);
        final error = decoded['error'] as Map<String, Object?>;
        expect(error['code'], -32600);
      },
    );

    test('serve never answers a notification line', () async {
      final input = Stream<List<int>>.fromIterable([
        utf8.encode('{"jsonrpc":"2.0","method":"notifications/initialized"}\n'),
      ]);
      final buffer = StringBuffer();
      final sink = _BufferSink(buffer);
      addTearDown(sink.close);
      await serve(input: input, output: sink, server: server);
      expect(buffer.toString().trim(), isEmpty);
    });

    test(
      'the tool catalog matches the CLI default registry (no divergence)',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 6,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_catalog',
            'arguments': <String, Object?>{},
          },
        }))!;
        final result = response['result'] as Map<String, Object?>;
        final text =
            ((result['content'] as List).single as Map)['text'] as String;
        final decoded = jsonDecode(text) as Map<String, Object?>;
        final toolContractIds = (decoded['contractIds'] as List).cast<String>();

        // The CLI builds its catalog from the same shared default registry.
        final cliCatalog = ZfaCatalog.fromSymbols(
          registry: zfaDefaultRegistry(),
        );
        final cliContractIds = cliCatalog.contractIds;

        expect(toolContractIds, cliContractIds);
        expect(toolContractIds, isNotEmpty);
      },
    );
  });

  group('ZfaMcpServer X-Ray tools (#63)', () {
    test('tools/list advertises both X-Ray tools with their schemas', () async {
      final server = ZfaMcpServer();

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'tools/list',
        'params': <String, Object?>{},
      }))!;

      final tools = ((response['result'] as Map)['tools'] as List)
          .cast<Map<String, Object?>>();
      final names = tools.map((tool) => tool['name']).toList();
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
      // Every tool past the catalog carries an object schema with properties.
      for (final tool in tools.skip(1)) {
        final schema = tool['inputSchema'] as Map<String, Object?>;
        expect(schema['type'], 'object');
        expect(schema['properties'], isA<Map<String, Object?>>());
      }
      // A tool whose arguments cannot be defaulted declares them `required`:
      // the X-Ray tools' key argument, zfa_generate_usecase's spec (#79) and
      // zuraffa_make's step chain. zfa_generate_bootstrap and zfa_proof_check
      // default everything.
      const toolsRequiringArguments = <String>{
        'xray_query_store',
        'xray_dispatch_intent',
        'zfa_generate_usecase',
        'zuraffa_make',
        'zfa_entity_create',
        'zfa_service_create',
        'zfa_provider_create',
      };
      for (final tool in tools.skip(1)) {
        final schema = tool['inputSchema'] as Map<String, Object?>;
        final required = schema['required'];
        if (toolsRequiringArguments.contains(tool['name'])) {
          expect(required, isA<List<Object?>>(), reason: '${tool['name']}');
        } else {
          expect(
            required,
            isNot(isA<List<Object?>>()),
            reason: '${tool['name']}',
          );
        }
      }
    });

    test(
      'without a VM bridge the X-Ray tools answer an actionable error',
      () async {
        final server = ZfaMcpServer();

        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 2,
          'method': 'tools/call',
          'params': {
            'name': 'xray_query_store',
            'arguments': {'store': 'Product'},
          },
        }))!;

        final result = response['result'] as Map<String, Object?>;
        expect(result['isError'], true);
        final text =
            ((result['content'] as List).single as Map)['text'] as String;
        expect(text, contains('--vm-service'));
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

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/call',
        'params': {
          'name': 'xray_query_store',
          'arguments': {'store': 'Product', 'limit': 1},
        },
      }))!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], false);
      final text =
          ((result['content'] as List).single as Map)['text'] as String;
      final decoded = jsonDecode(text) as Map<String, Object?>;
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

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'tools/call',
        'params': {
          'name': 'xray_dispatch_intent',
          'arguments': {
            'intent': 'AddToCart',
            'arguments': {'sku': 'sku-1'},
          },
        },
      }))!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], false);
      final text =
          ((result['content'] as List).single as Map)['text'] as String;
      final decoded = jsonDecode(text) as Map<String, Object?>;
      expect(decoded['accepted'], true);
      expect(decoded['data'], {'cartId': 'c-1'});
    });

    test('an invalid X-Ray argument is a tool error, never a crash', () async {
      final server = ZfaMcpServer(
        xray: XrayVmBridge(connection: _FakeXrayVm(() => '{"records":[]}')),
      );

      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {
          'name': 'xray_query_store',
          'arguments': {
            'where': [
              {'field': '/price', 'op': 'lt', 'value': 1},
            ],
          },
        },
      }))!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], true);
      final text =
          ((result['content'] as List).single as Map)['text'] as String;
      final decoded = jsonDecode(text) as Map<String, Object?>;
      expect(decoded['error'], contains('"store"'));
    });
  });

  group('ZfaMcpServer JSON-RPC 2.0 validation (#2062)', () {
    late ZfaMcpServer server;

    setUp(() {
      server = ZfaMcpServer();
    });

    test(
      'a missing method returns -32600 Invalid Request, not -32602',
      () async {
        final response = (await server.handle({'jsonrpc': '2.0', 'id': 10}))!;
        final error = response['error'] as Map<String, Object?>;
        expect(error['code'], -32600);
        expect(error['message'], contains('method must be a string'));
      },
    );

    test('a non-string method returns -32600 Invalid Request', () async {
      for (final method in <Object?>[
        42,
        1.5,
        {'name': 'ping'},
        ['ping'],
      ]) {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 11,
          'method': method,
        }))!;
        final error = response['error'] as Map<String, Object?>;
        expect(error['code'], -32600, reason: 'method=$method');
        expect(error['message'], contains('method must be a string'));
      }
    });

    test('an id-less message with a missing method is answered with a null id '
        'instead of being silently dropped', () async {
      final response = await server.handle({'jsonrpc': '2.0'});
      expect(response, isNotNull);
      final error = response!['error'] as Map<String, Object?>;
      expect(response['id'], isNull);
      expect(error['code'], -32600);
    });

    test('a bool, object or array id returns -32600 with a null id '
        '(JSON-RPC 2.0 forbids those id types)', () async {
      for (final id in <Object?>[
        true,
        false,
        {'a': 1},
        [1, 2],
      ]) {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': id,
          'method': 'ping',
        }))!;
        expect(response['id'], isNull, reason: 'id=$id');
        final error = response['error'] as Map<String, Object?>;
        expect(error['code'], -32600, reason: 'id=$id');
      }
    });

    test('ping returns an empty object result', () async {
      final response = (await server.handle({
        'jsonrpc': '2.0',
        'id': 12,
        'method': 'ping',
      }))!;
      expect(response['result'], isA<Map<String, Object?>>());
      expect((response['result'] as Map), isEmpty);
    });

    test('ping echoes a string id and accepts a null id', () async {
      final withStringId = (await server.handle({
        'jsonrpc': '2.0',
        'id': 'ping-1',
        'method': 'ping',
      }))!;
      expect(withStringId['id'], 'ping-1');
      expect(withStringId['result'], isEmpty);

      final withNullId = (await server.handle({
        'jsonrpc': '2.0',
        'id': null,
        'method': 'ping',
      }))!;
      expect(withNullId['id'], isNull);
      expect(withNullId['result'], isEmpty);
    });

    test(
      'initialize reports serverInfo zuraffa_codegen/packageVersion',
      () async {
        final response = (await server.handle({
          'jsonrpc': '2.0',
          'id': 13,
          'method': 'initialize',
          'params': <String, Object?>{},
        }))!;
        final result = response['result'] as Map<String, Object?>;
        expect(result['serverInfo'], {
          'name': 'zuraffa_codegen',
          'version': packageVersion,
        });
      },
    );

    group('zfa_proof_check argument errors (#2177)', () {
      test(
        'a non-bool strict answers an isError result, not -32603',
        () async {
          final root = Directory.systemTemp.createTempSync('zfa_proof_strict_');
          addTearDown(() => root.deleteSync(recursive: true));
          final response = (await ZfaMcpServer(
            workingDirectory: root,
          ).handle({
            'jsonrpc': '2.0',
            'id': 40,
            'method': 'tools/call',
            'params': {
              'name': 'zfa_proof_check',
              'arguments': {'projectPath': root.path, 'strict': 'yes'},
            },
          }))!;
          expect(
            response.containsKey('error'),
            isFalse,
            reason: 'an ArgumentError must not escape as -32603',
          );
          final result = response['result'] as Map<String, Object?>;
          expect(result['isError'], isTrue);
          final text =
              ((result['content'] as List).single as Map)['text'] as String;
          expect(text, contains('invalid_arguments'));
        },
      );
    });

    group('TestCapability follows the server working directory (#2177)', () {
      test(
        'zfa_mutation_gate walks the working directory, not "."',
        () async {
          final work = Directory.systemTemp.createTempSync('zfa_mcp_cwd_');
          addTearDown(() => work.deleteSync(recursive: true));
          File('${work.path}/lib/src/zz_unpaired.dart')
            ..createSync(recursive: true)
            ..writeAsStringSync('void zz_unpaired() {}\n');
          final response = (await ZfaMcpServer(
            workingDirectory: work,
          ).handle({
            'jsonrpc': '2.0',
            'id': 41,
            'method': 'tools/call',
            'params': {'name': 'zfa_mutation_gate', 'arguments': {}},
          }))!;
          final result = response['result'] as Map<String, Object?>;
          expect(result['isError'], isFalse);
          final decoded = jsonDecode(
            ((result['content'] as List).single as Map)['text'] as String,
          ) as Map<String, Object?>;
          expect(decoded['pairingOk'], isFalse);
          expect(
            decoded['unpaired'],
            anyElement(contains('zz_unpaired.dart')),
            reason: 'the mutation gate must walk the working directory, not "."',
          );
        },
      );
    });
  });
}

/// The live-VM double: answers whatever [answer] returns.
final class _FakeXrayVm implements XrayVmConnection {
  _FakeXrayVm(this.answer);

  final String Function() answer;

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
  Future<void> close() async {}
}

/// A minimal [IOSink] that captures writes into [buffer].
class _BufferSink implements IOSink {
  _BufferSink(this._buffer);
  final StringBuffer _buffer;
  @override
  void write(Object? object) => _buffer.write(object);
  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);
  @override
  Future<void> flush() async {}
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
