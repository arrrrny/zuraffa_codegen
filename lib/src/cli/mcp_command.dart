/// The `zfa mcp` subcommand: serve the MCP tool surface over stdio.
///
/// This is the one MCP entrypoint: [ZfaMcpServer] merges the generator's own
/// catalog/durable/X-Ray tools with the capability groups (architecture,
/// code emission, proof/mutation, the full live X-Ray set), so an MCP client
/// launches `zfa mcp` instead of picking between two server binaries.
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/mcp/vm_service_xray_connection.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_transports.dart';
import 'package:zuraffa_codegen/src/mcp/zfa_mcp_server.dart';

import 'cli_runner.dart';

/// Builds the `mcp` command.
///
/// `--vm-service <uri>` (or `VM_SERVICE_URL`) attaches the live X-Ray tools;
/// without one every static tool still serves and the X-Ray tools answer an
/// actionable `isError`. [input], [output], [environment] and [connect] are the
/// test seams: production reads the process's stdin, stdout and environment
/// and opens a real VM service socket.
CliCommand mcpCommand({
  Stream<List<int>>? input,
  IOSink? output,
  Map<String, String>? environment,
  XrayVmConnection Function({required String dartUri})? connect,
}) => CliCommand(
  name: 'mcp',
  usage: 'serve the MCP tool surface over stdio (JSON-RPC 2.0)',
  configure: (parser) => parser.addOption(
    'vm-service',
    help: 'the VM service URI a running app printed (or set VM_SERVICE_URL)',
  ),
  execute: (results, context) async {
    final env = environment ?? Platform.environment;
    final option = results['vm-service'] as String?;
    final dartUri = option == null || option.trim().isEmpty
        ? xrayDartUriFromArgs(const [], env: env)
        : xrayDartUriFromArgs(['--vm-service', option], env: env);
    final openConnection = connect ?? VmServiceXrayConnection.new;
    final xray = dartUri == null
        ? null
        : XrayVmBridge(connection: openConnection(dartUri: dartUri));
    await serve(
      input: input,
      output: output,
      xray: xray,
      workingDirectory: context.cwd == null ? null : Directory(context.cwd!),
    );
    return 0;
  },
);
