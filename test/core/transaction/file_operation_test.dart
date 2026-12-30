import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/transaction/conflict_detector.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

void main() {
  test('create records no previous content and no expected hash', () {
    final op = FileOperation.create(path: 'a.dart', content: 'x');
    expect(op.type, FileOperationType.create);
    expect(op.previousContent, isNull);
    expect(op.expectedHash, isNull);
    expect(op.existedAtPlan, isFalse);
    expect(op.force, isFalse);
  });

  test('update pins the previous content and its hash', () {
    final op = FileOperation.update(
      path: 'a.dart',
      content: 'new',
      previousContent: 'old',
    );
    expect(op.type, FileOperationType.update);
    expect(op.previousContent, 'old');
    expect(op.expectedHash, ConflictDetector.hashContent('old'));
    expect(op.existedAtPlan, isTrue);
  });

  test('append pins the previous content too', () {
    final op = FileOperation.append(
      path: 'a.dart',
      previousContent: 'head',
      content: ' tail',
    );
    expect(op.type, FileOperationType.append);
    expect(op.expectedHash, ConflictDetector.hashContent('head'));
  });

  test('delete records no payload', () {
    final op = FileOperation.delete(path: 'a.dart', previousContent: 'old');
    expect(op.type, FileOperationType.delete);
    expect(op.content, isNull);
    expect(op.existedAtPlan, isTrue);
  });

  test('withContent replaces only the payload', () {
    final op = FileOperation.update(
      path: 'a.dart',
      content: 'new',
      previousContent: 'old',
      force: true,
    );
    final replaced = op.withContent('formatted');
    expect(replaced.content, 'formatted');
    expect(replaced.type, op.type);
    expect(replaced.path, op.path);
    expect(replaced.previousContent, op.previousContent);
    expect(replaced.expectedHash, op.expectedHash);
    expect(replaced.existedAtPlan, op.existedAtPlan);
    expect(replaced.force, isTrue);
  });

  test(
    'resolvedContent resolves each operation type against the current text',
    () {
      expect(
        FileOperation.create(path: 'a', content: 'new').resolvedContent(''),
        'new',
      );
      expect(
        FileOperation.update(
          path: 'a',
          content: 'new',
          previousContent: 'old',
        ).resolvedContent('old'),
        'new',
      );
      expect(
        FileOperation.append(
          path: 'a',
          previousContent: 'old',
          content: 'tail',
        ).resolvedContent('old'),
        'oldtail',
      );
      expect(
        FileOperation.delete(
          path: 'a',
          previousContent: 'old',
        ).resolvedContent('old'),
        '',
      );
    },
  );

  group('apply', () {
    test('create and update write the payload', () async {
      final fs = InMemoryFileSystem()..seed('u.dart', 'old');
      await FileOperation.create(path: 'c.dart', content: 'C').apply(fs);
      await FileOperation.update(
        path: 'u.dart',
        content: 'new',
        previousContent: 'old',
      ).apply(fs);
      expect(fs.files, {'u.dart': 'new', 'c.dart': 'C'});
    });

    test('append concatenates onto the current content', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'head');
      await FileOperation.append(
        path: 'a.dart',
        previousContent: 'head',
        content: ' tail',
      ).apply(fs);
      expect(fs.files['a.dart'], 'head tail');
    });

    test('delete removes the file', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'x');
      await FileOperation.delete(
        path: 'a.dart',
        previousContent: 'x',
      ).apply(fs);
      expect(fs.files, isEmpty);
    });
  });

  group('rollback', () {
    test('create removes the file it wrote', () async {
      final fs = InMemoryFileSystem();
      final op = FileOperation.create(path: 'c.dart', content: 'C');
      await op.apply(fs);
      await op.rollback(fs);
      expect(fs.files, isEmpty);
    });

    test('create rollback is a no-op when the file is already gone', () async {
      final fs = InMemoryFileSystem();
      await FileOperation.create(path: 'c.dart', content: 'C').rollback(fs);
      expect(fs.files, isEmpty);
    });

    test('update and append restore the previous content', () async {
      final updateFs = InMemoryFileSystem()..seed('u.dart', 'new');
      await FileOperation.update(
        path: 'u.dart',
        content: 'new',
        previousContent: 'old',
      ).rollback(updateFs);
      expect(updateFs.files['u.dart'], 'old');

      final appendFs = InMemoryFileSystem()..seed('a.dart', 'head tail');
      await FileOperation.append(
        path: 'a.dart',
        previousContent: 'head',
        content: ' tail',
      ).rollback(appendFs);
      expect(appendFs.files['a.dart'], 'head');
    });

    test('delete restores the removed content', () async {
      final fs = InMemoryFileSystem();
      await FileOperation.delete(
        path: 'd.dart',
        previousContent: 'old',
      ).rollback(fs);
      expect(fs.files['d.dart'], 'old');
    });

    test(
      'an operation without previous content has nothing to restore',
      () async {
        final fs = InMemoryFileSystem();
        await const FileOperation(
          type: FileOperationType.update,
          path: 'x.dart',
        ).rollback(fs);
        expect(fs.files, isEmpty);
      },
    );

    test(
      'a create carrying plan evidence restores the prior content instead of deleting',
      () async {
        // A forced create that clobbered an existing file carries the prior
        // bytes as rollback evidence (existedAtPlan + previousContent);
        // rollback must restore them rather than delete the user's file.
        final fs = InMemoryFileSystem()..seed('a.dart', 'original');
        final op = FileOperation(
          type: FileOperationType.create,
          path: 'a.dart',
          content: 'forced-new',
          previousContent: 'original',
          existedAtPlan: true,
        );
        await op.apply(fs);
        expect(fs.files['a.dart'], 'forced-new');
        await op.rollback(fs);
        expect(fs.files['a.dart'], 'original', reason: 'restored, not deleted');
      },
    );
  });

  test('detectConflict delegates to the shared detector', () async {
    final fs = InMemoryFileSystem()..seed('a.dart', 'old');
    expect(
      await FileOperation.create(
        path: 'a.dart',
        content: 'x',
      ).detectConflict(fs),
      'File already exists',
    );
  });
}
