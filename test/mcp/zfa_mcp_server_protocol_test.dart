/// Protocol-plumbing tests for `lib/src/mcp/zfa_mcp_server.dart` (issue #161).
///
/// The issue's first plan was to delete this server and take
/// `package:json_rpc_2`: measured, that trade is inverted — the package ships
/// **no stdio transport**, so the newline framing we already own is still
/// ours, and 2,594 lines across 20 files would replace working code. The
/// server stays; this suite pins the wire behaviour the decision rests on and
/// the three gaps worth closing around it: `-32603` for a handler that throws,
/// inbound `jsonrpc` validation, and an explicitly rejected batch.
///
/// `fixtures/recorded_mcp_session.replies.txt` was captured from the server
/// **before** the hardening, by replaying `recorded_mcp_session.jsonl` through
/// [serve] and writing its output verbatim. A diff against it means the change
/// altered a reply it promised to leave alone.
///
/// Two readings then, and the fixture keeps both honest: a diff in a
/// protocol-level reply (an error line, the `initialize` handshake) is a
/// regression in the plumbing this suite exists for, while a diff in a
/// `tools/list` descriptor or the `zfa_catalog` payload is the registry
/// legitimately growing. Re-record the second kind with
/// `dart run tool/record_mcp_session.dart` and read its diff before committing
/// it — never hand-edit the fixture.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

void main() {
  final fixtures = p.join('test', 'mcp', 'fixtures');
  final session = File(p.join(fixtures, 'recorded_mcp_session.jsonl'));
  final recordedReplies = File(
    p.join(fixtures, 'recorded_mcp_session.replies.txt'),
  );

  group('ZfaMcpServer protocol plumbing (#161)', () {
    test(
      'a recorded MCP session still answers byte-identical replies',
      () async {
        final sink = _CaptureSink();
        addTearDown(sink.close);
        await serve(
          input: Stream<List<int>>.value(session.readAsBytesSync()),
          output: sink,
          server: ZfaMcpServer(),
        );

        expect(
          sink.bytes,
          recordedReplies.readAsBytesSync(),
          // Byte equality is the strong form of "no reply changed", so the
          // failure has to say which of the two meanings it carries: a
          // protocol-level diff is the regression this test exists for, and a
          // catalog/list diff is the registry growing.
          reason:
              'a reply changed. A protocol-level line (error, initialize) is a '
              'regression; a tools/list descriptor or the zfa_catalog payload '
              'changed intentionally — re-record it with '
              '`dart run tool/record_mcp_session.dart`, then read the diff '
              'before committing it.',
        );
      },
    );

    test('-32603: a handler that throws answers an internal error instead of '
        'escaping the dispatch', () async {
      final server = ZfaMcpServer(registry: _ExplodingRegistry());

      final response = await server.handle({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'tools/call',
        'params': {'name': 'zuraffa_catalog', 'arguments': <String, Object?>{}},
      });

      final error = response!['error'] as Map<String, Object?>;
      expect(error['code'], -32603);
      // The id is echoed, not annulled: JSON-RPC 2.0 answers an internal error
      // to the request that caused it, and a null id would leave the caller's
      // pending request unanswered.
      expect(response['id'], 1);
    });

    test('-32603: the loop keeps serving after a handler throws', () async {
      final sink = _CaptureSink();
      addTearDown(sink.close);
      final input = [
        '{"jsonrpc":"2.0","id":1,"method":"tools/call",'
            '"params":{"name":"zuraffa_catalog","arguments":{}}}',
        '{"jsonrpc":"2.0","id":2,"method":"initialize","params":{}}',
      ].join('\n');

      await serve(
        input: Stream<List<int>>.value(utf8.encode('$input\n')),
        output: sink,
        server: ZfaMcpServer(registry: _ExplodingRegistry()),
      );

      final lines = sink.text.trim().split('\n');
      expect(lines, hasLength(2));
      final internal = jsonDecode(lines.first) as Map<String, Object?>;
      expect((internal['error'] as Map<String, Object?>)['code'], -32603);
      final served = jsonDecode(lines.last) as Map<String, Object?>;
      expect(served['id'], 2);
      expect(served['result'], isA<Map<String, Object?>>());
    });

    test('a message that is not jsonrpc "2.0" is -32600 Invalid Request', () async {
      final server = ZfaMcpServer();

      final missing = await server.handle({
        'id': 1,
        'method': 'initialize',
        'params': <String, Object?>{},
      });
      expect(missing!['id'], 1);
      expect((missing['error'] as Map<String, Object?>)['code'], -32600);

      final mismatched = await server.handle({
        'jsonrpc': '1.0',
        'id': 2,
        'method': 'initialize',
        'params': <String, Object?>{},
      });
      expect((mismatched!['error'] as Map<String, Object?>)['code'], -32600);

      // With no version and no id the message is not a notification either —
      // it is not a JSON-RPC 2.0 message at all, so it is answered with a null
      // id rather than silently dropped.
      final idless = await server.handle({'method': 'initialize'});
      expect(idless!['id'], isNull);
      expect((idless['error'] as Map<String, Object?>)['code'], -32600);
    });

    test(
      'a top-level array is -32600 and the reply names the batch decision',
      () async {
        final sink = _CaptureSink();
        addTearDown(sink.close);
        final batch =
            '[{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}]';

        await serve(
          input: Stream<List<int>>.value(utf8.encode('$batch\n')),
          output: sink,
          server: ZfaMcpServer(),
        );

        final response = jsonDecode(sink.text.trim()) as Map<String, Object?>;
        expect(response['id'], isNull);
        final error = response['error'] as Map<String, Object?>;
        expect(error['code'], -32600);
        // Pinned verbatim: the message names the revision that removed
        // batching, so a mutant of that token (`2025+06-18`) must not pass.
        expect(
          error['message'],
          'invalid request: this server does not accept a JSON-RPC batch '
          '(a top-level array) — MCP removed batch support in its '
          '2025-06-18 revision',
        );
      },
    );

    test('handleHttp answers a batch exactly as stdio does', () async {
      final batch =
          '[{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}]';
      final sink = _CaptureSink();
      addTearDown(sink.close);
      await serve(
        input: Stream<List<int>>.value(utf8.encode('$batch\n')),
        output: sink,
        server: ZfaMcpServer(),
      );

      final overHttp = await handleHttp(ZfaMcpServer(), batch);

      expect(jsonDecode(overHttp!), jsonDecode(sink.text.trim()));
    });

    test(
      'a notification is never answered and an id gets one response',
      () async {
        final sink = _CaptureSink();
        addTearDown(sink.close);
        final input = [
          '{"jsonrpc":"2.0","method":"notifications/initialized"}',
          '{"jsonrpc":"2.0","id":7,"method":"initialize","params":{}}',
        ].join('\n');

        await serve(
          input: Stream<List<int>>.value(utf8.encode('$input\n')),
          output: sink,
          server: ZfaMcpServer(),
        );

        final lines = sink.text.trim().split('\n');
        expect(lines, hasLength(1));
        expect((jsonDecode(lines.single) as Map<String, Object?>)['id'], 7);
      },
    );

    test(
      'a malformed line is a parse error and the next line is answered',
      () async {
        final sink = _CaptureSink();
        addTearDown(sink.close);
        final input = [
          'this is not json',
          '{"jsonrpc":"2.0","id":8,"method":"initialize","params":{}}',
        ].join('\n');

        await serve(
          input: Stream<List<int>>.value(utf8.encode('$input\n')),
          output: sink,
          server: ZfaMcpServer(),
        );

        final lines = sink.text.trim().split('\n');
        expect(lines, hasLength(2));
        final parseError = jsonDecode(lines.first) as Map<String, Object?>;
        expect(parseError['id'], isNull);
        expect((parseError['error'] as Map<String, Object?>)['code'], -32700);
        final served = jsonDecode(lines.last) as Map<String, Object?>;
        expect(served['id'], 8);
        expect(served['result'], isA<Map<String, Object?>>());
      },
    );

    test('serve closes the X-Ray connection when the session ends', () async {
      final connection = _ClosingVm();
      final sink = _CaptureSink();
      addTearDown(sink.close);

      await serve(
        input: Stream<List<int>>.empty(),
        output: sink,
        xray: XrayVmBridge(connection: connection),
      );

      expect(connection.closed, isTrue);
    });
  });

  group('bin/zfa.dart mcp round-trip (#161)', () {
    test(
      'initialize then tools/list then tools/call over real stdio',
      () async {
        final replies = await _runMcpEntrypoint([
          '{"jsonrpc":"2.0","id":1,"method":"initialize",'
              '"params":{"protocolVersion":"2024-11-05",'
              '"capabilities":{},"clientInfo":{"name":"round-trip","version":"1"}}}',
          '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}',
          '{"jsonrpc":"2.0","id":3,"method":"tools/call",'
              '"params":{"name":"zuraffa_catalog","arguments":{}}}',
          '{"jsonrpc":"2.0","id":4,"method":"no/such/method","params":{}}',
        ], expected: 4);

        final initialize = jsonDecode(replies[0]) as Map<String, Object?>;
        expect(initialize['jsonrpc'], '2.0');
        expect(initialize['id'], 1);
        final handshake = initialize['result'] as Map<String, Object?>;
        expect(handshake['protocolVersion'], isA<String>());
        expect(handshake['serverInfo'], isA<Map<String, Object?>>());

        final listed = jsonDecode(replies[1]) as Map<String, Object?>;
        final tools =
            ((listed['result'] as Map<String, Object?>)['tools'] as List)
                .cast<Map<String, Object?>>();
        expect(tools.map((tool) => tool['name']), contains('zuraffa_catalog'));

        final called = jsonDecode(replies[2]) as Map<String, Object?>;
        final result = called['result'] as Map<String, Object?>;
        final content = (result['content'] as List).single as Map;
        final catalog = jsonDecode(content['text'] as String);
        expect(catalog, isA<Map<String, Object?>>());

        final unknown = jsonDecode(replies[3]) as Map<String, Object?>;
        expect((unknown['error'] as Map<String, Object?>)['code'], -32601);
      },
      timeout: const Timeout(Duration(minutes: 4)),
    );
  });
}

/// Drives `zfa mcp` as a real process, one JSON-RPC message per line.
///
/// The in-process tests above never cross the entrypoint, so this is the
/// positive control: it pins that the binary wires [serve] to real stdin and
/// stdout and that a client sees the replies it expects.
Future<List<String>> _runMcpEntrypoint(
  List<String> requests, {
  required int expected,
}) async {
  final process = await Process.start(Platform.resolvedExecutable, [
    'run',
    p.join('bin', 'zfa.dart'),
    'mcp',
  ], workingDirectory: p.current);
  final replies = <String>[];
  final stderrLines = <String>[];
  final answered = Completer<void>();
  final stdoutSubscription = process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen((line) {
        replies.add(line);
        if (replies.length >= expected && !answered.isCompleted) {
          answered.complete();
        }
      });
  final stderrSubscription = process.stderr
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen(stderrLines.add);

  for (final request in requests) {
    process.stdin.writeln(request);
  }

  // Closing stdin ends the server's `await for` loop, so the process exits on
  // its own instead of needing a signal.
  await process.stdin.close();
  try {
    await answered.future.timeout(const Duration(minutes: 3));
  } on TimeoutException {
    fail(
      'bin/zfa.dart mcp answered ${replies.length} of $expected messages; '
      'stderr: ${stderrLines.join(' | ')}',
    );
  } finally {
    process.kill();
    await process.exitCode;
    await stdoutSubscription.cancel();
    await stderrSubscription.cancel();
  }

  expect(
    stderrLines.where((line) => line.contains('Unhandled exception')),
    isEmpty,
  );
  return replies;
}

/// An [IOSink] that keeps what the server wrote, byte for byte.
///
/// Every member is implemented rather than answered by `noSuchMethod`: [serve]
/// uses `writeln` today, and the day it uses something else the analyzer names
/// the gap here instead of the test dying at runtime on a `null` returned for a
/// non-nullable member.
class _CaptureSink implements IOSink {
  final StringBuffer _buffer = StringBuffer();

  String get text => _buffer.toString();

  List<int> get bytes => utf8.encode(text);

  @override
  Encoding get encoding => utf8;

  @override
  set encoding(Encoding value) {
    if (value != utf8) {
      throw UnsupportedError('the capture sink records UTF-8 only');
    }
  }

  @override
  void add(List<int> data) => _buffer.write(utf8.decode(data));

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    throw UnsupportedError('the capture sink does not expect an error: $error');
  }

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      add(chunk);
    }
  }

  @override
  void write(Object? object) => _buffer.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _buffer.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _buffer.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> get done => Future<void>.value();
}

/// A registry whose every enumeration throws, so a tool handler fails the way
/// an unexpected runtime error does — not the way a validation miss does.
class _ExplodingRegistry extends PluginRegistry {
  @override
  List<ZuraffaCodegenPlugin> get plugins =>
      throw StateError('registry exploded');
}

/// A VM connection that records whether the server released it.
final class _ClosingVm implements XrayVmConnection {
  bool closed = false;

  @override
  Future<List<XrayVmLibrary>> libraries() async => const <XrayVmLibrary>[];

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async => throw UnsupportedError('no evaluate in this fake');

  @override
  Future<void> close() async {
    closed = true;
  }
}
