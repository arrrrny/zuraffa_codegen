/// Conflict detection for staged [FileOperation]s.
///
/// The detector answers one question per operation: *has the file on disk
/// moved since the plan was made?* A stale plan is a conflict, never a
/// silent overwrite — [GenerationTransaction] refuses to commit a batch
/// with conflicts unless the operation was planned with `force`.
library;

import 'package:zuraffa_codegen/src/core/context/file_system.dart';

import 'content_hash.dart' as content_hash;
import 'file_operation.dart';

/// Detects whether a planned operation is still safe to apply.
abstract final class ConflictDetector {
  /// A stable, order-dependent digest of [content].
  ///
  /// Retained for API compatibility — callers and tests pin its exact values —
  /// but [detectConflict] no longer rests on this 31-bit rolling hash when the
  /// plan recorded [FileOperation.previousContent]: it compares SHA-256 digests
  /// via [content_hash.contentDigest] instead, because a 31-bit hash is not
  /// collision-resistant. The implementation lives in the leaf [content_hash]
  /// so `file_operation` can use it without importing this class (issue #2298).
  static int hashContent(String content) => content_hash.hashContent(content);

  /// Null when [operation] may be applied to [fileSystem], otherwise the
  /// human-readable reason it may not.
  static Future<String?> detectConflict(
    FileOperation operation,
    FileSystem fileSystem,
  ) async {
    final exists = await fileSystem.exists(operation.path);

    switch (operation.type) {
      case FileOperationType.create:
        if (exists && !operation.force) return 'File already exists';
        return null;
      case FileOperationType.update:
      case FileOperationType.append:
      case FileOperationType.delete:
        if (!exists) return 'File missing';
        if (operation.force) return null;
        final previous = operation.previousContent;
        if (previous != null) {
          // Compare the plan's own record with the live content under SHA-256,
          // so a 31-bit collision cannot hide a concurrent edit.
          if (content_hash.contentDigest(previous) !=
              content_hash.contentDigest(
                await fileSystem.read(operation.path),
              )) {
            return 'File modified since planning';
          }
          return null;
        }
        // No content recorded at plan time: fall back to the pinned hash only
        // when an expected hash was supplied, and stay clean otherwise.
        final expected = operation.expectedHash;
        if (expected == null) return null;
        final current = await fileSystem.read(operation.path);
        if (hashContent(current) != expected) {
          return 'File modified since planning';
        }
        return null;
    }
  }
}
