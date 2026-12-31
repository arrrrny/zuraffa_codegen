/// The MCP durable-runtime tool handlers: generate a use case, generate a
/// bootstrap, and run the proof chain.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): each handler is a
/// request/response adapter over an emitter or the proof runner, and takes the
/// working directory instead of reaching for server state.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/builder/factories/bootstrap_ast_emitter.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/bootstrap_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_output_writer.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_spec_parsers.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_support.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// The durable-runtime tools the MCP server serves itself.
final class McpDurableTools {
  /// Creates the tool group writing output under [workingDirectory].
  const McpDurableTools({required this.workingDirectory});

  /// The directory a relative `outputPath` / `projectPath` resolves against.
  final Directory workingDirectory;

  /// Answers `zfa_generate_usecase`: the source a [UseCaseEmissionSpec] emits.
  ///
  /// A durable spec with a non-deterministic identity is refused with the
  /// emitter's `ZFA009` finding; a structurally unusable spec is an
  /// `invalid_usecase_spec`, and a missing required argument an
  /// `invalid_arguments`.
  Future<Map<String, Object?>> generateUseCase(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = McpToolArguments.mapOf(rawArguments);
    try {
      final spec = McpSpecParsers.useCaseSpec(args);
      final code = UseCaseAstEmitter().emit(spec);
      final written = await McpOutputWriter(workingDirectory)
          .writeIfRequested(args, code);
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.structured(<String, Object?>{
          'className': spec.resolvedClassName,
          'isDurable': spec.isDurable,
          if (spec.isDurable) ...<String, Object?>{
            'taskName': spec.resolvedTaskName,
            'taskVersion': spec.taskVersion,
            'registryHelperName': spec.resolvedRegistryHelperName,
          },
          'writtenPath': ?written,
          'code': code,
        }),
      );
    } on UseCaseEmissionException catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.failure(<String, Object?>{
          'code': error.code,
          'message': error.message,
          'fixHint': error.fixHint,
          'diagnostics': <Object?>[
            for (final diagnostic in error.diagnostics) diagnostic.toJson(),
          ],
        }),
      );
    } on ArgumentError catch (error) {
      final missingRequired = const <String>{
        'name',
        'inputType',
        'outputType',
      }.where((key) => McpToolArguments.isMissing(args[key]));
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.failure(<String, Object?>{
          'code': missingRequired.isEmpty
              ? 'invalid_usecase_spec'
              : 'invalid_arguments',
          'message': error.message,
          'fixHint':
              '--> fix: pass a PascalCase name, an inputType and an '
              'outputType; dependencies name interfaces, never `*Impl`.',
        }),
      );
    }
  }

  /// Answers `zfa_generate_bootstrap`: the `AppBootstrap` a [BootstrapSpec]
  /// emits, optionally with its storage backend's source prepended.
  Future<Map<String, Object?>> generateBootstrap(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = McpToolArguments.mapOf(rawArguments);
    try {
      final className = args['className'] == null
          ? 'AppBootstrap'
          : McpToolArguments.requiredString(args, 'className');
      final backendName = args['backend'] == null
          ? 'sqlite'
          : McpToolArguments.requiredString(args, 'backend');
      final backend = switch (backendName) {
        'sqlite' => BootstrapStorageBackend.sqlite,
        'jsonl' => BootstrapStorageBackend.jsonl,
        'in_memory' || 'inMemory' => BootstrapStorageBackend.inMemory,
        _ => throw FormatException(
          'unsupported backend "$backendName"',
          backendName,
        ),
      };
      final spec = BootstrapSpec(
        className: className,
        backend: backend,
        embedStorage: McpToolArguments.optionalBool(args, 'embedStorage'),
        imports: McpToolArguments.stringList(args, 'imports'),
        tasks: <BootstrapTaskRegistrationSpec>[
          for (final entry in McpToolArguments.listOf(args['tasks']))
            BootstrapTaskRegistrationSpec(
              taskName: McpToolArguments.requiredString(
                McpToolArguments.mapOf(entry),
                'taskName',
              ),
              // A task named `OrderCheckout` registers `OrderCheckoutUseCase`
              // unless the caller names another durable use case type.
              useCaseType:
                  McpToolArguments.optionalString(
                    McpToolArguments.mapOf(entry),
                    'useCaseType',
                  ) ??
                  '${McpToolArguments.requiredString(McpToolArguments.mapOf(entry), 'taskName')}UseCase',
              registerFunction: McpToolArguments.optionalString(
                McpToolArguments.mapOf(entry),
                'registerFunction',
              ),
              parameterName: McpToolArguments.optionalString(
                McpToolArguments.mapOf(entry),
                'parameterName',
              ),
            ),
        ],
      );
      final code = const BootstrapAstEmitter().emit(spec);
      final written = await McpOutputWriter(workingDirectory)
          .writeIfRequested(args, code);
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.structured(<String, Object?>{
          'className': className,
          'backend': backendName,
          'storageClassName': spec.resolvedStorageClassName,
          'embedStorage': spec.embedStorage,
          'registeredTasks': <Object?>[
            for (final task in spec.tasks) task.taskName,
          ],
          'writtenPath': ?written,
          'code': code,
        }),
      );
    } on FormatException catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.failure(<String, Object?>{
          'code': 'invalid_arguments',
          'message': error.message,
        }),
      );
    } on ArgumentError catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.failure(<String, Object?>{
          'code': 'invalid_bootstrap_spec',
          'message': error.message,
        }),
      );
    }
  }

  /// Answers `zfa_proof_check`: the `zfa proof check` chain as a report.
  ///
  /// A failing project answers `isError` with the same wire `--json` prints,
  /// so an agent reads each finding and its `--> fix:` hint in place.
  Future<Map<String, Object?>> proofCheck(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = McpToolArguments.mapOf(rawArguments);
    try {
      final strict = McpToolArguments.optionalBool(args, 'strict');
      final Object? rawProject = args['projectPath'] ?? args['project'];
      if (rawProject != null && rawProject is! String) {
        return JsonRpcEnvelope.result(
          id,
          McpToolResult.failure(<String, Object?>{
            'code': 'invalid_arguments',
            'message': '"projectPath" must be a string',
          }),
        );
      }
      final projectInput = rawProject as String? ?? workingDirectory.path;
      final projectRoot = p.normalize(
        p.absolute(workingDirectory.path, projectInput),
      );
      // Confine the project to the server's working directory: a `projectPath`
      // that escapes it is refused before the proof chain runs. A not-yet-
      // existing in-base path passes this check and falls through to
      // `project_not_found` below, so an ordinary missing directory is unchanged.
      try {
        resolveConfinedDirectory(projectRoot, baseDir: workingDirectory.path);
      } on ZfaMisuseError catch (error) {
        return JsonRpcEnvelope.result(
          id,
          McpToolResult.failure(<String, Object?>{
            'code': 'path_outside_working_directory',
            'message': error.message,
            'fixHint': error.fixHint,
          }),
        );
      }
      if (!await Directory(projectRoot).exists()) {
        return JsonRpcEnvelope.result(
          id,
          McpToolResult.failure(<String, Object?>{
            'code': 'project_not_found',
            'message': 'no directory at "$projectRoot"',
            'fixHint':
                '--> fix: pass an existing Dart/Flutter project root in '
                '`projectPath`.',
          }),
        );
      }
      final report = await ProofChainRunner(
        root: projectRoot,
        strict: strict,
      ).runReport(projectRoot: projectRoot, strict: strict);
      final wire = report.toJson();
      if (!report.passed) {
        final lines = <String>[
          for (final diagnostic in report.diagnostics) diagnostic.reportLine,
        ];
        return JsonRpcEnvelope.result(
          id,
          McpToolResult.failure(
            wire,
            text:
                'FAIL (${report.diagnostics.length} finding(s)):\n'
                '${lines.join('\n')}',
          ),
        );
      }
      return JsonRpcEnvelope.result(id, McpToolResult.structured(wire));
    } on ArgumentError catch (error) {
      // A bad-typed argument (e.g. a string `strict`) is the caller's to fix,
      // not a defect: answer the isError tool result instead of letting the
      // ArgumentError escape as -32603 Internal Error.
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.failure(<String, Object?>{
          'code': 'invalid_arguments',
          'message': error.message,
        }),
      );
    }
  }
}
