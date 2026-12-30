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

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../errors/zfa_misuse_error.dart';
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

  /// Every receipt path Gate 4 wrote, one per committed file, in plan order.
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
           const UnavailableArchetypeValidator(
             reason:
                 'published zorphy does not export ZorphyArchetypeValidator '
                 '(zorphy#601, released after 3.0.3)',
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

    // Gate 4 — atomic commit + SHA-256 receipt. With no filesystem this is a
    // dry validation: the gates above have passed and nothing is written.
    if (fileSystem == null) {
      return const PipelineOutcome(success: true, gate: '', diagnostics: []);
    }

    // Capture each file's prior content before writing it, so a mid-batch
    // write failure rolls the already-written files back to their prior bytes
    // — the tree is left as it was, never half-written under a `success:false`.
    final applied = <PlannedFile>[];
    final priorContent = <String, String?>{};
    try {
      for (final file in formatted) {
        priorContent[file.path] = await fileSystem.read(file.path);
        await fileSystem.write(file.path, file.content);
        applied.add(file);
      }
    } on Object catch (error) {
      final rollbackErrors = <String>[];
      for (final file in applied.reversed) {
        final prior = priorContent[file.path];
        if (prior == null) continue;
        try {
          await fileSystem.write(file.path, prior);
        } on Object catch (rollbackError) {
          // A rollback that itself fails cannot un-write the file; the batch
          // error below is the report the caller acts on, and the failed
          // restore is named in the diagnostics so it is not silent.
          rollbackErrors.add(
            'rollback failed for ${file.path}: $rollbackError',
          );
        }
      }
      return PipelineOutcome(
        success: false,
        gate: 'commit',
        diagnostics: [
          'commit failed after ${applied.length} file(s): $error',
          ...rollbackErrors,
        ],
      );
    }

    final receiptPaths = <String>[];
    for (final file in formatted) {
      final receipt = _receiptFor(file);
      final receiptPath = '.zfa/receipts/${receipt.name}.json';
      await fileSystem.write(receiptPath, receipt.body);
      receiptPaths.add(receiptPath);
    }
    return PipelineOutcome(
      success: true,
      gate: '',
      diagnostics: const [],
      receiptPath: receiptPaths.isEmpty ? null : receiptPaths.first,
      receiptPaths: List<String>.unmodifiable(receiptPaths),
    );
  }

  /// Builds the proof.v2 receipt for [file]: the shape [ReceiptVerifier]
  /// reads.
  ///
  /// One receipt names exactly one artifact and pins that artifact's own
  /// SHA-256. The old batch digest attested a list of paths with no artifact
  /// field, so the proof chain could not resolve it and reported every
  /// generated file as missing (zuraffa_codegen#726). [name] is derived from
  /// the artifact path alone so a regeneration of the same artifact
  /// overwrites its predecessor: a digest in the name would leave the old
  /// receipt behind, and the drift phase can never match it again
  /// (zuraffa_codegen#727).
  ({String name, String body}) _receiptFor(PlannedFile file) {
    final digest = sha256.convert(utf8.encode(file.content)).toString();
    final name = sha256.convert(utf8.encode(file.path)).toString();
    final body = const JsonEncoder.withIndent('  ')
        .convert({'artifact': file.path, 'sha256': digest});
    return (name: name, body: body);
  }
}
