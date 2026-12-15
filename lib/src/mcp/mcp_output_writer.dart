/// Output-path confinement for the MCP durable tools.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): the durable tool
/// handlers write emitted source to a caller-named `outputPath`, and this
/// class is the one place that resolves and confines that path.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// Writes a tool's emitted source to the caller's `outputPath`, confined to
/// [workingDirectory].
final class McpOutputWriter {
  /// Creates a writer whose every target must resolve inside
  /// [workingDirectory].
  const McpOutputWriter(this.workingDirectory);

  /// The directory a relative `outputPath` resolves against, and the boundary
  /// no written path may leave.
  final Directory workingDirectory;

  /// Writes [content] to the caller's `outputPath`, resolved against
  /// [workingDirectory], and answers the absolute path — or `null` when no
  /// `outputPath` was requested.
  ///
  /// The resolved path is confined to [workingDirectory]: a path that leaves
  /// it, lexically (`../`) or through a symlink, is refused with a
  /// [ZfaMisuseError] before anything is created or written.
  Future<String?> writeIfRequested(
    Map<String, Object?> args,
    String content,
  ) async {
    final rawOutputPath = args['outputPath'];
    if (rawOutputPath == null) return null;
    if (rawOutputPath is! String || rawOutputPath.trim().isEmpty) {
      throw ArgumentError.value(
        rawOutputPath,
        'outputPath',
        '"outputPath" must be a non-empty string',
      );
    }
    var target = File(await _confinedPath(rawOutputPath));
    await target.parent.create(recursive: true);
    // The check above resolved the path, but create()/writeAsString() traverse
    // it again: a symlink swapped into a parent between the check and the
    // write would redirect the write outside the working directory. Re-check
    // right before writing to narrow that window; the residual race (the final
    // open is not fd-relative) is accepted for a local developer tool.
    target = File(await _confinedPath(rawOutputPath));
    await target.writeAsString(content, flush: true);
    return target.path;
  }

  /// [rawOutputPath] resolved against [workingDirectory] and proven inside it
  /// after every symlink is resolved.
  Future<String> _confinedPath(String rawOutputPath) async {
    final root = await _realPath(workingDirectory.path);
    final resolved = await _realPath(
      p.normalize(p.absolute(workingDirectory.path, rawOutputPath)),
    );
    if (!p.isWithin(root, resolved)) {
      throw ZfaMisuseError(
        'refusing to write "$rawOutputPath": it resolves to "$resolved", '
        'outside the working directory "$root"',
        fixHint:
            'pass an outputPath inside the working directory, e.g. '
            '"lib/domain/usecases/order_checkout_usecase.g.dart"',
      );
    }
    return resolved;
  }

  /// The canonical absolute path of [path]: every symlink in the existing
  /// prefix is resolved and a not-yet-existing suffix is kept as named, so a
  /// path that does not exist yet is still checked against where it WOULD go.
  static Future<String> _realPath(String path, {int depth = 0}) async {
    final normalized = p.normalize(p.absolute(path));
    if (depth > 40) {
      // Failing open here would hand _confinedPath an unresolved path it
      // cannot trust: refuse instead.
      throw ZfaMisuseError(
        'refusing to resolve "$path": more than 40 chained symlinks',
        fixHint: 'pass an outputPath inside the working directory',
      );
    }
    final type = FileSystemEntity.typeSync(normalized, followLinks: false);
    if (type == FileSystemEntityType.link) {
      final linkTarget = Link(normalized).targetSync();
      final next = p.isAbsolute(linkTarget)
          ? linkTarget
          : p.join(p.dirname(normalized), linkTarget);
      return _realPath(next, depth: depth + 1);
    }
    if (type == FileSystemEntityType.notFound) {
      final parent = p.dirname(normalized);
      if (parent == normalized) return normalized;
      return p.join(
        await _realPath(parent, depth: depth),
        p.basename(normalized),
      );
    }
    try {
      return await File(normalized).resolveSymbolicLinks();
    } on FileSystemException catch (error) {
      // Same fail-closed rule: an unresolved path is not a safe answer.
      throw ZfaMisuseError(
        'cannot resolve "$normalized": ${error.message}',
        fixHint: 'pass an outputPath inside the working directory',
      );
    }
  }
}
