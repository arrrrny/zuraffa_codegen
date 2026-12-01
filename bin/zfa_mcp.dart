/// The `zuraffa_catalog` MCP server entrypoint (issue #60).
///
/// Speaks JSON-RPC 2.0 over stdio so an MCP client discovers the generator's
/// full symbol set through the `zuraffa_catalog` tool.
library;

import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

Future<void> main() => serve();
