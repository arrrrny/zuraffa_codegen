/// Pairs with `lib/src/mcp/mcp_tool_support.dart`.
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_support.dart';

void main() {
  group('McpToolArguments', () {
    test('requiredString reads a non-empty string', () {
      expect(
        McpToolArguments.requiredString({'name': 'Order'}, 'name'),
        'Order',
      );
    });

    test('requiredString rejects a missing, blank or non-string value', () {
      for (final (map, key, invalid)
          in <(Map<String, Object?>, String, Object?)>[
            (const {}, 'name', null),
            ({'name': ' '}, 'name', ' '),
            ({'title': 7}, 'title', 7),
          ]) {
        expect(
          () => McpToolArguments.requiredString(map, key),
          throwsA(
            isA<ArgumentError>()
                .having((error) => error.name, 'name', key)
                .having(
                  (error) => error.message,
                  'message',
                  '"$key" must be a non-empty string',
                )
                .having((error) => error.invalidValue, 'invalidValue', invalid),
          ),
        );
      }
    });

    test('optional readers default when the key is absent', () {
      const empty = <String, Object?>{};
      expect(McpToolArguments.optionalString(empty, 'x'), isNull);
      expect(McpToolArguments.optionalBool(empty, 'x'), isFalse);
      expect(McpToolArguments.stringList(empty, 'x'), isEmpty);
    });

    test('optional readers reject a mistyped value', () {
      expect(
        () => McpToolArguments.optionalString({'x': 1}, 'x'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => McpToolArguments.optionalBool({'x': 'true'}, 'x'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => McpToolArguments.stringList({
          'x': ['ok', 2],
        }, 'x'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test(
      'optionalString names the key and the message on a non-string value',
      () {
        expect(
          () => McpToolArguments.optionalString({'x': 1}, 'x'),
          throwsA(
            isA<ArgumentError>()
                .having((error) => error.name, 'name', 'x')
                .having(
                  (error) => error.message,
                  'message',
                  '"x" must be a string',
                )
                .having((error) => error.invalidValue, 'invalidValue', 1),
          ),
        );
      },
    );

    // #929: the boolean accessor names the key and the message the same way the
    // string one does, and reports the offending value.
    test(
      'optionalBool names the key and the message on a non-boolean value',
      () {
        expect(
          () => McpToolArguments.optionalBool({'x': 'true'}, 'x'),
          throwsA(
            isA<ArgumentError>()
                .having((error) => error.name, 'name', 'x')
                .having(
                  (error) => error.message,
                  'message',
                  '"x" must be a boolean',
                )
                .having((error) => error.invalidValue, 'invalidValue', 'true'),
          ),
        );
      },
    );

    test('stringList names the key and the message on a non-list value', () {
      expect(
        () => McpToolArguments.stringList({'x': 'nope'}, 'x'),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'x')
              .having(
                (error) => error.message,
                'message',
                '"x" must be an array of strings',
              )
              .having((error) => error.invalidValue, 'invalidValue', 'nope'),
        ),
      );
    });

    test('listOf and mapOf narrow and default', () {
      expect(McpToolArguments.listOf([1, 2]), [1, 2]);
      expect(McpToolArguments.listOf('nope'), isEmpty);
      expect(McpToolArguments.mapOf({'a': 1}), {'a': 1});
      expect(McpToolArguments.mapOf([1]), isEmpty);
    });

    test('isMissing covers absent, null and blank', () {
      expect(McpToolArguments.isMissing(null), isTrue);
      expect(McpToolArguments.isMissing('  '), isTrue);
      expect(McpToolArguments.isMissing('x'), isFalse);
      expect(McpToolArguments.isMissing(0), isFalse);
    });
  });

  group('McpToolResult', () {
    test('structured carries the payload and not an error', () {
      final result = McpToolResult.structured({'ok': true});
      expect(result['structuredContent'], {'ok': true});
      expect(result['isError'], isFalse);
      expect((result['content'] as List).single, {
        'type': 'text',
        'text': jsonEncode({'ok': true}),
      });
    });

    test('failure carries the findings and an explicit text', () {
      final result = McpToolResult.failure({'code': 'x'}, text: 'FAIL');
      expect(result['isError'], isTrue);
      expect(result['structuredContent'], {'code': 'x'});
      expect((result['content'] as List).single, {
        'type': 'text',
        'text': 'FAIL',
      });
    });

    test('error encodes the message under error', () {
      final result = McpToolResult.error('boom');
      expect(result['isError'], isTrue);
      expect(
        jsonDecode(
          ((result['content'] as List).single as Map)['text'] as String,
        ),
        {'error': 'boom', 'isError': true},
      );
    });

    test('xrayUnavailable names the missing VM service', () {
      final text =
          ((McpToolResult.xrayUnavailable('xray_query_store')['content']
                          as List)
                      .single
                  as Map)['text']
              as String;
      expect(text, contains('xray_query_store'));
      expect(text, contains('--vm-service'));
    });
  });

  group('JsonRpcEnvelope', () {
    test('result and error carry the protocol version and id', () {
      expect(JsonRpcEnvelope.result(1, 'ok'), {
        'jsonrpc': '2.0',
        'id': 1,
        'result': 'ok',
      });
      expect(JsonRpcEnvelope.error(1, JsonRpcError.invalidParams, 'bad'), {
        'jsonrpc': '2.0',
        'id': 1,
        'error': {'code': -32602, 'message': 'bad'},
      });
    });

    test('nullIdError answers before a request is attributable', () {
      final envelope = JsonRpcEnvelope.nullIdError(
        JsonRpcError.invalidRequest,
        'nope',
      );
      expect(envelope['id'], isNull);
      expect(envelope['error'], {'code': -32600, 'message': 'nope'});
    });
  });
}
