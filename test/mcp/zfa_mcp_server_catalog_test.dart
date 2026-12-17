import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

void main() {
  group('ZfaMcpServer catalog', () {
    test('answers zuraffa_catalog through the JSON-RPC handle', () async {
      final server = ZfaMcpServer();
      final response = await server.handle({
        'jsonrpc': '2.0',
        'id': 7,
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

      expect(response!['id'], 7);
      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], isNot(true));
      final text =
          ((result['content'] as List).single as Map)['text'] as String;
      expect(jsonDecode(text), isA<Map<String, Object?>>());
    });
  });
}
