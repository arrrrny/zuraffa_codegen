import 'package:zuraffa_codegen/src/core/context/file_system.dart';

/// A throwing [FileSystem] wrapper so a test can make one specific write
/// fail inside a transaction and observe the rollback.
class ThrowingFileSystem implements FileSystem {
  ThrowingFileSystem(this._inner, {this.throwOnWrite});

  final InMemoryFileSystem _inner;

  /// When a write targets this path, it throws instead of writing.
  final String? throwOnWrite;

  /// Every write attempted, in order, including the one that threw.
  final List<String> writes = [];

  /// Delegates to the wrapped in-memory tree, which has no project root, so
  /// the axis emitters keep their bare-class output here (zuraffa_codegen#2476).
  @override
  String? get projectRoot => _inner.projectRoot;

  @override
  Future<String> read(String path) => _inner.read(path);

  @override
  String readSync(String path) => _inner.readSync(path);

  @override
  Future<void> write(String path, String content) async {
    writes.add(path);
    if (path == throwOnWrite) throw StateError('simulated write failure');
    await _inner.write(path, content);
  }

  @override
  Future<void> delete(String path) => _inner.delete(path);

  @override
  Future<bool> exists(String path) => _inner.exists(path);

  @override
  bool existsSync(String path) => _inner.existsSync(path);

  @override
  Future<void> createDir(String path, {bool recursive = false}) =>
      _inner.createDir(path, recursive: recursive);

  @override
  bool isDirectorySync(String path) => _inner.isDirectorySync(path);

  @override
  Future<List<String>> list(String path, {bool recursive = false}) =>
      _inner.list(path, recursive: recursive);

  @override
  List<String> listSync(String path, {bool recursive = false}) =>
      _inner.listSync(path, recursive: recursive);

  @override
  String resolve(String path) => _inner.resolve(path);

  /// The files left behind, post-rollback.
  Map<String, String> get files => _inner.files;
}
