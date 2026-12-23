import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';

import '../../support/file_matchers.dart';

void main() {
  group('InMemoryFileSystem', () {
    test('writes, reads, and reports existence', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'one');
      expect(await fs.exists('a.dart'), isTrue);
      expect(await fs.read('a.dart'), 'one');
      expect(fs.readSync('a.dart'), 'one');
      expect(fs.existsSync('a.dart'), isTrue);
    });

    test('reading a missing path throws', () async {
      expect(
        () => InMemoryFileSystem().read('missing'),
        throwsFileSystemException(),
      );
      expect(
        () => InMemoryFileSystem().readSync('missing'),
        throwsFileSystemException(),
      );
    });

    test('delete removes the entry', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'one');
      await fs.delete('a.dart');
      expect(await fs.exists('a.dart'), isFalse);
    });

    test('list returns every path with the prefix', () async {
      final fs = InMemoryFileSystem()
        ..seed('lib/a.dart', '')
        ..seed('lib/b.dart', '')
        ..seed('test/c.dart', '');
      expect(await fs.list('lib/'), ['lib/a.dart', 'lib/b.dart']);
      expect(fs.listSync('lib/'), ['lib/a.dart', 'lib/b.dart']);
    });

    test('a non-recursive list keeps nested paths out', () async {
      // The prefix filter alone would admit `lib/nested/c.dart`: its remainder
      // is non-empty and carries a separator, which is exactly what the
      // non-recursive branch exists to reject.
      final fs = InMemoryFileSystem()
        ..seed('lib/a.dart', '')
        ..seed('lib/b.dart', '')
        ..seed('lib/nested/c.dart', '');
      expect(await fs.list('lib/'), ['lib/a.dart', 'lib/b.dart']);
      expect(fs.listSync('lib/'), ['lib/a.dart', 'lib/b.dart']);
      expect(await fs.list('lib/', recursive: true), [
        'lib/a.dart',
        'lib/b.dart',
        'lib/nested/c.dart',
      ]);
      expect(fs.listSync('lib/', recursive: true), [
        'lib/a.dart',
        'lib/b.dart',
        'lib/nested/c.dart',
      ]);
    });

    test('files is an unmodifiable snapshot', () {
      final fs = InMemoryFileSystem()..seed('a.dart', 'one');
      expect(fs.files, {'a.dart': 'one'});
      expect(() => fs.files['b.dart'] = 'two', throwsUnsupportedError);
    });

    test('createDir and isDirectorySync are no-ops for a flat store', () async {
      final fs = InMemoryFileSystem();
      await fs.createDir('lib');
      expect(fs.isDirectorySync('lib'), isFalse);
    });

    test('resolve is the identity: a flat store has no root', () {
      final fs = InMemoryFileSystem();
      expect(fs.resolve('lib/src'), 'lib/src');
      expect(fs.resolve('/abs/x.dart'), '/abs/x.dart');
    });
  });

  group('DefaultFileSystem', () {
    late Directory tmp;

    setUp(() => tmp = Directory.systemTemp.createTempSync('fs-'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('write creates parent directories and read round-trips', () async {
      const fs = DefaultFileSystem();
      final path = '${tmp.path}/a/b/c.dart';
      await fs.write(path, 'hi');
      expect(await fs.read(path), 'hi');
      expect(fs.readSync(path), 'hi');
    });

    test(
      'a root confines relative paths and lets absolute paths through',
      () async {
        final fs = DefaultFileSystem(root: tmp.path);
        await fs.write('rel.dart', 'inside');
        expect(File('${tmp.path}/rel.dart').readAsStringSync(), 'inside');
        expect(fs.resolve('rel.dart'), '${tmp.path}/rel.dart');
        expect(fs.resolve('/abs/x.dart'), '/abs/x.dart');
      },
    );

    test('exists distinguishes files, directories and absence', () async {
      const fs = DefaultFileSystem();
      File('${tmp.path}/f.dart').writeAsStringSync('x');
      Directory('${tmp.path}/d').createSync();
      expect(await fs.exists('${tmp.path}/f.dart'), isTrue);
      expect(await fs.exists('${tmp.path}/d'), isTrue);
      expect(await fs.exists('${tmp.path}/none'), isFalse);
      expect(fs.isDirectorySync('${tmp.path}/d'), isTrue);
      expect(fs.isDirectorySync('${tmp.path}/f.dart'), isFalse);
    });

    test('delete removes a file and a directory', () async {
      const fs = DefaultFileSystem();
      final file = '${tmp.path}/f.dart';
      File(file).writeAsStringSync('x');
      await fs.delete(file);
      expect(File(file), isNot(isFile));

      final dir = Directory('${tmp.path}/nested')..createSync();
      File('${dir.path}/inner.dart').writeAsStringSync('x');
      await fs.delete(dir.path);
      expect(dir, isNot(isDirectory));
    });

    test('delete on a missing path is a no-op', () async {
      const fs = DefaultFileSystem();
      await fs.delete('${tmp.path}/nothing');
    });

    test(
      'list returns [] for a missing directory and entries for a real one',
      () async {
        const fs = DefaultFileSystem();
        expect(await fs.list('${tmp.path}/missing'), isEmpty);
        expect(fs.listSync('${tmp.path}/missing'), isEmpty);

        Directory('${tmp.path}/lib').createSync();
        File('${tmp.path}/lib/a.dart').writeAsStringSync('');
        expect(await fs.list('${tmp.path}/lib', recursive: true), hasLength(1));
        expect(fs.listSync('${tmp.path}/lib', recursive: true), hasLength(1));
      },
    );

    test('createDir is recursive when asked', () async {
      const fs = DefaultFileSystem();
      await fs.createDir('${tmp.path}/x/y/z', recursive: true);
      expect(Directory('${tmp.path}/x/y/z'), isDirectory);
    });

    test('FileSystem.create builds the default implementation', () {
      expect(FileSystem.create(root: '/r'), isA<DefaultFileSystem>());
    });
  });
}
