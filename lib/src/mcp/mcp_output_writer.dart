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
      // Resolve the parent first: joining a relative link target against the
      // unresolved parent would lexically collapse `sub/../x` when `sub` is
      // itself a symlink, escaping confinement (or landing on the wrong path).
      final parentReal = await _realPath(p.dirname(normalized), depth: depth);
      final next = p.isAbsolute(linkTarget)
          ? linkTarget
          : p.join(parentReal, linkTarget);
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

/// Resolves [candidate] against [baseDir] and proves it stays inside
/// [baseDir] after every symlink is resolved, returning the resolved absolute
/// path — or throwing [ZfaMisuseError] when it leaves [baseDir] lexically
/// (`../`) or through a symlink.
///
/// The same confinement rule [McpOutputWriter] writes with, exposed so the MCP
/// tool handlers confine their own path arguments — `zuraffa_make`'s `root`,
/// `zfa_proof_check`'s `projectPath`, `zfa_mutation_gate`'s `repoRoot` — with
/// the identical fail-closed check instead of reaching the filesystem directly.
/// A tail that does not exist yet is kept as named, resolved against the
/// longest existing prefix, so a not-yet-created in-base path is accepted and
/// only a real escape is refused. The write path itself is deliberately left
/// untouched: this is additive, so `McpOutputWriter`'s confinement is not
/// weakened.
String resolveConfinedDirectory(String candidate, {required String baseDir}) {
  final base = _resolveConfinedReal(p.normalize(p.absolute(baseDir)));
  final candidatePath = p.isAbsolute(candidate)
      ? p.normalize(candidate)
      : p.normalize(p.join(baseDir, candidate));
  final resolved = _resolveConfinedReal(candidatePath);
  if (p.equals(base, resolved) || p.isWithin(base, resolved)) return resolved;
  throw ZfaMisuseError(
    'refusing to resolve "$candidate": it resolves to "$resolved", '
    'outside the base directory "$base"',
    fixHint:
        'pass a path inside the base directory, e.g. a project root relative '
        'to it or one of its children',
  );
}

/// The canonical symlink-resolved absolute path of [path]: every symlink in the
/// existing prefix is resolved and a not-yet-existing suffix is kept as named,
/// so a path that does not exist yet still resolves to where it would go. The
/// mirror of `McpOutputWriter._realPath`, in sync form for the tool handlers.
String _resolveConfinedReal(String path, {int depth = 0}) {
  if (depth > 40) {
    throw ZfaMisuseError(
      'refusing to resolve "$path": more than 40 chained symlinks',
      fixHint: 'pass a path inside the base directory',
    );
  }
  final normalized = p.normalize(p.absolute(path));
  final type = FileSystemEntity.typeSync(normalized, followLinks: false);
  if (type == FileSystemEntityType.link) {
    final linkTarget = Link(normalized).targetSync();
    // Same fix as McpOutputWriter._realPath: resolve the parent first so a
    // relative link target under a symlinked parent cannot collapse lexically.
    final parentReal = _resolveConfinedReal(
      p.dirname(normalized),
      depth: depth,
    );
    final next = p.isAbsolute(linkTarget)
        ? linkTarget
        : p.join(parentReal, linkTarget);
    return _resolveConfinedReal(next, depth: depth + 1);
  }
  if (type == FileSystemEntityType.notFound) {
    final parent = p.dirname(normalized);
    if (parent == normalized) return normalized;
    return p.join(
      _resolveConfinedReal(parent, depth: depth),
      p.basename(normalized),
    );
  }
  try {
    return File(normalized).resolveSymbolicLinksSync();
  } on FileSystemException catch (error) {
    throw ZfaMisuseError(
      'cannot resolve "$normalized": ${error.message}',
      fixHint: 'pass a path inside the base directory',
    );
  }
}
