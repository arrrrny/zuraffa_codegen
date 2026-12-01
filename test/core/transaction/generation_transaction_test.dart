import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/generation_transaction.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';

import '../../support/throwing_file_system.dart';

/// A formatter that records what it was asked to format and can be made to
/// fail on a chosen path — the seam that keeps the tests off real
/// `dart_style` work.
class FakeFormatter implements SourceFormatter {
  FakeFormatter({this.throwOnPath});

  final String? throwOnPath;
  final List<String> formatted = [];

  @override
  String formatDart(String source, {String? path}) {
    if (path == throwOnPath) throw FormatException('unparsable', source);
    formatted.add(path ?? '<none>');
    return '// formatted\n$source';
  }
}

void main() {
  group('GenerationTransaction.validate', () {
    test('reports every conflict with its path', () async {
      final fs = InMemoryFileSystem()..seed('b.dart', 'moved');
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'a.dart', content: 'x'));
      transaction.add(
        FileOperation.update(
          path: 'b.dart',
          content: 'y',
          previousContent: 'orig',
        ),
      );

      final result = await transaction.validate(fs);

      expect(result.success, isFalse);
      expect(result.conflicts, hasLength(1));
      expect(result.conflicts.single, startsWith('b.dart: '));
      expect(result.conflicts.single, contains('modified since planning'));
    });

    test('rejects two operations on one path', () async {
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'a.dart', content: 'x'))
        ..add(FileOperation.create(path: 'a.dart', content: 'y'));

      final result = await transaction.validate(fs);

      expect(result.success, isFalse);
      expect(result.conflicts.single, contains('duplicate operation'));
    });

    test('reports one duplicate conflict per path, however many ops', () async {
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'a.dart', content: 'one'))
        ..add(FileOperation.create(path: 'a.dart', content: 'two'))
        ..add(FileOperation.create(path: 'a.dart', content: 'three'));

      final result = await transaction.validate(fs);

      expect(result.success, isFalse);
      expect(
        result.conflicts,
        hasLength(1),
        reason: 'N operations on one path are one conflict, not N-1',
      );
      expect(result.conflicts.single, startsWith('a.dart: '));
    });

    test(
      'force skips tree-drift detection but keeps duplicate detection',
      () async {
        final fs = InMemoryFileSystem()..seed('b.dart', 'moved');
        final transaction =
            GenerationTransaction(
              conflictPolicy: ConflictPolicy.force,
              formatter: FakeFormatter(),
            )..add(
              FileOperation.update(
                path: 'b.dart',
                content: 'y',
                previousContent: 'orig',
              ),
            );

        expect((await transaction.validate(fs)).success, isTrue);
      },
    );
  });

  group('GenerationTransaction.commit', () {
    test('writes every operation and reports success', () async {
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isTrue);
      expect(result.dryRun, isFalse);
      expect(fs.files, contains('a.dart'));
    });

    test('dry run writes nothing and still reports success', () async {
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(
        dryRun: true,
        formatter: FakeFormatter(),
      )..add(FileOperation.create(path: 'a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isTrue);
      expect(result.dryRun, isTrue);
      expect(fs.files, isEmpty);
    });

    test('formats .dart payloads before writing', () async {
      final formatter = FakeFormatter();
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(formatter: formatter)
        ..add(FileOperation.create(path: 'a.dart', content: 'class A {}'))
        ..add(FileOperation.create(path: 'notes.txt', content: 'plain'));

      await transaction.commit(fs);

      expect(formatter.formatted, ['a.dart']);
      expect(fs.files['a.dart'], startsWith('// formatted'));
      expect(fs.files['notes.txt'], 'plain');
    });

    test('a format failure aborts before any write', () async {
      final fs = InMemoryFileSystem();
      final transaction =
          GenerationTransaction(
              formatter: FakeFormatter(throwOnPath: 'bad.dart'),
            )
            ..add(
              FileOperation.create(path: 'good.dart', content: 'class G {}'),
            )
            ..add(FileOperation.create(path: 'bad.dart', content: 'class ???'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(result.errors.single, contains('Format failed'));
      expect(fs.files, isEmpty);
    });

    test(
      'a write failure rolls back every operation already applied',
      () async {
        final inner = InMemoryFileSystem()..seed('keep.dart', 'original');
        final fs = ThrowingFileSystem(inner, throwOnWrite: 'c.dart');
        final transaction = GenerationTransaction(formatter: FakeFormatter())
          ..add(FileOperation.create(path: 'a.dart', content: 'A'))
          ..add(
            FileOperation.update(
              path: 'keep.dart',
              content: 'rewritten',
              previousContent: 'original',
            ),
          )
          ..add(FileOperation.create(path: 'c.dart', content: 'C'));

        final result = await transaction.commit(fs);

        expect(result.success, isFalse);
        expect(result.errors.single, contains('Commit failed'));
        expect(
          fs.files.containsKey('a.dart'),
          isFalse,
          reason: 'create rolled back',
        );
        expect(fs.files['keep.dart'], 'original', reason: 'update rolled back');
        expect(fs.files.containsKey('c.dart'), isFalse);
      },
    );

    test('a conflict stops the commit without writing anything', () async {
      final fs = InMemoryFileSystem()..seed('b.dart', 'moved');
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'a.dart', content: 'A'))
        ..add(
          FileOperation.update(
            path: 'b.dart',
            content: 'B',
            previousContent: 'orig',
          ),
        );

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(result.conflicts, isNotEmpty);
      expect(fs.files.containsKey('a.dart'), isFalse);
      expect(fs.files['b.dart'], 'moved');
    });

    test('delete removes the file on commit', () async {
      final fs = InMemoryFileSystem()..seed('gone.dart', 'x');
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.delete(path: 'gone.dart', previousContent: 'x'));

      expect((await transaction.commit(fs)).success, isTrue);
      expect(fs.files.containsKey('gone.dart'), isFalse);
    });

    test('append concatenates onto the current content', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'head');
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(
          FileOperation.append(
            path: 'a.dart',
            previousContent: 'head',
            content: ' tail',
          ),
        );

      expect((await transaction.commit(fs)).success, isTrue);
      expect(fs.files['a.dart'], endsWith(' tail'));
    });

    test('append formats the resolved file, not the fragment alone', () async {
      // A lone `}` is a valid append onto a class body but not a valid Dart
      // program on its own: formatting the fragment would abort the batch.
      final fs = InMemoryFileSystem()
        ..seed('a.dart', 'class A {\n  void f() {}\n');
      final transaction =
          GenerationTransaction(formatter: const DartFormatterSeam())..add(
            FileOperation.append(
              path: 'a.dart',
              previousContent: 'class A {\n  void f() {}\n',
              content: '}\n',
            ),
          );

      final result = await transaction.commit(fs);

      expect(result.errors, isEmpty);
      expect(result.success, isTrue);
      expect(fs.files['a.dart'], 'class A {\n  void f() {}\n}\n');
    });

    test(
      'an append fragment that never parses still aborts the batch',
      () async {
        final fs = InMemoryFileSystem()..seed('a.dart', 'class A {}\n');
        final transaction =
            GenerationTransaction(formatter: const DartFormatterSeam())..add(
              FileOperation.append(
                path: 'a.dart',
                previousContent: 'class A {}\n',
                content: 'class ??? {',
              ),
            );

        final result = await transaction.commit(fs);

        expect(result.success, isFalse);
        expect(result.errors.single, contains('Format failed'));
        expect(fs.files['a.dart'], 'class A {}\n');
      },
    );
  });
}
