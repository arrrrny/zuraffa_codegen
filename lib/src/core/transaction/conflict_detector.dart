/// Conflict detection for staged [FileOperation]s.
///
/// The detector answers one question per operation: *has the file on disk
/// moved since the plan was made?* A stale plan is a conflict, never a
/// silent overwrite — [GenerationTransaction] refuses to commit a batch
/// with conflicts unless the operation was planned with `force`.
library;

import 'package:zuraffa_codegen/src/core/context/file_system.dart';

import 'file_operation.dart';

/// Detects whether a planned operation is still safe to apply.
abstract final class ConflictDetector {
  /// A stable, order-dependent digest of [content].
  ///
  /// A 31-multiplier rolling hash is enough here: the digest only guards
  /// against "the file changed between plan and commit" inside one run, it
  /// is not a hostile-input-resistant checksum.
  static int hashContent(String content) {
    var hash = 0;
    for (final unit in content.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }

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
