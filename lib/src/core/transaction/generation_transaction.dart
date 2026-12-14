/// Atomic multi-file generation: stage every operation, validate, then
/// commit all-or-nothing.
///
/// The kernel the issue asks for is deliberately small and dependency-free:
/// it owns *when* bytes reach the disk, not *how* they are produced. A
/// generator stages [FileOperation]s, the transaction formats each `.dart`
/// payload through a [SourceFormatter], checks [ConflictDetector] against
/// the live tree, and writes the batch — rolling back the already-written
/// files when any write (or any format) fails.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';

import '../../version.dart';
import 'conflict_detector.dart';
import 'file_operation.dart';
import 'source_formatter.dart';
import 'transaction_result.dart';

/// How a transaction treats generated files that disagree with the tree.
enum ConflictPolicy {
  /// Refuse the batch and report every conflicting path.
  fail,

  /// Overwrite the tree regardless of what moved since planning.
  force,
}

/// One atomic batch of [FileOperation]s.
class GenerationTransaction {
  GenerationTransaction({
    this.dryRun = false,
    this.conflictPolicy = ConflictPolicy.fail,
    SourceFormatter? formatter,
  }) : formatter = formatter ?? const DartFormatterSeam();

  /// Validate and report, but never write.
  final bool dryRun;

  /// What to do when [ConflictDetector] finds a stale plan.
  final ConflictPolicy conflictPolicy;

  /// Formats every `.dart` payload before it is written.
  final SourceFormatter formatter;

  final List<FileOperation> _operations = [];

  /// The staged operations, in plan order.
  List<FileOperation> get operations => List.unmodifiable(_operations);

  /// Where the proof chain reads receipts from, repo-relative.
  static const String receiptDirectory = '.zfa/receipts';

  /// The generated-part suffix the proof chain pairs with a receipt.
  static const String generatedArtifactSuffix = '.zfa.dart';

  /// Stages [operation] for the next [commit].
  void add(FileOperation operation) => _operations.add(operation);

  /// Formats every `.dart` payload and rejects self-conflicting batches.
  ///
  /// A conflict here is a *plan* problem (two operations on one path), which
  /// no policy can resolve — `force` covers tree drift, not an incoherent
  /// batch. Under [ConflictPolicy.force] tree drift is not reported.
  Future<TransactionResult> validate(FileSystem fileSystem) async {
    final conflicts = <String>[];
    final seen = <String>{};
    final duplicates = <String>{};
    final checkTree = conflictPolicy != ConflictPolicy.force;

    for (final operation in _operations) {
      if (!seen.add(operation.path)) {
        if (duplicates.add(operation.path)) {
          conflicts.add('${operation.path}: duplicate operation in one batch');
        }
        continue;
      }
      if (!checkTree) continue;
      final conflict = await ConflictDetector.detectConflict(
        operation,
        fileSystem,
      );
      if (conflict != null) conflicts.add('${operation.path}: $conflict');
    }

    return TransactionResult(
      success: conflicts.isEmpty,
      dryRun: dryRun,
      operations: operations,
      conflicts: List.unmodifiable(conflicts),
    );
  }

  /// Validates, formats, and writes the batch.
  ///
  /// * `dryRun` returns a successful result without touching the tree.
  /// * A validation conflict returns `success: false` with every reason.
  /// * A format failure aborts BEFORE any write — nothing to roll back.
  /// * A write failure rolls back every operation already applied, then
  ///   returns `success: false` with the failure in `errors`.
  Future<TransactionResult> commit(FileSystem fileSystem) async {
    if (dryRun) {
      return TransactionResult(
        success: true,
        dryRun: true,
        operations: operations,
        conflicts: const [],
      );
    }

    final validation = await validate(fileSystem);
    if (!validation.success) return validation;

    final List<FileOperation> pending;
    try {
      pending = await _formatAll(fileSystem);
    } on Object catch (error) {
      return TransactionResult(
        success: false,
        dryRun: false,
        operations: operations,
        errors: ['Format failed: $error'],
      );
    }

    final applied = <FileOperation>[];
    try {
      for (final operation in pending) {
        await operation.apply(fileSystem);
        applied.add(operation);
      }
      // Receipts are staged into the same batch as the artifacts they pin, so
      // a receipt write failure rolls the artifacts back with it.
      for (final receipt in await _receiptOperations(fileSystem, pending)) {
        await receipt.apply(fileSystem);
        applied.add(receipt);
      }
      return TransactionResult(
        success: true,
        dryRun: false,
        operations: operations,
        conflicts: const [],
      );
    } on Object catch (error) {
      for (final operation in applied.reversed) {
        try {
          await operation.rollback(fileSystem);
        } on Object {
          // A rollback that itself fails cannot un-write the file; the
          // batch error below is the report the caller acts on.
        }
      }
      return TransactionResult(
        success: false,
        dryRun: false,
        operations: operations,
        errors: ['Commit failed: $error'],
      );
    }
  }

  /// The receipt mutations pinning the generated artifacts in [written].
  ///
  /// `zfa proof check` pairs every `lib/**/*.zfa.dart` artifact with a
  /// `.zfa/receipts/*.json` entry carrying its `artifact` path and SHA-256;
  /// without one it reports `ZFA_RECEIPT_MISSING` (zuraffa_codegen#728). The
  /// commit is the only point where the final bytes exist, so it writes them
  /// here. A receipt is named by its artifact path's digest — one file per
  /// artifact, overwritten on regeneration — so a stale digest is never left
  /// behind to be reported as drift.
  Future<List<FileOperation>> _receiptOperations(
    FileSystem fileSystem,
    List<FileOperation> written,
  ) async {
    final receipts = <FileOperation>[];
    for (final operation in written) {
      if (!operation.path.endsWith(generatedArtifactSuffix)) continue;
      final receiptPath = _receiptPathFor(operation.path);
      final previous = await fileSystem.exists(receiptPath)
          ? await fileSystem.read(receiptPath)
          : null;
      if (operation.type == FileOperationType.delete) {
        if (previous != null) {
          receipts.add(
            FileOperation.delete(path: receiptPath, previousContent: previous),
          );
        }
        continue;
      }
      final content = operation.content;
      if (content == null) continue;
      final receipt = const JsonEncoder.withIndent('  ').convert({
        'artifact': operation.path,
        'sha256': sha256.convert(utf8.encode(content)).toString(),
        'version': packageVersion,
      });
      receipts.add(
        previous == null
            ? FileOperation.create(path: receiptPath, content: receipt)
            : FileOperation.update(
                path: receiptPath,
                content: receipt,
                previousContent: previous,
              ),
      );
    }
    return receipts;
  }

  /// One receipt path per artifact, named by the artifact path's digest.
  static String _receiptPathFor(String artifact) =>
      '$receiptDirectory/${sha256.convert(utf8.encode(artifact))}.json';

  /// Format every `.dart` payload up front so a parse error aborts the batch
  /// before the first byte is written.
  Future<List<FileOperation>> _formatAll(FileSystem fileSystem) async {
    final formatted = <FileOperation>[];
    for (final operation in _operations) {
      formatted.add(await _formatted(operation, fileSystem));
    }
    return formatted;
  }

  /// Formats [operation]'s payload, resolving it against the tree first.
  ///
  /// An `append`'s payload is only a fragment, so it is formatted on the text
  /// it resolves to — a lone `}` closing a class parses with its file, not on
  /// its own. The resolved result is carried as the update that writes it, so
  /// the plan evidence (and therefore rollback) still describes the file as it
  /// was read.
  Future<FileOperation> _formatted(
    FileOperation operation,
    FileSystem fileSystem,
  ) async {
    if (operation.type == FileOperationType.delete) return operation;
    final content = operation.content;
    if (content == null || !operation.path.endsWith('.dart')) {
      return operation;
    }

    if (operation.type == FileOperationType.append) {
      final resolved = operation.resolvedContent(
        await fileSystem.read(operation.path),
      );
      return FileOperation(
        type: FileOperationType.update,
        path: operation.path,
        content: formatter.formatDart(resolved, path: operation.path),
        previousContent: operation.previousContent,
        expectedHash: operation.expectedHash,
        existedAtPlan: operation.existedAtPlan,
        force: operation.force,
      );
    }

    return operation.withContent(
      formatter.formatDart(content, path: operation.path),
    );
  }
}
