/// The `zuraffa_codegen_mcp_server` entrypoint (ZCG-012, #46).
///
/// Speaks JSON-RPC 2.0 over stdio (and the same handler over Streamable
/// HTTP/SSE via `handleHttp`) so an AI coding agent drives v8 codegen,
/// architecture inspection, `proof.v2` verification, `mutation_gate` auditing
/// and the live X-Ray VM bridge.
///
/// Pass `--vm-service <uri>` (or set `VM_SERVICE_URL`) to add the four X-Ray
/// tools — `xray_query_store`, `xray_dispatch_intent`, `xray_tree` and
/// `xray_diff` — which inspect a RUNNING app over the Dart VM service.
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/mcp/mcp_codegen_server.dart';
import 'package:zuraffa_codegen/src/mcp/vm_service_xray_connection.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

Future<void> main(List<String> args) async {
  final dartUri = xrayDartUriFromArgs(args, env: Platform.environment);
  final xray = dartUri == null
      ? null
      : XrayVmBridge(connection: VmServiceXrayConnection(dartUri: dartUri));
  await serve(xray: xray);
}
