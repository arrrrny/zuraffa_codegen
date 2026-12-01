import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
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
      });

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 1);
      final result = response['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], isA<String>());
      final capabilities = result['capabilities'] as Map<String, Object?>;
      expect(capabilities['tools'], isA<Map<String, Object?>>());
    });

    test('tools/list advertises the zuraffa_catalog tool', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/list',
        'params': <String, Object?>{},
      });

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
      });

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
      });
      final error = response['error'] as Map<String, Object?>;
      expect(error['code'], -32601);
    });

    test('an unknown tool name yields a tool error result', () {
      final response = server.handle({
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {'name': 'no_such_tool', 'arguments': <String, Object?>{}},
      });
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
  dynamic noSuchMethod(Invocation invocation) => null;
}
