/// `record_mcp_session` — re-records the MCP stdio golden the protocol suite
/// compares against.
///
/// `test/mcp/zfa_mcp_server_protocol_test.dart` replays
/// `test/mcp/fixtures/recorded_mcp_session.jsonl` through `serve` and asserts
/// the replies are byte-identical to `recorded_mcp_session.replies.txt`. That
/// is the strong check — it turns "no reply bytes changed" from a claim into a
/// test — but the fixture was hand-captured, so an intentional reply change
/// had no documented way back.
///
/// This is that way. Run it from the package root when a reply is *meant* to
/// change, then read the diff before committing it:
///
///   dart run tool/record_mcp_session.dart
///   git diff -- test/mcp/fixtures/recorded_mcp_session.replies.txt
///
/// The exchange itself (`recorded_mcp_session.jsonl`) is the input and is
/// never rewritten: only the replies are regenerated, so a diff can only ever
/// describe what the server now answers to the same questions.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

Future<void> main(List<String> args) async {
  final fixtures = args.isNotEmpty
      ? args.first
      : p.join('test', 'mcp', 'fixtures');
  final session = File(p.join(fixtures, 'recorded_mcp_session.jsonl'));
  final replies = File(p.join(fixtures, 'recorded_mcp_session.replies.txt'));
  if (!session.existsSync()) {
    stderr.writeln('no recorded session at ${session.path}');
    exitCode = 66; // EX_NOINPUT
    return;
  }

  final sink = _BufferSink();
  await serve(
    input: Stream<List<int>>.value(session.readAsBytesSync()),
    output: sink,
    server: ZfaMcpServer(),
  );
  await sink.close();

  // Written verbatim, with no trailing decoration: the test compares bytes, so
  // anything this script adds would show up as a phantom reply diff.
  replies.writeAsStringSync(sink.text);
  stdout.writeln('wrote ${replies.path} (${sink.text.length} bytes)');
}

/// An [IOSink] that keeps what the server wrote, byte for byte.
///
/// Every member is implemented rather than left to `noSuchMethod`: when [serve]
/// starts using one this sink does not handle, the analyzer says so, instead of
/// the recorder failing at runtime on a `null` for a non-nullable member.
class _BufferSink implements IOSink {
  final List<String> _chunks = <String>[];

  String get text => _chunks.join();

  @override
  Encoding get encoding => utf8;

  @override
  set encoding(Encoding value) {
    if (value != utf8) {
      throw UnsupportedError('the recorder captures UTF-8 only');
    }
  }

  @override
  void add(List<int> data) => _chunks.add(utf8.decode(data));

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    throw UnsupportedError('the recorder does not expect an error: $error');
  }

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      add(chunk);
    }
  }

  @override
  void write(Object? object) => _chunks.add('$object');

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) {
    var first = true;
    for (final object in objects) {
      if (!first) _chunks.add(separator);
      _chunks.add('$object');
      first = false;
    }
  }

  @override
  void writeCharCode(int charCode) =>
      _chunks.add(String.fromCharCode(charCode));

  @override
  void writeln([Object? object = '']) => _chunks.addAll(['$object', '\n']);

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> get done => Future<void>.value();
}
