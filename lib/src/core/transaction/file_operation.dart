/// A single staged file mutation inside a [GenerationTransaction].
///
/// An operation is *planned* (it records the content it wants to write and
/// enough evidence to detect a conflict) and only later *applied* by the
/// transaction. Nothing here touches the disk until [apply] runs, which is
/// what makes the batch atomic: the transaction can validate every path,
/// format every payload, and then commit — or roll back the ones already
/// written.
library;

import 'package:zuraffa_codegen/src/core/context/file_system.dart';

import 'conflict_detector.dart';

/// The kind of mutation an operation performs.
enum FileOperationType { create, update, append, delete }

/// One staged mutation of one file.
///
/// [expectedHash] pins the content the planner saw. [ConflictDetector]
/// compares it against the live file so a concurrent edit cannot be
/// silently overwritten; `force` opts out of that protection.
class FileOperation {
  const FileOperation({
    required this.type,
    required this.path,
    this.content,
    this.previousContent,
    this.expectedHash,
    this.existedAtPlan = false,
    this.force = false,
  });

  /// A create: the file must not exist unless `force` is set.
  factory FileOperation.create({
    required String path,
    required String content,
    bool force = false,
  }) => FileOperation(
    type: FileOperationType.create,
    path: path,
    content: content,
    force: force,
  );

  /// An update: the file must exist, and must still hold [previousContent]
  /// (hashed into [expectedHash]) unless `force` is set.
  factory FileOperation.update({
    required String path,
    required String content,
    required String previousContent,
    bool force = false,
  }) => FileOperation(
    type: FileOperationType.update,
    path: path,
    content: content,
    previousContent: previousContent,
    expectedHash: ConflictDetector.hashContent(previousContent),
    existedAtPlan: true,
    force: force,
  );

  /// An append: [content] is concatenated to the file's current content on
  /// [apply]. The conflict shape is the same as [FileOperation.update].
  factory FileOperation.append({
    required String path,
    required String previousContent,
    required String content,
    bool force = false,
  }) => FileOperation(
    type: FileOperationType.append,
    path: path,
    content: content,
    previousContent: previousContent,
    expectedHash: ConflictDetector.hashContent(previousContent),
    existedAtPlan: true,
    force: force,
  );

  /// A delete: the file must exist, and must still hold [previousContent]
  /// unless `force` is set.
  factory FileOperation.delete({
    required String path,
    required String previousContent,
    bool force = false,
  }) => FileOperation(
    type: FileOperationType.delete,
    path: path,
    content: null,
    previousContent: previousContent,
    expectedHash: ConflictDetector.hashContent(previousContent),
    existedAtPlan: true,
    force: force,
  );

  final FileOperationType type;

  /// Path relative to the transaction's [FileSystem] root.
  final String path;

  /// Payload for create/update/append; null for delete.
  final String? content;

  /// The content the file held when the operation was planned; null for
  /// create.
  final String? previousContent;

  /// [ConflictDetector.hashContent] of [previousContent]; null for create.
  final int? expectedHash;

  /// Whether the file existed when the operation was planned.
  final bool existedAtPlan;

  /// Bypass conflict detection for this operation.
  final bool force;

  /// A copy carrying [content], preserving the plan evidence so conflict
  /// detection and rollback still line up with what was read from disk.
  FileOperation withContent(String content) => FileOperation(
    type: type,
    path: path,
    content: content,
    previousContent: previousContent,
    expectedHash: expectedHash,
    existedAtPlan: existedAtPlan,
    force: force,
  );

  /// The bytes this operation leaves on disk, given the file's current
  /// content. Used by [apply], and by the transaction to format and hash
  /// what it is about to write.
  String resolvedContent(String current) => switch (type) {
    FileOperationType.create || FileOperationType.update => content!,
    FileOperationType.append => '$current${content!}',
    FileOperationType.delete => '',
  };

  /// Whether this operation may still be applied to [fileSystem]; see
  /// [ConflictDetector.detectConflict].
  Future<String?> detectConflict(FileSystem fileSystem) =>
      ConflictDetector.detectConflict(this, fileSystem);

  /// Writes this operation through [fileSystem].
  Future<void> apply(FileSystem fileSystem) async {
    switch (type) {
      case FileOperationType.create:
      case FileOperationType.update:
        await fileSystem.write(path, content!);
      case FileOperationType.append:
        await fileSystem.write(
          path,
          resolvedContent(await fileSystem.read(path)),
        );
      case FileOperationType.delete:
        await fileSystem.delete(path);
    }
  }

  /// Restores the pre-plan state through [fileSystem].
  Future<void> rollback(FileSystem fileSystem) async {
    switch (type) {
      case FileOperationType.create:
        if (existedAtPlan && previousContent != null) {
          // The file existed when planned and its prior bytes were captured
          // (e.g. a forced create over a user file): restore them rather than
          // deleting the user's file.
          await fileSystem.write(path, previousContent!);
        } else if (await fileSystem.exists(path)) {
          await fileSystem.delete(path);
        }
      case FileOperationType.update:
      case FileOperationType.append:
      case FileOperationType.delete:
        if (previousContent != null) {
          await fileSystem.write(path, previousContent!);
        }
    }
  }
}
