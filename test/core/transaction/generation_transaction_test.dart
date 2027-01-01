import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/generation_transaction.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';
import 'package:zuraffa_codegen/src/version.dart';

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

/// An in-memory FS where applying 'bad.txt' fails and rolling 'keep.txt' back
/// to its original fails — to prove a rollback error is reported, not
/// swallowed. The apply of keep.txt to 'new' succeeds.
class _RollbackThrowingFileSystem extends InMemoryFileSystem {
  @override
  Future<void> write(String path, String content) async {
    if (path == 'bad.txt') throw StateError('simulated apply failure');
    if (path == 'keep.txt' && content == 'original') {
      throw StateError('simulated rollback failure');
    }
    await super.write(path, content);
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

    test('a forced create rollback restores the pre-existing file instead of deleting it', () async {
      final inner = InMemoryFileSystem()..seed('a.dart', 'original');
      final fs = ThrowingFileSystem(inner, throwOnWrite: 'b.dart');
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(
          FileOperation.create(
            path: 'a.dart',
            content: 'forced-new',
            force: true,
          ),
        )
        ..add(FileOperation.create(path: 'b.dart', content: 'B'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(
        fs.files['a.dart'],
        'original',
        reason: 'the forced create was rolled back by restoring prior bytes',
      );
    });

    test('a dry run surfaces a conflict and writes nothing', () async {
      final fs = InMemoryFileSystem()..seed('a.dart', 'original');
      final transaction =
          GenerationTransaction(dryRun: true, formatter: FakeFormatter())
            ..add(FileOperation.create(path: 'a.dart', content: 'new'))
            ..add(FileOperation.create(path: 'b.dart', content: 'B'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(result.dryRun, isTrue);
      expect(result.conflicts, isNotEmpty);
      expect(
        fs.files['a.dart'],
        'original',
        reason: 'the conflicting file is untouched',
      );
      expect(fs.files.containsKey('b.dart'), isFalse);
    });

    test('a dry run still formats payloads without writing them', () async {
      final formatter = FakeFormatter();
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(
        dryRun: true,
        formatter: formatter,
      )..add(FileOperation.create(path: 'a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isTrue);
      expect(
        formatter.formatted,
        contains('a.dart'),
        reason: 'dry run formats',
      );
      expect(fs.files, isEmpty, reason: 'but writes nothing');
    });

    test('rejects unnormalized duplicate paths in one batch', () async {
      final fs = InMemoryFileSystem();
      final transaction = GenerationTransaction(formatter: FakeFormatter())
        ..add(FileOperation.create(path: 'lib/a.dart', content: 'x'))
        ..add(FileOperation.create(path: './lib/a.dart', content: 'y'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(
        result.conflicts.any((c) => c.contains('duplicate')),
        isTrue,
        reason: 'lib/a.dart and ./lib/a.dart are the same path',
      );
      expect(fs.files, isEmpty, reason: 'nothing was written');
    });

    test(
      'a rollback failure is reported in TransactionResult.errors',
      () async {
        final fs = _RollbackThrowingFileSystem()..seed('keep.txt', 'original');
        final transaction = GenerationTransaction(formatter: FakeFormatter())
          ..add(
            FileOperation.update(
              path: 'keep.txt',
              content: 'new',
              previousContent: 'original',
            ),
          )
          ..add(FileOperation.create(path: 'bad.txt', content: 'B'));

        final result = await transaction.commit(fs);

        expect(result.success, isFalse);
        expect(
          result.errors.any((e) => e.contains('rollback failed for keep.txt')),
          isTrue,
          reason: 'the failed rollback is reported, not swallowed',
        );
        expect(
          fs.files['keep.txt'],
          'new',
          reason: 'the restore failed, so the new content stands',
        );
      },
    );
  });

  group('GenerationTransaction extension planner conflicts', () {
    /// An extension set that collides with the batch or with itself is a plan
    /// problem no policy resolves, so [commit] refuses it before any extension
    /// is applied and leaves the tree exactly pre-commit.
    GenerationTransaction conflictingTransaction(
      Future<List<FileOperation>> Function(FileSystem, List<FileOperation>)
      planner,
    ) => GenerationTransaction(
      formatter: FakeFormatter(),
      extensionPlanner: planner,
    );

    test('an extension rewriting a batch path is rejected before any write', () async {
      final fs = InMemoryFileSystem();
      final transaction = conflictingTransaction((fileSystem, written) async {
        // The extension re-stages the batch's own path: a duplicate no policy
        // resolves, so it must refuse before writing anything.
        return [written.first.withContent('extended')];
      })..add(FileOperation.create(path: 'lib/a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(
        result.conflicts.any((c) => c.contains('duplicate')),
        isTrue,
        reason: 'the extension path collides with the batch path',
      );
      expect(
        fs.files,
        isEmpty,
        reason: 'the batch rolled back, nothing partial',
      );
    });

    test('two extensions on one path are rejected before any write', () async {
      final fs = InMemoryFileSystem();
      final transaction = conflictingTransaction((fileSystem, written) async {
        return [
          FileOperation.create(path: 'lib/x.dart', content: 'one'),
          FileOperation.create(path: 'lib/x.dart', content: 'two'),
        ];
      })..add(FileOperation.create(path: 'lib/a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(
        result.conflicts.any((c) => c.contains('duplicate')),
        isTrue,
        reason: 'the two extensions share a path',
      );
      expect(
        fs.files,
        isEmpty,
        reason: 'nothing partial — the batch rolled back',
      );
    });

    test('an extension planning against a stale tree is rejected', () async {
      final fs = InMemoryFileSystem()..seed('lib/x.dart', 'disk v1\n');
      final transaction = conflictingTransaction((fileSystem, written) async {
        return [
          FileOperation.update(
            path: 'lib/x.dart',
            content: 'extended',
            previousContent: 'stale v1\n', // does not match the tree
          ),
        ];
      })..add(FileOperation.create(path: 'lib/a.dart', content: 'class A {}'));

      final result = await transaction.commit(fs);

      expect(result.success, isFalse);
      expect(
        result.conflicts.any((c) => c.contains('File modified since planning')),
        isTrue,
        reason: 'the extension update is stale',
      );
      expect(fs.files['lib/a.dart'], isNull, reason: 'the batch rolled back');
      expect(
        fs.files['lib/x.dart'],
        'disk v1\n',
        reason: 'the stale extension never applied',
      );
    });
  });

  group('GenerationTransaction receipts', () {
    /// A transaction wired the way the artifact producers wire it: receipt
    /// policy comes from the proof side, not from the kernel.
    GenerationTransaction receiptTransaction({bool dryRun = false}) =>
        GenerationTransaction(
          dryRun: dryRun,
          formatter: FakeFormatter(),
          extensionPlanner: ReceiptWriter.plan,
        );

    /// Every receipt file the tree holds, keyed by path.
    Map<String, Map<String, Object?>> receipts(InMemoryFileSystem fs) => {
      for (final entry in fs.files.entries)
        if (entry.key.startsWith('.zfa/receipts/'))
          entry.key: jsonDecode(entry.value) as Map<String, Object?>,
    };

    test(
      'a committed .zfa.dart artifact gets a receipt the proof reads',
      () async {
        final fs = InMemoryFileSystem();
        const artifact = 'lib/src/features/product/product_ui_state.zfa.dart';
        final transaction = receiptTransaction()
          ..add(FileOperation.create(path: artifact, content: 'class S {}'));

        final result = await transaction.commit(fs);

        expect(result.success, isTrue);
        final written = receipts(fs);
        expect(written, hasLength(1));
        final receipt = written.values.single;
        expect(receipt['artifact'], artifact);
        expect(
          receipt['sha256'],
          sha256.convert(utf8.encode(fs.files[artifact]!)).toString(),
        );
        expect(receipt['version'], packageVersion);
      },
    );

    test('a non-generated file gets no receipt', () async {
      final fs = InMemoryFileSystem();
      final transaction = receiptTransaction()
        ..add(FileOperation.create(path: 'lib/a.dart', content: 'class A {}'));

      expect((await transaction.commit(fs)).success, isTrue);
      expect(receipts(fs), isEmpty);
    });

    test('regenerating an artifact overwrites its receipt', () async {
      final fs = InMemoryFileSystem();
      const artifact = 'lib/src/features/product/product_ui_state.zfa.dart';
      await (receiptTransaction()
            ..add(FileOperation.create(path: artifact, content: 'v1')))
          .commit(fs);
      final first = fs.files[artifact]!;
      await (receiptTransaction()..add(
            FileOperation.update(
              path: artifact,
              content: 'v2',
              previousContent: first,
            ),
          ))
          .commit(fs);

      final written = receipts(fs);
      expect(written, hasLength(1), reason: 'one receipt per artifact');
      expect(fs.files[artifact], contains('v2'));
      expect(
        written.values.single['sha256'],
        sha256.convert(utf8.encode(fs.files[artifact]!)).toString(),
      );
    });

    test('a dry run writes no receipt', () async {
      final fs = InMemoryFileSystem();
      final transaction = receiptTransaction(dryRun: true)
        ..add(FileOperation.create(path: 'lib/a.zfa.dart', content: 'x'));

      expect((await transaction.commit(fs)).success, isTrue);
      expect(fs.files, isEmpty);
    });

    test('deleting a .zfa.dart artifact removes its receipt', () async {
      final fs = InMemoryFileSystem();
      const artifact = 'lib/src/features/product/product_ui_state.zfa.dart';
      await (receiptTransaction()
            ..add(FileOperation.create(path: artifact, content: 'v1')))
          .commit(fs);
      expect(receipts(fs), hasLength(1));
      final written = fs.files[artifact]!;

      final result =
          await (receiptTransaction()..add(
                FileOperation.delete(path: artifact, previousContent: written),
              ))
              .commit(fs);

      expect(result.success, isTrue);
      expect(receipts(fs), isEmpty);
    });

    test(
      'a receipt write failure rolls the artifact back with the batch',
      () async {
        final inner = InMemoryFileSystem();
        const artifact = 'lib/src/features/product/product_ui_state.zfa.dart';
        final receiptPath = ReceiptWriter.receiptPathFor(artifact);
        final fs = ThrowingFileSystem(inner, throwOnWrite: receiptPath);
        final transaction = receiptTransaction()
          ..add(FileOperation.create(path: artifact, content: 'class S {}'));

        final result = await transaction.commit(fs);

        expect(result.success, isFalse);
        expect(result.errors.single, contains('Commit failed'));
        expect(
          fs.files.containsKey(artifact),
          isFalse,
          reason: 'the artifact is rolled back with its failed receipt',
        );
        expect(fs.files.containsKey(receiptPath), isFalse);
      },
    );

    test(
      'an unnormalized artifact path is receipted under its proof key',
      () async {
        final fs = InMemoryFileSystem();
        const artifact = 'lib/src/features/product/product_ui_state.zfa.dart';
        final transaction = receiptTransaction()
          ..add(
            FileOperation.create(path: './$artifact', content: 'class S {}'),
          );

        expect((await transaction.commit(fs)).success, isTrue);
        final written = receipts(fs);
        expect(written, hasLength(1));
        expect(written.keys.single, ReceiptWriter.receiptPathFor(artifact));
        expect(
          written.values.single['artifact'],
          artifact,
          reason: 'the proof chain keys receipts by a root-relative POSIX path',
        );
      },
    );
  });

  group('the validate/commit docstring contract', () {
    test('validate validates without formatting; commit formats', () async {
      final fs = InMemoryFileSystem();
      final formatter = FakeFormatter();
      final transaction = GenerationTransaction(formatter: formatter)
        ..add(FileOperation.create(path: 'a.dart', content: 'class  A{}'));

      final validated = await transaction.validate(fs);
      expect(validated.success, isTrue);
      expect(
        formatter.formatted,
        isEmpty,
        reason: 'validate() never formats — formatting runs in commit()',
      );

      final committed = await transaction.commit(fs);
      expect(committed.success, isTrue);
      expect(formatter.formatted, ['a.dart']);
      expect(await fs.read('a.dart'), contains('// formatted'));
    });
  });
}
