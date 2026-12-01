/// The `zuraffa_catalog` MCP server entrypoint (issue #60).
///
/// Speaks JSON-RPC 2.0 over stdio so an MCP client discovers the generator's
/// full symbol set through the `zuraffa_catalog` tool.
///
/// Pass `--vm-service <uri>` (or set `VM_SERVICE_URL`) with the URI a running
/// app printed to add the two X-Ray tools — `xray_query_store` and
/// `xray_dispatch_intent` — which query that app's live `ZfaStore` records and
/// dispatch its intents (issue #63).
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/mcp/vm_service_xray_connection.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

Future<void> main(List<String> args) async {
  final dartUri = xrayDartUriFromArgs(args, env: Platform.environment);
  final xray = dartUri == null
      ? null
      : XrayVmBridge(connection: VmServiceXrayConnection(dartUri: dartUri));
  await serve(xray: xray);
}
