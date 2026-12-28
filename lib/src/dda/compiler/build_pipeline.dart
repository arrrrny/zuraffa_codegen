/// The 6-stage DDA `BuildPipeline` (ZCG-008 / issue #42).
///
/// The stages are:
///   1. [AstScanner] scans the session's sources for decorators.
///   2. [PluginDiscovery] resolves the DDA plugins.
///   3. [DecoratorDispatcher] routes each node to its plugins.
///   4.–5. each plugin's `code_builder` specs are assembled into one library
///          per output file (`zfa_di.zfa.dart`, `zfa_routes.zfa.dart`,
///          `zfa_cache.zfa.dart`, `zfa_middleware.zfa.dart`).
///   6. a [GenerationTransaction] commits the batch atomically.
///
/// [plan] is pure — it stages operations and writes nothing — so a plugin can
/// contribute them to a wider run; [run] commits them through the transaction.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/generation_transaction.dart';
import 'package:zuraffa_codegen/src/core/transaction/transaction_result.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/compiler/plugin_discovery.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';

/// The staged result of a pipeline [BuildPipeline.plan]: what was scanned, how
/// it dispatched, and the file operations the commit would apply.
class BuildPlan {
  const BuildPlan({
    required this.scanned,
    required this.dispatch,
    required this.operations,
    required this.outputs,
  });

  final List<DecoratorAST> scanned;
  final DispatchResult dispatch;
  final List<FileOperation> operations;

  /// Generated file name (e.g. `zfa_di.zfa.dart`) to its emitted source.
  final Map<String, String> outputs;
}

/// The result of a full [BuildPipeline.run].
class PipelineResult {
  const PipelineResult({required this.plan, required this.commit});

  final BuildPlan plan;
  final TransactionResult commit;

  /// Whether the atomic commit succeeded.
  bool get success => commit.success;
}

/// Runs the DDA pipeline over a [GenerationContext].
class BuildPipeline {
  BuildPipeline({
    AstScanner? scanner,
    PluginDiscovery? discovery,
    this.transactionFactory,
  }) : _scanner = scanner ?? const AstScanner(),
       _discovery = discovery ?? const PluginDiscovery();

  final AstScanner _scanner;
  final PluginDiscovery _discovery;
  final GenerationTransaction Function()? transactionFactory;

  /// Stages every output operation without writing.
  Future<BuildPlan> plan(GenerationContext context) async {
    final scanned = await _scanner.scanDirectory(
      context.fileSystem,
      context.outputDir,
    );
    final plugins = _discovery.discover(
      fileSystem: context.fileSystem,
      coreVersion: context.lockedCoreVersion,
    );
    // The scanner's origins are the backend's own paths (absolute under a
    // rooted filesystem), so the directory they are made relative to must be
    // resolved the same way. Operation paths stay session-relative.
    final dispatch = DecoratorDispatcher(plugins).dispatch(
      scanned,
      outputDir: context.fileSystem.resolve(context.outputDir),
    );
    final outputs = _assemble(dispatch);
    final operations = <FileOperation>[
      for (final entry in outputs.entries)
        FileOperation.create(
          path: '${context.outputDir}/${entry.key}',
          content: entry.value,
          force: context.force,
        ),
      // Companion operations (e.g. an annotated-library append a same-library
      // shim needs) commit with the outputs in the same atomic transaction
      // (issue #1760).
      ...dispatch.companionOperations,
    ];
    return BuildPlan(
      scanned: scanned,
      dispatch: dispatch,
      operations: operations,
      outputs: outputs,
    );
  }

  /// Stages and then commits the batch atomically.
  Future<PipelineResult> run(GenerationContext context) async {
    final plan = await this.plan(context);
    final transaction =
        transactionFactory?.call() ??
        GenerationTransaction(extensionPlanner: ReceiptWriter.plan);
    for (final operation in plan.operations) {
      transaction.add(operation);
    }
    final commit = await transaction.commit(context.fileSystem);
    return PipelineResult(plan: plan, commit: commit);
  }

  /// Groups the dispatched specs into one `code_builder` library per file.
  ///
  /// Iterates the dispatched files, not the plugin list: a plugin that emits
  /// one file per annotated declaration produces file keys the plugin's own
  /// [DdaPlugin.outputFile] never names.
  Map<String, String> _assemble(DispatchResult dispatch) {
    final specsByFile = <String, List<Spec>>{};
    final headersByFile = <String, Set<String>>{};
    final importsByFile = <String, Set<String>>{};
    for (final result in dispatch.results) {
      specsByFile
          .putIfAbsent(result.outputFile, () => <Spec>[])
          .add(result.spec);
      final header = result.header;
      if (header != null) {
        headersByFile
            .putIfAbsent(result.outputFile, () => <String>{})
            .add(header);
      }
      importsByFile
          .putIfAbsent(result.outputFile, () => <String>{})
          .addAll(result.imports);
    }
    final outputs = <String, String>{};
    for (final entry in specsByFile.entries) {
      // Sorted so the same inputs assemble byte-identical directives.
      final imports =
          (importsByFile[entry.key] ?? const <String>{})
              .where((uri) => uri.isNotEmpty)
              .toList()
            ..sort();
      final library = Library(
        (b) => b
          ..comments.addAll(headersByFile[entry.key] ?? const <String>{})
          ..directives.addAll(imports.map(Directive.import))
          ..body.addAll(entry.value),
      );
      outputs[entry.key] = CodeBuilderFactory.emit(library);
    }
    return outputs;
  }
}
