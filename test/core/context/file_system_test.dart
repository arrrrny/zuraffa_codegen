import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

import '../../support/file_matchers.dart';

/// The real path of [path] with symlinks followed — what a confined
/// [DefaultFileSystem.resolve] must return for an ordinary file, so the
/// expectations hold on hosts where the temp root itself is symlinked.
String real(String path) => File(path).resolveSymbolicLinksSync();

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

    test('list . and the empty path return every entry, sorted', () async {
      final fs = InMemoryFileSystem()
        ..seed('lib/a.dart', '')
        ..seed('top.dart', '');
      expect(await fs.list('.', recursive: true), ['lib/a.dart', 'top.dart']);
      expect(await fs.list('', recursive: true), ['lib/a.dart', 'top.dart']);
      expect(fs.listSync('.', recursive: true), ['lib/a.dart', 'top.dart']);
      expect(fs.listSync('', recursive: true), ['lib/a.dart', 'top.dart']);
      // Non-recursive, the root lists its direct entries only: 'lib/a.dart'
      // is nested and correctly excluded, exactly as 'lib/nested/c.dart' is
      // excluded from a non-recursive list('lib/').
      expect(await fs.list('.'), ['top.dart']);
      expect(fs.listSync(''), ['top.dart']);
    });

    test('write, read and list normalise ./ and backslashes', () async {
      final fs = InMemoryFileSystem();
      await fs.write('./lib/a.dart', 'x');
      expect(await fs.read('lib/a.dart'), 'x');
      expect(fs.readSync(r'.\lib\a.dart'), 'x');
      expect(await fs.list('lib/'), ['lib/a.dart']);
      // '..' collapses lexically and the duplicate separator disappears.
      await fs.write('lib/../lib/b.dart', 'y');
      expect(await fs.read('lib/b.dart'), 'y');
      expect(fs.files, {'lib/a.dart': 'x', 'lib/b.dart': 'y'});
    });

    test(
      'createDir makes a directory and write registers parent directories',
      () async {
        final fs = InMemoryFileSystem();
        expect(fs.isDirectorySync('lib'), isFalse);
        await fs.createDir('lib');
        expect(fs.isDirectorySync('lib'), isTrue);
        await fs.write('deep/nest/x.dart', '');
        expect(fs.isDirectorySync('deep'), isTrue);
        expect(fs.isDirectorySync('deep/nest'), isTrue);
        expect(fs.isDirectorySync('deep/nest/x.dart'), isFalse);
      },
    );

    test('files is an unmodifiable snapshot', () {
      final fs = InMemoryFileSystem()..seed('a.dart', 'one');
      expect(fs.files, {'a.dart': 'one'});
      expect(() => fs.files['b.dart'] = 'two', throwsUnsupportedError);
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
      'a root confines relative paths and absolute paths inside the root',
      () async {
        final fs = DefaultFileSystem(root: tmp.path);
        await fs.write('rel.dart', 'inside');
        expect(File('${tmp.path}/rel.dart').readAsStringSync(), 'inside');
        expect(fs.resolve('rel.dart'), real('${tmp.path}/rel.dart'));
        // An absolute path inside the root still resolves and stays usable.
        await fs.write('${tmp.path}/abs.dart', 'inside abs');
        expect(
          fs.resolve('${tmp.path}/abs.dart'),
          real('${tmp.path}/abs.dart'),
        );
        expect(await fs.read('${tmp.path}/abs.dart'), 'inside abs');
      },
    );

    test('an absolute path outside the root throws ZfaMisuseError', () async {
      final fs = DefaultFileSystem(root: tmp.path);
      expect(
        () => fs.resolve('/etc/passwd'),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('escapes filesystem root'),
          ),
        ),
      );
      await expectLater(fs.read('/etc/passwd'), throwsA(isA<ZfaMisuseError>()));
      await expectLater(
        fs.write('/etc/passwd', 'x'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test(
      'a relative path escaping the root with ../ throws ZfaMisuseError',
      () {
        final fs = DefaultFileSystem(root: tmp.path);
        expect(
          () => fs.resolve('../../etc/passwd'),
          throwsA(isA<ZfaMisuseError>()),
        );
        expect(
          () => fs.resolve('sub/../../etc/passwd'),
          throwsA(isA<ZfaMisuseError>()),
        );
        expect(() => fs.resolve('..'), throwsA(isA<ZfaMisuseError>()));
      },
    );

    test('a symlink pointing outside the root throws ZfaMisuseError', () async {
      final outside = Directory.systemTemp.createTempSync('fs-outside-');
      addTearDown(() => outside.deleteSync(recursive: true));
      // The symlink itself is the adversarial input — never its resolved target.
      Link('${tmp.path}/escape-dir').createSync(outside.path);
      Link('${tmp.path}/escape-file').createSync('${outside.path}/secret.txt');

      final fs = DefaultFileSystem(root: tmp.path);
      expect(() => fs.resolve('escape-dir'), throwsA(isA<ZfaMisuseError>()));
      expect(
        () => fs.resolve('escape-dir/file.txt'),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(() => fs.resolve('escape-file'), throwsA(isA<ZfaMisuseError>()));
      // The guard refuses; it does not touch the link.
      expect(Link('${tmp.path}/escape-dir'), isLink);
    });

    test('a symlink staying inside the root resolves and reads', () async {
      final inner = Directory('${tmp.path}/inner')..createSync();
      File('${inner.path}/ok.txt').writeAsStringSync('x');
      Link('${tmp.path}/link').createSync('${inner.path}/ok.txt');

      final fs = DefaultFileSystem(root: tmp.path);
      expect(fs.resolve('link'), real('${inner.path}/ok.txt'));
      expect(fs.readSync('link'), 'x');
    });

    test('a dangling symlink is refused rather than guessed', () async {
      // Fail closed: a symlink whose target does not exist cannot be confirmed
      // confined, so resolve refuses it instead of guessing where it points.
      Link('${tmp.path}/dangling')
          .createSync('${tmp.path}/target-that-does-not-exist');
      final fs = DefaultFileSystem(root: tmp.path);
      expect(() => fs.resolve('dangling'), throwsA(isA<ZfaMisuseError>()));
      expect(() => fs.read('dangling'), throwsA(isA<ZfaMisuseError>()));
    });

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

    test('delete removes a file and refuses a directory', () async {
      final fs = DefaultFileSystem(root: tmp.path);
      final file = '${tmp.path}/f.dart';
      File(file).writeAsStringSync('x');
      await fs.delete(file);
      expect(File(file), isNot(isFile));

      final dir = Directory('${tmp.path}/nested')..createSync();
      File('${dir.path}/inner.dart').writeAsStringSync('x');
      await expectLater(fs.delete('nested'), throwsA(isA<ZfaMisuseError>()));
      expect(dir, isDirectory); // the directory survives untouched
      expect(File('${dir.path}/inner.dart'), isFile);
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

    test('list and listSync return entries in sorted order', () async {
      final fs = DefaultFileSystem(root: tmp.path);
      await fs.createDir('lib', recursive: true);
      // Created in reverse alphabetical order: an unsorted implementation
      // would leak that order back out.
      for (final name in [
        'j.dart',
        'i.dart',
        'h.dart',
        'g.dart',
        'f.dart',
        'e.dart',
        'd.dart',
        'c.dart',
        'b.dart',
        'a.dart',
      ]) {
        await fs.write('lib/$name', '');
      }
      await fs.write('lib/m/nested.dart', '');

      final lib = real('${tmp.path}/lib');
      final expectedRecursive = [
        '$lib/a.dart',
        '$lib/b.dart',
        '$lib/c.dart',
        '$lib/d.dart',
        '$lib/e.dart',
        '$lib/f.dart',
        '$lib/g.dart',
        '$lib/h.dart',
        '$lib/i.dart',
        '$lib/j.dart',
        '$lib/m',
        '$lib/m/nested.dart',
      ];
      expect(await fs.list('lib', recursive: true), expectedRecursive);
      expect(fs.listSync('lib', recursive: true), expectedRecursive);

      final expectedNonRecursive = [
        '$lib/a.dart',
        '$lib/b.dart',
        '$lib/c.dart',
        '$lib/d.dart',
        '$lib/e.dart',
        '$lib/f.dart',
        '$lib/g.dart',
        '$lib/h.dart',
        '$lib/i.dart',
        '$lib/j.dart',
        '$lib/m',
      ];
      expect(await fs.list('lib'), expectedNonRecursive);
      expect(fs.listSync('lib'), expectedNonRecursive);
    });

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
