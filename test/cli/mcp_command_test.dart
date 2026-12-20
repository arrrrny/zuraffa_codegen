import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/mcp_command.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  late StringBuffer out;
  late StringBuffer err;

  setUp(() {
    out = StringBuffer();
    err = StringBuffer();
  });

  test('serves an empty session and exits 0', () async {
    final sink = _CaptureSink();
    addTearDown(sink.close);
    final runner = CliRunner()
      ..add(
        mcpCommand(
          input: Stream<List<int>>.empty(),
          output: sink,
          environment: const {},
        ),
      );

    final code = await runner.run(['mcp'], out: out, err: err);

    expect(code, 0);
    expect(sink.text, isEmpty);
  });

  test('answers one request line over the injected transport', () async {
    final sink = _CaptureSink();
    addTearDown(sink.close);
    final runner = CliRunner()
      ..add(
        mcpCommand(
          input: Stream<List<int>>.value(
            utf8.encode(
              '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}\n',
            ),
          ),
          output: sink,
          environment: const {},
        ),
      );

    final code = await runner.run(['mcp'], out: out, err: err);

    expect(code, 0);
    expect(sink.text, contains('zuraffa_catalog'));
    expect(sink.text, contains('zfa_mutation_gate'));
  });

  test('describes itself in the command tree', () {
    final command = mcpCommand();

    expect(command.name, 'mcp');
    expect(command.usage, contains('MCP'));
  });

  test(
    '--vm-service opens the X-Ray bridge and closes it on shutdown',
    () async {
      final connection = _ClosingVm();
      String? opened;
      final runner = CliRunner()
        ..add(
          mcpCommand(
            input: Stream<List<int>>.empty(),
            output: _CaptureSink(),
            environment: const {},
            connect: ({required String dartUri}) {
              opened = dartUri;
              return connection;
            },
          ),
        );

      final code = await runner.run(
        ['mcp', '--vm-service', 'http://127.0.0.1:8181/abc=/'],
        out: out,
        err: err,
      );

      expect(code, 0);
      expect(opened, 'http://127.0.0.1:8181/abc=/');
      expect(connection.closed, isTrue);
    },
  );

  test('VM_SERVICE_URL is the fallback when the flag is absent', () async {
    final connection = _ClosingVm();
    String? opened;
    final runner = CliRunner()
      ..add(
        mcpCommand(
          input: Stream<List<int>>.empty(),
          output: _CaptureSink(),
          environment: const {'VM_SERVICE_URL': 'http://env/abc=/'},
          connect: ({required String dartUri}) {
            opened = dartUri;
            return connection;
          },
        ),
      );

    final code = await runner.run(['mcp'], out: out, err: err);

    expect(code, 0);
    expect(opened, 'http://env/abc=/');
    expect(connection.closed, isTrue);
  });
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

/// An [IOSink] that keeps what the server wrote.
final class _CaptureSink implements IOSink {
  final StringBuffer _buffer = StringBuffer();

  String get text => _buffer.toString();

  @override
  Encoding encoding = utf8;

  @override
  void add(List<int> data) {}

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> get done => Future<void>.value();

  @override
  Future<void> flush() async {}

  @override
  void write(Object? object) => _buffer.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _buffer.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _buffer.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);
}
