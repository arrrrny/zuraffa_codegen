import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/conflict_detector.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

import 'package:zuraffa_codegen/src/core/context/file_system.dart';

void main() {
  group('ConflictDetector.hashContent', () {
    test('is stable for the same input and differs for different input', () {
      expect(
        ConflictDetector.hashContent('abc'),
        ConflictDetector.hashContent('abc'),
      );
      expect(
        ConflictDetector.hashContent('abc'),
        isNot(ConflictDetector.hashContent('abd')),
      );
    });

    test('folds each code unit as hash * 31 + unit', () {
      // h starts at 0 and each unit folds in as h = h * 31 + unit, masked to
      // 31 bits: 'ab' = 97 * 31 + 98, 'abc' = (97 * 31 + 98) * 31 + 99.
      expect(ConflictDetector.hashContent('a'), 97);
      expect(ConflictDetector.hashContent('ab'), 3105);
      expect(ConflictDetector.hashContent('abc'), 96354);
    });

    test('stays inside the 31-bit mask', () {
      final hash = ConflictDetector.hashContent('x' * 5000);
      expect(hash, greaterThanOrEqualTo(0));
      expect(hash, lessThan(0x80000000));
    });
  });

  group('ConflictDetector.detectConflict', () {
    test('create conflicts when the file already exists', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'old');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.create(path: 'a.dart', content: 'new'),
        fs,
      );
      expect(conflict, 'File already exists');
    });

    test('create is clean when the file is absent', () async {
      final fs = InMemoryFileSystem();
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.create(path: 'a.dart', content: 'new'),
        fs,
      );
      expect(conflict, isNull);
    });

    test('create passes on an existing file when forced', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'old');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.create(path: 'a.dart', content: 'new', force: true),
        fs,
      );
      expect(conflict, isNull);
    });

    test('update conflicts when the file is missing', () async {
      final fs = InMemoryFileSystem();
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.update(
          path: 'a.dart',
          content: 'new',
          previousContent: 'old',
        ),
        fs,
      );
      expect(conflict, 'File missing');
    });

    test('update conflicts when the content moved since planning', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'edited elsewhere');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.update(
          path: 'a.dart',
          content: 'new',
          previousContent: 'old',
        ),
        fs,
      );
      expect(conflict, 'File modified since planning');
    });

    test('update is clean when the content is unchanged', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'old');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.update(
          path: 'a.dart',
          content: 'new',
          previousContent: 'old',
        ),
        fs,
      );
      expect(conflict, isNull);
    });

    test('update ignores drift when forced', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'edited elsewhere');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.update(
          path: 'a.dart',
          content: 'new',
          previousContent: 'old',
          force: true,
        ),
        fs,
      );
      expect(conflict, isNull);
    });

    test('delete conflicts when the file is missing', () async {
      final fs = InMemoryFileSystem();
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.delete(path: 'a.dart', previousContent: 'old'),
        fs,
      );
      expect(conflict, 'File missing');
    });

    test('delete is clean when the content is unchanged', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'old');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.delete(path: 'a.dart', previousContent: 'old'),
        fs,
      );
      expect(conflict, isNull);
    });

    test('append behaves like update for conflict purposes', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'edited elsewhere');
      final conflict = await ConflictDetector.detectConflict(
        FileOperation.append(
          path: 'a.dart',
          previousContent: 'old',
          content: 'tail',
        ),
        fs,
      );
      expect(conflict, 'File modified since planning');
    });

    test(
      'detects a move the 31-bit hash collides but SHA-256 separates',
      () async {
        // 'nqc' and 'p3c' fold to the same 31-bit hash (109312) but differ
        // under SHA-256; the detector must not call this clean.
        expect(
          ConflictDetector.hashContent('nqc'),
          ConflictDetector.hashContent('p3c'),
        );
        final fs = InMemoryFileSystem()..seed('a.dart', 'p3c');
        final conflict = await ConflictDetector.detectConflict(
          FileOperation.update(
            path: 'a.dart',
            content: 'x',
            previousContent: 'nqc',
          ),
          fs,
        );
        expect(conflict, 'File modified since planning');
      },
    );

    test('detects a move when previousContent is present but expectedHash is null', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'changed');
      final op = FileOperation(
        type: FileOperationType.update,
        path: 'a.dart',
        content: 'new',
        previousContent: 'old',
        // expectedHash intentionally null: the plan still pins the old content.
      );
      expect(
        await ConflictDetector.detectConflict(op, fs),
        'File modified since planning',
      );
    });

    test('forced delete skips the moved-content check but still requires existence', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'edited');
      expect(
        await ConflictDetector.detectConflict(
          FileOperation.delete(
            path: 'a.dart',
            previousContent: 'old',
            force: true,
          ),
          fs,
        ),
        isNull,
        reason: 'force bypasses the content check',
      );
      expect(
        await ConflictDetector.detectConflict(
          FileOperation.delete(path: 'a.dart', previousContent: 'old'),
          fs,
        ),
        'File modified since planning',
      );
    });

    test('delete still requires existence even when forced', () async {
      final fs = InMemoryFileSystem();
      expect(
        await ConflictDetector.detectConflict(
          FileOperation.delete(
            path: 'a.dart',
            previousContent: 'old',
            force: true,
          ),
          fs,
        ),
        'File missing',
      );
    });
  });
}
