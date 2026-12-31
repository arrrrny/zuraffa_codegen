/// The MCP transports: the stdio loop and the Streamable-HTTP/SSE POST body.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): a transport is a
/// thin adapter over [ZfaMcpServer.handleRaw], not server state.
library;

import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_codegen/src/mcp/mcp_tool_support.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

/// The stdio loop: read one JSON-RPC message per line, write one response.
///
/// A blank line is skipped. Decoding and dispatch are [ZfaMcpServer.handleRaw]'s
/// job, so stdio answers exactly what the HTTP transport answers: a parse error,
/// `-32600` for a non-object or a JSON-RPC batch, and no reply to a
/// notification (a request with no `id`). A server that throws past its own
/// dispatch answers `-32603 Internal Error` with a null id while the loop keeps
/// serving. [input] is a raw byte stream (`Stdin`); it is decoded as UTF-8 and
/// split on newlines before parsing. Malformed UTF-8 bytes are replaced, never
/// fatal: a peer sending garbage gets a `-32700` parse error and the loop keeps
/// serving the next request. [xray] is the bridge the X-Ray tools answer
/// through, and is ignored when an explicit [server] is handed in.
Future<void> serve({
  Stream<List<int>>? input,
  IOSink? output,
  ZfaMcpServer? server,
  XrayVmBridge? xray,
  Directory? workingDirectory,
}) async {
  final stdinStream = input ?? stdin;
  final theServer =
      server ?? ZfaMcpServer(xray: xray, workingDirectory: workingDirectory);
  final lines = stdinStream
      .transform(const Utf8Decoder(allowMalformed: true))
      .transform(const LineSplitter());
  try {
    await for (final line in lines) {
      final text = line.trimRight();
      if (text.isEmpty) continue;
      final Map<String, Object?>? response;
      try {
        response = await theServer.handleRaw(text);
      } on Object catch (error) {
        // Defense in depth: [ZfaMcpServer.handle] already turns a throwing
        // handler into -32603, but a server that throws past its own dispatch
        // must still not take the loop down with it. No id is attributable
        // here, so the answer carries a null one and the next line is served.
        (output ?? stdout).writeln(
          jsonEncode(
            JsonRpcEnvelope.nullIdError(
              JsonRpcError.internalError,
              'internal error: $error',
            ),
          ),
        );
        continue;
      }
      if (response == null) continue; // a notification is never answered
      (output ?? stdout).writeln(jsonEncode(response));
    }
  } finally {
    await theServer.close();
  }
}

/// Handles one Streamable-HTTP/SSE POST body, returning the JSON text to send
/// back, or `null` for a notification (an empty body MUST NOT be answered).
///
/// This is the HTTP/SSE transport's per-request handler: it carries the same
/// decode/dispatch/encode path as [serve], so the two transports answer the
/// same request with byte-identical JSON. A real server reads the request
/// body, calls this, and writes the returned text as `application/json` (or,
/// for a streaming client, one `text/event-stream` `data:` frame per
/// response).
Future<String?> handleHttp(ZfaMcpServer server, String body) async {
  if (body.trim().isEmpty) {
    // An empty body is a no POST, not an error: answer null, per this
    // function's contract ("an empty body MUST NOT be answered").
    return null;
  }
  final response = await server.handleRaw(body);
  return response == null ? null : jsonEncode(response);
}
