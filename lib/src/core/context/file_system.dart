/// The filesystem seam every kernel component writes through.
///
/// Generation code never calls `dart:io` directly: it takes a [FileSystem],
/// so a test can substitute an in-memory tree and an atomic
/// [GenerationTransaction] can roll one back without touching the disk.
library;

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../errors/zfa_misuse_error.dart';

/// A filesystem abstraction the kernel does all of its I/O through.
abstract class FileSystem {
  /// The production implementation, rooted at [root] when one is given.
  static FileSystem create({String? root}) => DefaultFileSystem(root: root);

  /// The project root this filesystem is confined to, or null when it is not
  /// rooted (in-memory filesystems).
  ///
  /// The emitters read it to resolve the app-defined types their classes
  /// reference (zuraffa_codegen#2476); an unrooted filesystem has no project to
  /// resolve against, so the emitters keep their bare-class output there.
  String? get projectRoot => null;

  /// Reads [path] as a string.
  Future<String> read(String path);

  /// Reads [path] synchronously.
  String readSync(String path);

  /// Writes [content] to [path], creating parent directories as needed.
  Future<void> write(String path, String content);

  /// Deletes the file at [path].
  ///
  /// A directory cannot be deleted through this seam: recursively removing a
  /// tree is destructive and the seam states no intent for it, so
  /// [DefaultFileSystem] throws [ZfaMisuseError] instead of doing it
  /// silently.
  Future<void> delete(String path);

  /// Whether a file or directory exists at [path].
  Future<bool> exists(String path);

  /// Synchronous form of [exists].
  bool existsSync(String path);

  /// Creates the directory at [path].
  Future<void> createDir(String path, {bool recursive = false});

  /// Whether [path] is a directory.
  bool isDirectorySync(String path);

  /// Lists the entries under [path], as paths, in sorted order.
  Future<List<String>> list(String path, {bool recursive = false});

  /// Synchronous form of [list].
  List<String> listSync(String path, {bool recursive = false});

  /// Resolves [path] against the session root, returning an absolute path.
  ///
  /// A relative path a listed entry is compared with must go through this:
  /// listing returns the backend's own paths (absolute under a rooted
  /// [DefaultFileSystem]), so a relative directory compared as-is would be
  /// absolutized against the process cwd instead of the session root.
  ///
  /// A rooted [DefaultFileSystem] returns the symlink-resolved path and
  /// refuses anything that escapes the root with [ZfaMisuseError]; an
  /// unrooted one canonicalizes only.
  String resolve(String path);
}

/// The `dart:io` [FileSystem], optionally confined to [root].
class DefaultFileSystem implements FileSystem {
  const DefaultFileSystem({this.root});

  /// When set, relative paths resolve under this directory.
  final String? root;

  @override
  String? get projectRoot => root;

  /// Resolves [path] against [root] and returns the symlink-resolved absolute
  /// path.
  ///
  /// When [root] is set the result must stay within it: an absolute path, a
  /// relative path with `..`, and a path through a symlink that leaves
  /// [root] all throw [ZfaMisuseError] instead of escaping it. Without a
  /// [root] the path is only canonicalized.
  @override
  String resolve(String path) {
    if (root == null) return p.canonicalize(path);
    final rootPath = _resolveWithSymlinks(p.canonicalize(root!));
    final candidate = p.isAbsolute(path)
        ? p.canonicalize(path)
        : p.canonicalize(p.join(rootPath, path));
    final resolved = _resolveWithSymlinks(candidate);
    if (!p.equals(rootPath, resolved) && !p.isWithin(rootPath, resolved)) {
      throw ZfaMisuseError(
        'path "$path" escapes filesystem root "$rootPath"',
        fixHint: 'use a relative path that stays within the project root',
      );
    }
    return resolved;
  }

  /// Resolves [absolutePath] to its real path, following symlinks.
  ///
  /// The longest prefix that exists (with symlinks followed) is resolved and
  /// the parts that do not exist yet are re-appended, so a write target that
  /// does not exist yet still resolves through any symlinked ancestors.
  /// Throws [ZfaMisuseError] when a symlink in the path is dangling: it
  /// cannot be confirmed confined, so the path is refused rather than
  /// guessed.
  String _resolveWithSymlinks(String absolutePath) {
    var prefix = absolutePath;
    final tail = <String>[];
    while (true) {
      if (_existsThroughLinks(prefix)) break;
      if (FileSystemEntity.isLinkSync(prefix)) {
        throw ZfaMisuseError(
          'path "$absolutePath" passes through a dangling symlink "$prefix"',
          fixHint: 'remove the dangling symlink or point it inside the filesystem root',
        );
      }
      tail.insert(0, p.basename(prefix));
      final parent = p.dirname(prefix);
      if (parent == prefix) break;
      prefix = parent;
    }
    var resolved = Directory(prefix).resolveSymbolicLinksSync();
    for (final part in tail) {
      resolved = p.join(resolved, part);
    }
    return p.canonicalize(resolved);
  }

  /// Whether [path] exists with symlinks followed — false for a missing path
  /// and for a dangling symlink.
  bool _existsThroughLinks(String path) =>
      FileSystemEntity.typeSync(path, followLinks: true) !=
      FileSystemEntityType.notFound;

  @override
  Future<String> read(String path) async => File(resolve(path)).readAsString();

  @override
  String readSync(String path) => File(resolve(path)).readAsStringSync();

  @override
  Future<void> write(String path, String content) async {
    final file = File(resolve(path));
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  @override
  Future<void> delete(String path) async {
    final resolved = resolve(path);
    if (await Directory(resolved).exists()) {
      throw ZfaMisuseError(
        'refusing to delete directory "$path" recursively without explicit intent',
        fixHint:
            'delete the files individually, or remove the directory through '
            'an API that states its recursive intent',
      );
    }
    final file = File(resolved);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<bool> exists(String path) async {
    final resolved = resolve(path);
    return await File(resolved).exists() || await Directory(resolved).exists();
  }

  @override
  bool existsSync(String path) {
    final resolved = resolve(path);
    return File(resolved).existsSync() || Directory(resolved).existsSync();
  }

  @override
  Future<void> createDir(String path, {bool recursive = false}) =>
      Directory(resolve(path)).create(recursive: recursive);

  @override
  bool isDirectorySync(String path) => Directory(resolve(path)).existsSync();

  @override
  Future<List<String>> list(String path, {bool recursive = false}) async {
    final dir = Directory(resolve(path));
    if (!await dir.exists()) return [];
    final entries = await dir.list(recursive: recursive).toList();
    return entries.map((entity) => entity.path).toList()..sort();
  }

  @override
  List<String> listSync(String path, {bool recursive = false}) {
    final dir = Directory(resolve(path));
    if (!dir.existsSync()) return [];
    return dir.listSync(recursive: recursive).map((e) => e.path).toList()
      ..sort();
  }
}

/// An in-memory [FileSystem], for tests and dry runs.
class InMemoryFileSystem implements FileSystem {
  /// An in-memory tree has no project root, so the emitters keep their
  /// bare-class output there (zuraffa_codegen#2476).
  @override
  String? get projectRoot => null;

  final Map<String, String> _files = {};

  /// The directories the tree holds, tracked so [isDirectorySync] is honest:
  /// [createDir] records the directory and [write] records its parents.
  final Set<String> _dirs = {};

  /// A snapshot of every path currently held, for assertions.
  Map<String, String> get files => Map.unmodifiable(_files);

  /// Places [content] at [path] synchronously, so a test's arrange step
  /// stays one line.
  void seed(String path, String content) =>
      _files[_normalizeKey(path)] = content;

  /// The logical POSIX key [path] is stored under: separators normalized to
  /// `/`, `.` and `..` collapsed and a leading `./` stripped. The in-memory
  /// tree has no root, so keys stay relative and no root check applies.
  static String _normalizeKey(String path) =>
      p.posix.normalize(path.replaceAll(r'\', '/'));

  @override
  Future<String> read(String path) async {
    final content = _files[_normalizeKey(path)];
    if (content == null) throw FileSystemException('File not found', path);
    return content;
  }

  @override
  String readSync(String path) =>
      _files[_normalizeKey(path)] ??
      (throw FileSystemException('File not found', path));

  @override
  Future<void> write(String path, String content) async {
    final key = _normalizeKey(path);
    _files[key] = content;
    _dirs.addAll(_ancestors(key));
  }

  @override
  Future<void> delete(String path) async {
    _files.remove(_normalizeKey(path));
  }

  @override
  Future<bool> exists(String path) async =>
      _files.containsKey(_normalizeKey(path));

  @override
  bool existsSync(String path) => _files.containsKey(_normalizeKey(path));

  @override
  Future<void> createDir(String path, {bool recursive = false}) async {
    final key = _normalizeKey(path);
    if (key == '.' || key == '/') return;
    _dirs.add(key);
  }

  @override
  bool isDirectorySync(String path) => _dirs.contains(_normalizeKey(path));

  @override
  Future<List<String>> list(String path, {bool recursive = false}) async =>
      _list(path, recursive);

  @override
  List<String> listSync(String path, {bool recursive = false}) =>
      _list(path, recursive);

  /// The in-memory tree has no root to resolve against: its keys are already
  /// the paths a caller names, so [path] is returned unchanged.
  @override
  String resolve(String path) => path;

  List<String> _list(String path, bool recursive) {
    final normalized = _normalizeKey(path);
    final prefix = normalized == '.' || normalized == '/' ? '' : '$normalized/';
    return _files.keys.where((file) {
      if (!file.startsWith(prefix)) return false;
      if (recursive) return true;
      final remainder = file.substring(prefix.length);
      return remainder.isNotEmpty && !remainder.contains('/');
    }).toList()..sort();
  }

  /// Every directory above [file], nearest last — the parents a write
  /// implicitly creates.
  static Set<String> _ancestors(String file) {
    final dirs = <String>{};
    var current = p.posix.dirname(file);
    while (current != '.' && current != '/' && current != file) {
      dirs.add(current);
      current = p.posix.dirname(current);
    }
    return dirs;
  }
}
