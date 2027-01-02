/// The `zfa` CLI entrypoint.
///
/// Wires the subcommands into a [CliRunner] and maps the result onto the
/// process exit code. The `catalog` command is the agent-discoverability
/// surface (issue #60): `zfa catalog --json` prints the full symbol set.
library;

import 'dart:io';

import 'package:stack_trace/stack_trace.dart';
import 'package:zuraffa_codegen/src/cli/app_command.dart';
import 'package:zuraffa_codegen/src/cli/build_command.dart';
import 'package:zuraffa_codegen/src/cli/catalog_command.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/entity_command.dart';
import 'package:zuraffa_codegen/src/cli/graphql_command.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';
import 'package:zuraffa_codegen/src/cli/mcp_command.dart';
import 'package:zuraffa_codegen/src/cli/plugin_command.dart';
import 'package:zuraffa_codegen/src/cli/tdd_command.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';
import 'package:zuraffa_codegen/src/commands/audit_command.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';
import 'package:zuraffa_codegen/src/commands/migrate_command.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/src/commands/self_host_command.dart';
import 'package:zuraffa_codegen/src/commands/test_command.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';

Future<void> main(List<String> argv) async {
  final runner = CliRunner.withVersionFlag()
    ..add(catalogCommand(registry: zfaDefaultRegistry()))
    ..add(selfHostCommand())
    ..add(appCommand())
    ..add(entityCommand())
    ..add(graphqlCommand())
    ..add(makeCommand())
    ..add(mcpCommand())
    ..add(pluginCommand())
    ..add(initCommand())
    ..add(verifyCommand())
    ..add(tddCommand())
    ..add(proofCommand())
    ..add(doctorCommand())
    ..add(auditCommand())
    ..add(migrateCommand())
    ..add(testCommand())
    ..add(buildCommand());
  // Chain.capture links each async cause to the site that awaited it, so the
  // runner's one error funnel can report a causal chain instead of a bare
  // root-frame trace (issue #164).
  exitCode = await Chain.capture(() => runner.run(argv));
}
