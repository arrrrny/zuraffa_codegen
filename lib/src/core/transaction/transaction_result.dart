/// The outcome of a [GenerationTransaction] validate/commit cycle.
library;

import 'file_operation.dart';

/// What a transaction did, or refused to do.
///
/// [success] false always carries at least one entry in [conflicts] or
/// [errors], so a caller can print why without re-deriving it.
class TransactionResult {
  const TransactionResult({
    required this.success,
    required this.dryRun,
    required this.operations,
    this.conflicts = const [],
    this.errors = const [],
  });

  /// Whether the batch was (or, in a dry run, would be) applied cleanly.
  final bool success;

  /// Whether this result came from a dry run — nothing was written.
  final bool dryRun;

  /// The operations the transaction held, in plan order.
  final List<FileOperation> operations;

  /// Path-prefixed conflict reasons found during validation.
  final List<String> conflicts;

  /// Commit- or format-time failures; a non-empty list after a commit means
  /// the batch was rolled back.
  final List<String> errors;
}
