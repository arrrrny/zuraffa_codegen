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

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/context/file_system.dart';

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

/// Plans extra mutations to stage after a batch's own writes.
///
/// The returned operations join the same all-or-nothing apply as the batch, so
/// a failure in one rolls everything back. It is how a proof-side collaborator
/// (e.g. a receipt writer) rides the transaction's atomicity without the
/// kernel knowing anything about its schema.
typedef BatchExtensionPlanner = Future<List<FileOperation>> Function(
  FileSystem fileSystem,
  List<FileOperation> written,
);

/// One atomic batch of [FileOperation]s.
class GenerationTransaction {
  GenerationTransaction({
    this.dryRun = false,
    this.conflictPolicy = ConflictPolicy.fail,
    SourceFormatter? formatter,
    this.extensionPlanner,
  }) : formatter = formatter ?? const DartFormatterSeam();

  /// Validate and report, but never write.
  final bool dryRun;

  /// What to do when [ConflictDetector] finds a stale plan.
  final ConflictPolicy conflictPolicy;

  /// Formats every `.dart` payload before it is written.
  final SourceFormatter formatter;

  /// Stages extra operations after the batch's writes, in the same rollback
  /// scope. Null means the batch is exactly what was added.
  final BatchExtensionPlanner? extensionPlanner;

  final List<FileOperation> _operations = [];

  /// The staged operations, in plan order.
  List<FileOperation> get operations => List.unmodifiable(_operations);

  /// Stages [operation] for the next [commit].
  void add(FileOperation operation) => _operations.add(operation);

  /// Validates the batch: rejects self-conflicting batches and reports tree
  /// drift per [ConflictPolicy]. It never formats or writes — [commit]
  /// formats and writes.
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
      // Normalize before the duplicate check so './lib/a.dart' and
      // 'lib/a.dart' are the same path and collide as one conflict.
      final key = p.posix.normalize(operation.path.replaceAll(r'\', '/'));
      if (!seen.add(key)) {
        if (duplicates.add(key)) {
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
  /// * `dryRun` validates and formats but never writes and never runs the
  ///   extension planner, so it reports what a commit would do.
  /// * A validation conflict returns `success: false` with every reason.
  /// * A format failure aborts BEFORE any write — nothing to roll back.
  /// * A write failure rolls back every operation already applied (restoring a
  ///   forced create's prior bytes), records any rollback failure in `errors`,
  ///   then returns `success: false` with the failures.
  Future<TransactionResult> commit(FileSystem fileSystem) async {
    final validation = await validate(fileSystem);
    if (!validation.success) return validation;

    final List<FileOperation> pending;
    try {
      pending = await _formatAll(fileSystem);
    } on Object catch (error) {
      return TransactionResult(
        success: false,
        dryRun: dryRun,
        operations: operations,
        errors: ['Format failed: $error'],
      );
    }

    if (dryRun) {
      // Validated and formatted, but nothing is written and no extension
      // planner runs — a dry run reports what a commit would do.
      return TransactionResult(
        success: true,
        dryRun: true,
        operations: pending,
        conflicts: const [],
      );
    }

    final applied = <FileOperation>[];
    try {
      for (final operation in pending) {
        final toApply = await _withCreateSnapshot(operation, fileSystem);
        await toApply.apply(fileSystem);
        applied.add(toApply);
      }
      // Extensions (e.g. proof receipts pinning the artifacts just written)
      // join the same batch, so their failure rolls the artifacts back too.
      final planner = extensionPlanner;
      if (planner != null) {
        final extensionOperations = await planner(fileSystem, pending);
        final conflicts = await _extensionConflicts(
          extensionOperations,
          pending,
          fileSystem,
        );
        if (conflicts.isNotEmpty) {
          // Nothing extension-shaped is written yet, but the batch is: roll
          // it back so the tree is exactly pre-commit, then report the
          // conflicts instead of applying a half batch.
          final rollbackErrors = <String>[];
          for (final operation in applied.reversed) {
            try {
              await operation.rollback(fileSystem);
            } on Object catch (rollbackError) {
              rollbackErrors.add(
                'rollback failed for ${operation.path}: $rollbackError',
              );
            }
          }
          return TransactionResult(
            success: false,
            dryRun: false,
            operations: pending,
            conflicts: conflicts,
            errors: [
              'extension planner rejected: ${conflicts.join('; ')}',
              ...rollbackErrors,
            ],
          );
        }
        for (final operation in extensionOperations) {
          final toApply = await _withCreateSnapshot(operation, fileSystem);
          await toApply.apply(fileSystem);
          applied.add(toApply);
        }
      }
      return TransactionResult(
        success: true,
        dryRun: false,
        operations: pending,
        conflicts: const [],
      );
    } on Object catch (error) {
      final rollbackErrors = <String>[];
      for (final operation in applied.reversed) {
        try {
          await operation.rollback(fileSystem);
        } on Object catch (rollbackError) {
          rollbackErrors.add(
            'rollback failed for ${operation.path}: $rollbackError',
          );
        }
      }
      return TransactionResult(
        success: false,
        dryRun: false,
        operations: pending,
        errors: ['Commit failed: $error', ...rollbackErrors],
      );
    }
  }

  /// Duplicate paths and stale-tree conflicts across the batch and the
  /// extension set, checked before any extension is applied.
  ///
  /// A duplicate is a plan problem (two operations on one path) no policy
  /// resolves; a stale extension fails the same [ConflictDetector] test the
  /// batch passes in [validate]. On either the caller rolls the batch back,
  /// so a conflicting extension never reaches the disk half-applied.
  Future<List<String>> _extensionConflicts(
    List<FileOperation> extensionOperations,
    List<FileOperation> batchOperations,
    FileSystem fileSystem,
  ) async {
    final conflicts = <String>[];
    final seen = <String>{};
    for (final operation in [...batchOperations, ...extensionOperations]) {
      // Normalize before the duplicate check so './lib/a.dart' and
      // 'lib/a.dart' are the same path and collide as one conflict.
      final key = p.posix.normalize(operation.path.replaceAll(r'\', '/'));
      if (!seen.add(key)) {
        conflicts.add(
          '${operation.path}: duplicate path in batch or extensions',
        );
      }
    }
    for (final operation in extensionOperations) {
      final conflict = await ConflictDetector.detectConflict(
        operation,
        fileSystem,
      );
      if (conflict != null) conflicts.add('${operation.path}: $conflict');
    }
    return conflicts;
  }

  /// Snapshots [operation]'s prior bytes when it is a create that would clobber
  /// an existing file, so the applied operation carries rollback evidence and
  /// [FileOperation.rollback] restores the file instead of deleting it.
  Future<FileOperation> _withCreateSnapshot(
    FileOperation operation,
    FileSystem fileSystem,
  ) async {
    if (operation.type != FileOperationType.create) return operation;
    if (operation.previousContent != null) {
      return operation; // already evidenced
    }
    if (!await fileSystem.exists(operation.path)) return operation;
    final priorBytes = await fileSystem.read(operation.path);
    return FileOperation(
      type: operation.type,
      path: operation.path,
      content: operation.content,
      previousContent: priorBytes,
      expectedHash: operation.expectedHash,
      existedAtPlan: true,
      force: operation.force,
    );
  }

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
