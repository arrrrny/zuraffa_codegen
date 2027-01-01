/// The five-gate pre-commit pipeline (zuraffa_codegen#126).
///
/// Nothing between `Plugin.plan(ctx)` and the disk refused bad output: an
/// empty plan reported success, a structurally invalid archetype reached the
/// tree, unformatted Dart was written, and a non-compiling slice was only
/// discovered downstream. This library is the one funnel every write path
/// runs through:
///
///   Gate 1  non-empty plan      — fail closed unless the plugin opts in
///   Gate 2  archetype check     — [ArchetypeValidator] on every `@Zorphy*` file
///   Gate 3  AST + format        — [SourceFormatter] (DartFormatterSeam)
///   Gate 4  atomic commit       — write all-or-nothing + per-artifact
///                                 proof.v2 SHA-256 receipt
///   Gate 5  compile smoke       — `make --check` / CI, never the write path
///
/// Gates 1–4 run here; Gate 5 is the `make --check` sandbox
/// (`lib/src/make/check_sandbox.dart`), deliberately kept out of the write
/// path because it costs a `build_runner` compile.
library;

import '../context/file_system.dart';
import '../errors/zfa_misuse_error.dart';
import '../../proof/receipt_verifier.dart';
import '../../version.dart';
import 'file_operation.dart';
import 'generation_transaction.dart';
import 'source_formatter.dart';

/// One file a plugin wants written, before it is staged as a [FileOperation].
class PlannedFile {
  const PlannedFile({required this.path, required this.content});

  final String path;
  final String content;
}

/// The batch one plugin planned: its files plus the empty-plan opt-in.
class PlanBatch {
  const PlanBatch({
    required this.pluginLabel,
    required this.operations,
    this.allowEmptyReason,
  });

  /// The plugin's stable label, for the run report.
  final String pluginLabel;

  /// The files the plugin wants written.
  final List<PlannedFile> operations;

  /// The reason this plugin legitimately emits nothing (per-plugin opt-in).
  /// When non-null, Gate 1 is satisfied for an empty batch and the reason
  /// lands in the run report.
  final String? allowEmptyReason;
}

/// One problem Gate 2 found in an archetype source file.
class ArchetypeDiagnostic {
  const ArchetypeDiagnostic({
    required this.code,
    required this.message,
    required this.fixHint,
  });

  final String code;
  final String message;
  final String fixHint;
}

/// The Gate 2 seam. The real implementation wraps zorphy's
/// `ZorphyArchetypeValidator` (zorphy#601); tests substitute a fake.
abstract class ArchetypeValidator {
  /// Whether the underlying validator is available on this zorphy version.
  ///
  /// A `false` here fails Gate 2 closed: an archetype that cannot be checked
  /// must not reach the disk (zorphy#601 / zuraffa_codegen#126).
  bool get available;

  /// Every diagnostic [validate] found in [source], in source order.
  List<ArchetypeDiagnostic> validate(String source, {required String path});
}

/// The fail-closed [ArchetypeValidator] used when the zorphy validator is not
/// importable (e.g. zorphy 3.0.3 predates #601). It reports itself unavailable
/// and names the missing dependency so Gate 2 refuses the batch with an
/// actionable reason instead of silently skipping archetype validation.
class UnavailableArchetypeValidator implements ArchetypeValidator {
  const UnavailableArchetypeValidator({required this.reason});

  /// Why the real validator could not be loaded (the missing version).
  final String reason;

  @override
  bool get available => false;

  @override
  List<ArchetypeDiagnostic> validate(String source, {required String path}) =>
      throw StateError('ZorphyArchetypeValidator unavailable: $reason');
}

/// The minimal filesystem the pipeline needs, so the gates are testable
/// without a temp directory.
abstract class PipelineFileSystem {
  Future<String?> read(String path);
  Future<void> write(String path, String content);

  /// Deletes [path]. Deleting a path that does not exist is not an error, so
  /// rolling back a create that never landed is a no-op rather than a failure
  /// (zuraffa_codegen#2073).
  Future<void> delete(String path);
}

/// The outcome of one pipeline run.
class PipelineOutcome {
  const PipelineOutcome({
    required this.success,
    required this.gate,
    required this.diagnostics,
    this.emptyPlanReason,
    this.receiptPath,
    this.receiptPaths = const <String>[],
  });

  /// Whether every gate passed and the batch committed.
  final bool success;

  /// The gate that failed (`''` when all passed).
  final String gate;

  /// Run-report lines: the empty-plan reason, archetype diagnostics, errors.
  final List<String> diagnostics;

  /// The opt-in reason, when an empty plan was allowed through.
  final String? emptyPlanReason;

  /// The first receipt path Gate 4 wrote, on success.
  final String? receiptPath;

  /// Every receipt path Gate 4 wrote, one per generated (.zfa.dart) artifact, in plan order.
  final List<String> receiptPaths;
}

/// A [ZfaMisuseError] for a 0-op plan with no opt-in (Gate 1).
class EmptyPlanException extends ZfaMisuseError {
  EmptyPlanException({required String pluginLabel})
    : super(
        'plugin "$pluginLabel" planned no operations',
        fixHint:
            'emit at least one file, or declare allowEmptyReason with a reason '
            'if this plugin can legitimately emit nothing',
      );
}

/// Runs Gates 1–4 over a [PlanBatch].
class PreCommitPipeline {
  PreCommitPipeline({
    this.formatter = const DartFormatterSeam(),
    ArchetypeValidator? archetypeValidator,
  }) : _archetypeValidator =
           archetypeValidator ??
           UnavailableArchetypeValidator(
             reason:
                 'published zorphy does not export ZorphyArchetypeValidator '
                 '(zorphy#601; this repo resolves zorphy $packageZorphyConstraint)',
           );

  final SourceFormatter formatter;
  final ArchetypeValidator _archetypeValidator;

  /// Runs the gates. Gate 1 throws [EmptyPlanException] (a typed misuse) so a
  /// caller that does not catch it surfaces the actionable fix line; the
  /// remaining gates return a [PipelineOutcome] carrying the failing gate.
  Future<PipelineOutcome> run({
    required PlanBatch plan,
    PipelineFileSystem? fileSystem,
  }) async {
    // Gate 1 — non-empty plan.
    if (plan.operations.isEmpty) {
      if (plan.allowEmptyReason == null) {
        throw EmptyPlanException(pluginLabel: plan.pluginLabel);
      }
      return PipelineOutcome(
        success: true,
        gate: '',
        diagnostics: [
          'plugin "${plan.pluginLabel}" emitted nothing: '
              '${plan.allowEmptyReason}',
        ],
        emptyPlanReason: plan.allowEmptyReason,
      );
    }

    // Gate 2 — archetype validation.
    if (!_archetypeValidator.available) {
      return PipelineOutcome(
        success: false,
        gate: 'archetype',
        diagnostics: [
          'archetype validation skipped — ZorphyArchetypeValidator '
              'unavailable; a file that declares a @Zorphy* archetype must not be '
              'written unchecked',
        ],
      );
    }
    for (final file in plan.operations) {
      for (final diagnostic in _archetypeValidator.validate(
        file.content,
        path: file.path,
      )) {
        return PipelineOutcome(
          success: false,
          gate: 'archetype',
          diagnostics: [
            '${file.path}: ${diagnostic.code} — ${diagnostic.message} '
                '(fix: ${diagnostic.fixHint})',
          ],
        );
      }
    }

    // Gate 3 — format every `.dart` payload before any write. A parse failure
    // fails closed as a `format` outcome, never an escaped exception.
    final formatted = <PlannedFile>[];
    try {
      for (final file in plan.operations) {
        final content = file.path.endsWith('.dart')
            ? formatter.formatDart(file.content, path: file.path)
            : file.content;
        formatted.add(PlannedFile(path: file.path, content: content));
      }
    } on Object catch (error) {
      return PipelineOutcome(
        success: false,
        gate: 'format',
        diagnostics: ['format failed: $error'],
      );
    }

    // Gate 4 — atomic commit through [GenerationTransaction]. The receipt
    // writer rides in as an extension planner, so receipts join the same
    // all-or-nothing scope: a receipt failure rolls the artifacts back too,
    // and a mid-batch failure deletes creates and restores updates. The
    // hand-rolled rollback and `_receiptFor` are gone (zuraffa_codegen#2073).
    if (fileSystem == null) {
      return const PipelineOutcome(success: true, gate: '', diagnostics: []);
    }

    final operations = <FileOperation>[];
    for (final file in formatted) {
      final prior = await fileSystem.read(file.path);
      operations.add(
        prior == null
            ? FileOperation.create(path: file.path, content: file.content)
            : FileOperation.update(
                path: file.path,
                content: file.content,
                previousContent: prior,
              ),
      );
    }

    final transaction = GenerationTransaction(
      extensionPlanner: ReceiptWriter.plan,
    );
    for (final operation in operations) {
      transaction.add(operation);
    }
    final result = await transaction.commit(
      _PipelineFileSystemAdapter(fileSystem),
    );
    if (!result.success) {
      return PipelineOutcome(
        success: false,
        gate: 'commit',
        diagnostics: result.errors,
      );
    }

    final receiptPaths = formatted
        .where(
          (file) => file.path.endsWith(ReceiptWriter.generatedArtifactSuffix),
        )
        .map((file) => ReceiptWriter.receiptPathFor(file.path))
        .toList();
    return PipelineOutcome(
      success: true,
      gate: '',
      diagnostics: const [],
      receiptPath: receiptPaths.isEmpty ? null : receiptPaths.first,
      receiptPaths: List<String>.unmodifiable(receiptPaths),
    );
  }
}

/// Adapts the pipeline's async [PipelineFileSystem] seam to the repo [FileSystem]
/// that [GenerationTransaction] commits through. Only the async
/// read/write/exists/delete surface is supported — the transaction and the
/// conflict detector touch exactly those on the commit path; the synchronous
/// and listing members throw rather than silently disagree with the tree.
class _PipelineFileSystemAdapter implements FileSystem {
  _PipelineFileSystemAdapter(this._inner);

  final PipelineFileSystem _inner;

  @override
  String? get projectRoot => null;

  @override
  Future<String> read(String path) async {
    final content = await _inner.read(path);
    if (content == null) {
      throw StateError('read: missing file "$path"');
    }
    return content;
  }

  @override
  String readSync(String path) =>
      throw UnsupportedError('readSync is not supported by the pipeline seam');

  @override
  Future<void> write(String path, String content) =>
      _inner.write(path, content);

  @override
  Future<void> delete(String path) => _inner.delete(path);

  @override
  Future<bool> exists(String path) async => await _inner.read(path) != null;

  @override
  bool existsSync(String path) => throw UnsupportedError(
    'existsSync is not supported by the pipeline seam',
  );

  @override
  Future<void> createDir(String path, {bool recursive = false}) =>
      throw UnsupportedError('createDir is not supported by the pipeline seam');

  @override
  bool isDirectorySync(String path) => throw UnsupportedError(
    'isDirectorySync is not supported by the pipeline seam',
  );

  @override
  Future<List<String>> list(String path, {bool recursive = false}) async =>
      throw UnsupportedError('list is not supported by the pipeline seam');

  @override
  List<String> listSync(String path, {bool recursive = false}) =>
      throw UnsupportedError('listSync is not supported by the pipeline seam');

  @override
  String resolve(String path) => path;
}
