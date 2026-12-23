/// The filesystem seam every kernel component writes through.
///
/// Generation code never calls `dart:io` directly: it takes a [FileSystem],
/// so a test can substitute an in-memory tree and an atomic
/// [GenerationTransaction] can roll one back without touching the disk.
library;

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

/// A filesystem abstraction the kernel does all of its I/O through.
abstract class FileSystem {
  /// The production implementation, rooted at [root] when one is given.
  static FileSystem create({String? root}) => DefaultFileSystem(root: root);

  /// Reads [path] as a string.
  Future<String> read(String path);

  /// Reads [path] synchronously.
  String readSync(String path);

  /// Writes [content] to [path], creating parent directories as needed.
  Future<void> write(String path, String content);

  /// Deletes the file or directory at [path].
  Future<void> delete(String path);

  /// Whether a file or directory exists at [path].
  Future<bool> exists(String path);

  /// Synchronous form of [exists].
  bool existsSync(String path);

  /// Creates the directory at [path].
  Future<void> createDir(String path, {bool recursive = false});

  /// Whether [path] is a directory.
  bool isDirectorySync(String path);

  /// Lists the entries under [path], as paths.
  Future<List<String>> list(String path, {bool recursive = false});

  /// Synchronous form of [list].
  List<String> listSync(String path, {bool recursive = false});

  /// Resolves [path] against the session root, returning an absolute path.
  ///
  /// A relative path a listed entry is compared with must go through this:
  /// listing returns the backend's own paths (absolute under a rooted
  /// [DefaultFileSystem]), so a relative directory compared as-is would be
  /// absolutized against the process cwd instead of the session root.
  String resolve(String path);
}

/// The `dart:io` [FileSystem], optionally confined to [root].
class DefaultFileSystem implements FileSystem {
  const DefaultFileSystem({this.root});

  /// When set, relative paths resolve under this directory.
  final String? root;

  /// Resolves [path] against [root].
  @override
  String resolve(String path) {
    final rootPath = root == null ? null : p.canonicalize(root!);
    if (rootPath == null || p.isAbsolute(path)) return p.canonicalize(path);
    return p.canonicalize(p.join(rootPath, path));
  }

  @override
  Future<String> read(String path) => File(resolve(path)).readAsString();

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
    final file = File(resolved);
    if (await file.exists()) {
      await file.delete();
    } else if (await Directory(resolved).exists()) {
      await Directory(resolved).delete(recursive: true);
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
    return dir.list(recursive: recursive).map((entity) => entity.path).toList();
  }

  @override
  List<String> listSync(String path, {bool recursive = false}) {
    final dir = Directory(resolve(path));
    if (!dir.existsSync()) return [];
    return dir.listSync(recursive: recursive).map((e) => e.path).toList();
  }
}

/// An in-memory [FileSystem], for tests and dry runs.
class InMemoryFileSystem implements FileSystem {
  final Map<String, String> _files = {};

  /// A snapshot of every path currently held, for assertions.
  Map<String, String> get files => Map.unmodifiable(_files);

  /// Places [content] at [path] synchronously, so a test's arrange step
  /// stays one line.
  void seed(String path, String content) => _files[path] = content;

  @override
  Future<String> read(String path) async {
    final content = _files[path];
    if (content == null) throw FileSystemException('File not found', path);
    return content;
  }

  @override
  String readSync(String path) =>
      _files[path] ?? (throw FileSystemException('File not found', path));

  @override
  Future<void> write(String path, String content) async =>
      _files[path] = content;

  @override
  Future<void> delete(String path) async {
    _files.remove(path);
  }

  @override
  Future<bool> exists(String path) async => _files.containsKey(path);

  @override
  bool existsSync(String path) => _files.containsKey(path);

  @override
  Future<void> createDir(String path, {bool recursive = false}) async {}

  @override
  bool isDirectorySync(String path) => false;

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
    final prefix = path.endsWith('/') ? path : '$path/';
    return _files.keys.where((file) {
      if (!file.startsWith(prefix)) return false;
      if (recursive) return true;
      final remainder = file.substring(prefix.length);
      return remainder.isNotEmpty && !remainder.contains('/');
    }).toList();
  }
}
