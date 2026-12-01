import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

void main() {
  group('ZfaMcpServer (#60)', () {
    late ZfaMcpServer server;

    setUp(() {
      server = ZfaMcpServer();
    });

    test('initialize returns the server identity and tool capabilities', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': <String, Object?>{},
      })!;

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 1);
      final result = response['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], isA<String>());
      final capabilities = result['capabilities'] as Map<String, Object?>;
      expect(capabilities['tools'], isA<Map<String, Object?>>());
    });

    test(
      'initialize negotiates the client protocol version when supported',
      () {
        final response = server.handle({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'initialize',
          'params': {'protocolVersion': kZfaMcpProtocolVersion},
        })!;

        final result = response['result'] as Map<String, Object?>;
        expect(result['protocolVersion'], kZfaMcpProtocolVersion);
      },
    );

    test('initialize falls back to the server version when the client '
        'requests an unknown one', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': {'protocolVersion': '1999-01-01'},
      })!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], kZfaMcpProtocolVersion);
    });

    test('a notification (no id) is not answered', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'method': 'notifications/initialized',
      });

      expect(response, isNull);
    });

    test('tools/list advertises the zuraffa_catalog tool', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/list',
        'params': <String, Object?>{},
      })!;

      final tools = (response['result'] as Map)['tools'] as List;
      final names = tools
          .cast<Map<String, Object?>>()
          .map((t) => t['name'])
          .toList();
      expect(names, contains('zuraffa_catalog'));
    });

    test('tools/call zuraffa_catalog returns the full symbol set as JSON', () {
      final response = server.handle({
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
      })!;

      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], isNot(true));
      final content = result['content'] as List;
      final text = (content.single as Map)['text'] as String;
      final decoded = jsonDecode(text) as Map<String, Object?>;

      expect((decoded['entities'] as List).single, isA<Map<String, Object?>>());
      expect(decoded['repositories'], ['ProductRepository']);
      expect(decoded['contractIds'], isA<List>());
    });

    test('an unknown method yields a JSON-RPC method-not-found error', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'no/such/method',
        'params': <String, Object?>{},
      })!;
      final error = response['error'] as Map<String, Object?>;
      expect(error['code'], -32601);
    });

    test('an unknown tool name yields a tool error result', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {'name': 'no_such_tool', 'arguments': <String, Object?>{}},
      })!;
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
        await serve(input: input, output: sink, server: server);
        final lines = buffer.toString().trim().split('\n');
        expect(lines, hasLength(1));
        final decoded = jsonDecode(lines.single) as Map<String, Object?>;
        expect(decoded['id'], 1);
        expect((decoded['result'] as Map)['tools'], isA<List>());
      },
    );

    test(
      'serve answers a non-object line with -32600 Invalid Request',
      () async {
        final input = Stream<List<int>>.fromIterable([utf8.encode('42\n')]);
        final buffer = StringBuffer();
        final sink = _BufferSink(buffer);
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
      await serve(input: input, output: sink, server: server);
      expect(buffer.toString().trim(), isEmpty);
    });

    test(
      'the tool catalog matches the CLI default registry (no divergence)',
      () {
        final response = server.handle({
          'jsonrpc': '2.0',
          'id': 6,
          'method': 'tools/call',
          'params': {
            'name': 'zuraffa_catalog',
            'arguments': <String, Object?>{},
          },
        })!;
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
