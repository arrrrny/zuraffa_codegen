import 'dart:io';

import 'package:test/test.dart';

import 'file_matchers.dart';

/// Pins the property the port exists for (issue #163): an assertion on an
/// emitted tree must fail **and name the path** when the entity is missing,
/// never pass because the matcher only looked at the object's runtime type.
void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('file_matchers-'));
  tearDown(() => tmp.deleteSync(recursive: true));

  group('entity-kind matchers require the entity to exist', () {
    test('a missing emitted file fails as a file-existence failure', () {
      // This is the assertion that replaced
      // `expect(File(p).existsSync(), isTrue)`.
      final missing = File('${tmp.path}/lib/src/domain/missing.zfa.dart');

      expect(
        () => expect(missing, isFile),
        throwsA(
          isA<TestFailure>()
              .having(
                (failure) => failure.message,
                'message',
                contains(missing.path),
              )
              // The hand-rolled form printed `Actual: <false>`; the port must
              // not degrade back to a bare boolean.
              .having(
                (failure) => failure.message,
                'message',
                isNot(contains('<false>')),
              ),
        ),
      );
    });

    test('a missing directory fails naming the path', () {
      final missing = Directory('${tmp.path}/lib/src');

      expect(
        () => expect(missing, isDirectory),
        throwsA(
          isA<TestFailure>().having(
            (failure) => failure.message,
            'message',
            contains(missing.path),
          ),
        ),
      );
    });

    test('a present file satisfies isFile and not isDirectory', () {
      final file = File('${tmp.path}/emitted.zfa.dart')..writeAsStringSync('');

      expect(file, isFile);
      expect(file, isNot(isDirectory));
    });

    test('a directory satisfies isDirectory and not isFile', () {
      final dir = Directory('${tmp.path}/lib/src')..createSync(recursive: true);

      expect(dir, isDirectory);
      expect(dir, isNot(isFile));
    });

    test('a File at a directory path is not isFile', () {
      Directory('${tmp.path}/d').createSync();

      expect(File('${tmp.path}/d'), isNot(isFile));
    });

    test('the negative form of the replaced assertion is isNot(isFile)', () {
      final file = File('${tmp.path}/gone.dart')..writeAsStringSync('');
      expect(file, isFile);

      file.deleteSync();

      expect(file, isNot(isFile));
    });

    test('a link satisfies isLink and exists', () {
      final target = File('${tmp.path}/target.dart')..writeAsStringSync('');
      final link = Link('${tmp.path}/link.dart')..createSync(target.path);

      expect(link, isLink);
      expect(link, isNot(isFile));
    });
  });

  group('path and stat matchers', () {
    test('hasPath and isFileSystemEntity describe the same entity', () {
      final file = File('${tmp.path}/a.dart')..writeAsStringSync('');

      expect(file, hasPath(file.path));
      expect(file, isFileSystemEntity);
      expect(file, exists);
      expect(File('${tmp.path}/gone.dart'), isNot(exists));
    });

    test('isFileStat matches File.statSync()', () {
      final file = File('${tmp.path}/a.dart')..writeAsStringSync('x');

      expect(file.statSync(), isFileStat);
    });
  });

  group('exception matchers', () {
    test('reading a missing file throws a FileSystemException', () {
      final missing = File('${tmp.path}/missing.dart');

      expect(() => missing.readAsStringSync(), throwsFileSystemException());
      expectFileSystemException(null, () => missing.readAsStringSync());
    });

    test('an OS error code narrows the match', () {
      final missing = File('${tmp.path}/missing.dart');
      int? osErrorCode;
      try {
        missing.readAsStringSync();
      } on FileSystemException catch (exception) {
        osErrorCode = exception.osError?.errorCode;
      }
      expect(
        osErrorCode,
        isNotNull,
        reason: 'the platform must report an OS error for a missing file',
      );

      expect(
        () => missing.readAsStringSync(),
        throwsFileSystemException(osErrorCode),
      );
      expect(
        () => missing.readAsStringSync(),
        isNot(throwsFileSystemException(osErrorCode! + 1)),
      );
    });
  });
}
