/// Pairs with `lib/src/mcp/mcp_transports.dart`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

void main() {
  group('handleHttp', () {
    test('answers the same JSON the stdio transport would', () async {
      final server = ZfaMcpServer();
      const request =
          '{"jsonrpc":"2.0","id":7,"method":"initialize","params":{}}';
      final http = await handleHttp(server, request);
      final stdio = await server.handleRaw(request);
      expect(jsonDecode(http!), jsonDecode(jsonEncode(stdio)));
    });

    test('a notification is not answered', () async {
      final server = ZfaMcpServer();
      expect(
        await handleHttp(
          server,
          '{"jsonrpc":"2.0","method":"notifications/initialized"}',
        ),
        isNull,
      );
    });

    test('a malformed body is a parse error envelope', () async {
      final server = ZfaMcpServer();
      final response = jsonDecode(
        (await handleHttp(server, 'not json'))!,
      ) as Map<String, Object?>;
      expect(response['id'], isNull);
      expect((response['error'] as Map)['code'], -32700);
    });

    test('an empty or whitespace-only body is not answered', () async {
      final server = ZfaMcpServer();
      expect(await handleHttp(server, ''), isNull);
      expect(await handleHttp(server, '   \n\t '), isNull);
      expect(await handleHttp(server, '\n\n'), isNull);
    });
  });

  group('serve', () {
    test('answers one response per request and skips blank lines', () async {
      final output = <int>[];
      final outputController = StreamController<List<int>>();
      final drained = outputController.stream.forEach(output.addAll);
      final sink = IOSink(outputController.sink);
      final input = Stream<List<int>>.value(
        utf8.encode(
          '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}\n'
          '\n'
          '{"jsonrpc":"2.0","id":2,"method":"tools/list"}\n',
        ),
      );
      await serve(input: input, output: sink, server: ZfaMcpServer());
      await sink.flush();
      await sink.close();
      await outputController.close();
      await drained;
      final lines = const LineSplitter()
          .convert(utf8.decode(output))
          .where((line) => line.trim().isNotEmpty)
          .toList();
      expect(lines, hasLength(2));
      expect(jsonDecode(lines[0]), containsPair('id', 1));
      expect(jsonDecode(lines[1]), containsPair('id', 2));
    });

    test(
      'malformed UTF-8 is a parse error and the loop keeps serving',
      () async {
        final output = <int>[];
        final outputController = StreamController<List<int>>();
        final drained = outputController.stream.forEach(output.addAll);
        final sink = IOSink(outputController.sink);
        final input = Stream<List<int>>.fromIterable([
          <int>[0xff, 0xfe, 0x0a],
          utf8.encode(
            '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}\n',
          ),
        ]);
        await serve(input: input, output: sink, server: ZfaMcpServer());
        await sink.flush();
        await sink.close();
        await outputController.close();
        await drained;
        final lines = const LineSplitter()
            .convert(utf8.decode(output))
            .where((line) => line.trim().isNotEmpty)
            .toList();
        expect(lines, hasLength(2));
        final parseError = jsonDecode(lines[0]) as Map<String, Object?>;
        expect(parseError['id'], isNull);
        expect((parseError['error'] as Map)['code'], -32700);
        expect(jsonDecode(lines[1]), containsPair('id', 1));
      },
    );
  });
}
