import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/pre_commit_pipeline.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Gates 1–4 of the pre-commit pipeline (zuraffa_codegen#126): a generation
/// batch is validated before a byte reaches the tree. These pin the fail-closed
/// non-empty-plan gate, the byte-identical guarantee on a rejected batch, and
/// the SHA-256 receipt Gate 4 writes on success.
void main() {
  group('Gate 1 — non-empty plan', () {
    test('a 0-op plan without opt-in raises EmptyPlanException', () {
      final pipeline = PreCommitPipeline();
      expect(
        () => pipeline.run(
          plan: const PlanBatch(pluginLabel: 'state', operations: []),
        ),
        throwsA(
          isA<EmptyPlanException>().having(
            (e) => e.fixHint,
            'fixHint',
            contains('allowEmptyReason'),
          ),
        ),
      );
    });

    test('the raised error is the typed ZfaMisuseError family', () {
      final pipeline = PreCommitPipeline();
      expect(
        () => pipeline.run(
          plan: const PlanBatch(pluginLabel: 'state', operations: []),
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test(
      'an empty plan with a reason is allowed and carries the reason',
      () async {
        final pipeline = PreCommitPipeline();
        final outcome = await pipeline.run(
          plan: const PlanBatch(
            pluginLabel: 'state',
            operations: [],
            allowEmptyReason: 'no stateful slice in this target',
          ),
          fileSystem: _MemoryFileSystem(),
        );
        expect(outcome.success, isTrue);
        expect(outcome.emptyPlanReason, 'no stateful slice in this target');
      },
    );

    test('a non-empty plan never trips the empty-plan gate', () async {
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/a.dart', content: 'void a() {}\n'),
          ],
        ),
        fileSystem: _MemoryFileSystem(),
      );
      expect(outcome.success, isTrue);
      expect(outcome.emptyPlanReason, isNull);
    });
  });

  group('Gate 2 — archetype validation', () {
    test('a rejecting delegate fails the batch closed', () async {
      final pipeline = PreCommitPipeline(
        archetypeValidator: _RejectingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(
              path: 'lib/product.dart',
              content:
                  r'class Product {} // @ZorphyEntity without $ prefix'
                  '\n',
            ),
          ],
        ),
        fileSystem: _MemoryFileSystem(),
      );
      expect(outcome.success, isFalse);
      expect(outcome.gate, 'archetype');
      expect(outcome.diagnostics.join('\n'), contains('ZORPHY_TEST_E001'));
    });

    test(
      'an unavailable delegate fails closed and names the dependency',
      () async {
        final pipeline = PreCommitPipeline(
          archetypeValidator: UnavailableArchetypeValidator(
            reason: 'zorphy 3.0.3 does not export ZorphyArchetypeValidator',
          ),
        );
        final outcome = await pipeline.run(
          plan: PlanBatch(
            pluginLabel: 'entity',
            operations: [
              PlannedFile(
                path: 'lib/product.dart',
                content: 'class \$Product {}\n',
              ),
            ],
          ),
          fileSystem: _MemoryFileSystem(),
        );
        expect(outcome.success, isFalse);
        expect(outcome.gate, 'archetype');
        expect(
          outcome.diagnostics.join('\n'),
          contains('ZorphyArchetypeValidator'),
        );
      },
    );

    test('a passing delegate lets the batch through', () async {
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(
              path: 'lib/product.dart',
              content: 'class \$Product {}\n',
            ),
          ],
        ),
        fileSystem: _MemoryFileSystem(),
      );
      expect(outcome.success, isTrue);
    });
  });

  group('Gate 3 — format', () {
    test('a format failure fails closed as a format outcome', () async {
      final pipeline = PreCommitPipeline(
        formatter: _ThrowingFormatter(),
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/broken.dart', content: 'void ( {\n'),
          ],
        ),
        fileSystem: _MemoryFileSystem(),
      );
      expect(outcome.success, isFalse);
      expect(outcome.gate, 'format');
      expect(outcome.diagnostics.join('\n'), contains('format failed'));
    });
  });

  group('Gate 4 — atomic commit + receipt', () {
    test('a failing gate leaves the tree byte-identical', () async {
      final fs = _MemoryFileSystem()
        ..files['lib/keep.dart'] = 'original bytes\n';
      final before = Map.of(fs.files);
      final pipeline = PreCommitPipeline(
        archetypeValidator: _RejectingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/keep.dart', content: 'mutated bytes\n'),
          ],
        ),
        fileSystem: fs,
      );
      expect(outcome.success, isFalse);
      expect(fs.files, before, reason: 'a rejected batch writes nothing');
    });

    test('a successful commit writes a SHA-256 receipt', () async {
      final fs = _MemoryFileSystem();
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/a.zfa.dart', content: 'void a() {}\n'),
          ],
        ),
        fileSystem: fs,
      );
      expect(outcome.success, isTrue);
      expect(outcome.receiptPath, isNotNull);
      final receipt = fs.files[outcome.receiptPath!];
      expect(receipt, isNotNull);
      expect(receipt, contains('sha256'));
      expect(receipt, contains('lib/a.zfa.dart'));
      expect(receipt, contains('"version"'));
    });

    test(
      'the receipts it writes are the proof.v2 shape the proof chain reads',
      () async {
        final root = Directory.systemTemp.createTempSync('zfa_pipeline_proof_');
        addTearDown(() {
          if (root.existsSync()) root.deleteSync(recursive: true);
        });
        final fs = _DiskFileSystem(root);
        final pipeline = PreCommitPipeline(
          archetypeValidator: _AcceptingArchetypeValidator(),
        );
        final outcome = await pipeline.run(
          plan: PlanBatch(
            pluginLabel: 'entity',
            operations: [
              PlannedFile(path: 'lib/a.zfa.dart', content: 'void a() {}\n'),
              PlannedFile(path: 'lib/b.zfa.dart', content: 'void b() {}\n'),
            ],
          ),
          fileSystem: fs,
        );
        expect(outcome.success, isTrue);
        expect(outcome.receiptPaths, hasLength(2));

        // Writer shape == verifier shape: every receipt names one artifact
        // and pins that artifact's own SHA-256.
        for (final receiptPath in outcome.receiptPaths) {
          final receipt = jsonDecode(
            File(p.join(root.path, receiptPath)).readAsStringSync(),
          ) as Map<String, Object?>;
          final artifact = receipt['artifact'] as String;
          final digest = sha256
              .convert(File(p.join(root.path, artifact)).readAsBytesSync())
              .toString();
          expect(receipt['sha256'], digest, reason: 'receipt for $artifact');
        }

        // The chain over the committed tree is clean: no ZFA_RECEIPT_MISSING
        // for an artifact the writer just attested.
        final report = await ProofChainRunner(root: root.path)
            .runReport(projectRoot: root.path);
        expect(
          report.passed,
          isTrue,
          reason: report.diagnostics
              .map((d) => '${d.code} ${d.filePath}')
              .join('\n'),
        );
        expect(report.exitCode, ProofChainRunner.exitClean);
      },
    );

    test('regenerating a changed artifact overwrites its receipt instead of '
        'leaving stale drift', () async {
      final root = Directory.systemTemp.createTempSync('zfa_pipeline_regen_');
      addTearDown(() {
        if (root.existsSync()) root.deleteSync(recursive: true);
      });
      final fs = _DiskFileSystem(root);
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );

      Future<PipelineOutcome> generate(String content) => pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [PlannedFile(path: 'lib/a.zfa.dart', content: content)],
        ),
        fileSystem: fs,
      );

      final first = await generate('void a() {}\n');
      final second = await generate('void a() { final x = 1; }\n');
      expect(first.success, isTrue);
      expect(second.success, isTrue);
      // One stable name per artifact: the regeneration reused the path.
      expect(second.receiptPaths, first.receiptPaths);

      // A digest-named receipt would survive beside the new one and fail
      // the drift phase forever (#727).
      final report = await ProofChainRunner(root: root.path)
          .runReport(projectRoot: root.path);
      expect(
        report.passed,
        isTrue,
        reason: report.diagnostics
            .map((d) => '${d.code} ${d.filePath}')
            .join('\n'),
      );
      expect(report.exitCode, ProofChainRunner.exitClean);
    });

    test('a mid-batch write failure rolls the written files back', () async {
      final fs = _MemoryFileSystem()
        ..files['lib/a.dart'] = 'original a\n'
        ..files['lib/b.dart'] = 'original b\n'
        ..failWriteOn = 'lib/c.dart';
      final before = Map.of(fs.files);
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/a.dart', content: 'void a() {}\n'),
            PlannedFile(path: 'lib/b.dart', content: 'void b() {}\n'),
            PlannedFile(path: 'lib/c.dart', content: 'void c() {}\n'),
          ],
        ),
        fileSystem: fs,
      );
      expect(outcome.success, isFalse);
      expect(outcome.gate, 'commit');
      expect(
        fs.files,
        before,
        reason: 'a mid-batch write failure restores the prior tree',
      );
    });

    test(
      'a failed rollback restore is named in the commit diagnostics',
      () async {
        final fs = _MemoryFileSystem()
          ..files['lib/a.dart'] = 'void a() {}\n'
          ..files['lib/b.dart'] = 'void b() {}\n'
          ..failWriteOn = 'lib/c.dart'
          ..failRestoreOn = 'lib/a.dart';
        final pipeline = PreCommitPipeline(
          archetypeValidator: _AcceptingArchetypeValidator(),
        );
        final outcome = await pipeline.run(
          plan: PlanBatch(
            pluginLabel: 'entity',
            operations: [
              PlannedFile(
                path: 'lib/a.dart',
                content: 'void a() { final x = 1; }\n',
              ),
              PlannedFile(
                path: 'lib/b.dart',
                content: 'void b() { final y = 2; }\n',
              ),
              PlannedFile(path: 'lib/c.dart', content: 'void c() {}\n'),
            ],
          ),
          fileSystem: fs,
        );
        expect(outcome.success, isFalse);
        expect(outcome.gate, 'commit');
        expect(
          outcome.diagnostics.any(
            (d) => d.contains('rollback failed for lib/a.dart'),
          ),
          isTrue,
          reason: 'the failed restore is reported, not swallowed',
        );
        expect(
          fs.files['lib/b.dart'],
          'void b() {}\n',
          reason: 'the restorable file was rolled back',
        );
      },
    );
  });

  group('Gate 4 — rollback of creates and receipt schema (zuraffa_codegen#2073)', () {
    test('a newly created file is deleted when a later write fails', () async {
      final fs = _MemoryFileSystem()
        ..files['lib/a.dart'] = 'original a\n'
        ..failWriteOn = 'lib/c.dart';
      final before = Map.of(fs.files);
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [
            PlannedFile(path: 'lib/a.dart', content: 'void a() {}\n'),
            PlannedFile(path: 'lib/b.dart', content: 'void b() {}\n'),
            PlannedFile(path: 'lib/c.dart', content: 'void c() {}\n'),
          ],
        ),
        fileSystem: fs,
      );
      expect(outcome.success, isFalse);
      expect(outcome.gate, 'commit');
      expect(
        fs.files.containsKey('lib/b.dart'),
        isFalse,
        reason:
            'a newly created file must be deleted on rollback, not left behind',
      );
      expect(
        fs.files,
        before,
        reason: 'the tree is restored to its prior state',
      );
    });

    test(
      'a receipt write failure rolls back the artifacts and earlier receipts',
      () async {
        final fs = _MemoryFileSystem();
        final pipeline = PreCommitPipeline(
          archetypeValidator: _AcceptingArchetypeValidator(),
        );
        fs.failWritePrefix = '.zfa/receipts/';
        final outcome = await pipeline.run(
          plan: PlanBatch(
            pluginLabel: 'entity',
            operations: [
              PlannedFile(path: 'lib/a.zfa.dart', content: 'void a() {}\n'),
              PlannedFile(path: 'lib/b.zfa.dart', content: 'void b() {}\n'),
            ],
          ),
          fileSystem: fs,
        );
        expect(outcome.success, isFalse);
        expect(outcome.gate, 'commit');
        expect(
          fs.files,
          isEmpty,
          reason: 'artifacts and every earlier receipt roll back',
        );
      },
    );

    test('emitted receipts match ReceiptWriter.plan byte-for-byte (version + '
        'normalized path)', () async {
      final root = Directory.systemTemp.createTempSync(
        'zfa_pipeline_receipt_schema_',
      );
      addTearDown(() {
        if (root.existsSync()) root.deleteSync(recursive: true);
      });
      final fs = _DiskFileSystem(root);
      final pipeline = PreCommitPipeline(
        archetypeValidator: _AcceptingArchetypeValidator(),
      );
      final content = 'void a() {}\n';
      final outcome = await pipeline.run(
        plan: PlanBatch(
          pluginLabel: 'entity',
          operations: [PlannedFile(path: 'lib/a.zfa.dart', content: content)],
        ),
        fileSystem: fs,
      );
      expect(outcome.success, isTrue);

      // ReceiptWriter.plan over the committed artifact, on the committed tree.
      final repoFs = FileSystem.create(root: root.path);
      final committed = await repoFs.read('lib/a.zfa.dart');
      final expected = await ReceiptWriter.plan(repoFs, [
        FileOperation.create(path: 'lib/a.zfa.dart', content: committed),
      ]);
      expect(expected, hasLength(1));
      final expectedPath = expected.single.path;
      final expectedBody = expected.single.content;

      final onDisk = File(p.join(root.path, expectedPath)).readAsStringSync();
      expect(
        onDisk,
        expectedBody,
        reason: 'receipt bytes equal ReceiptWriter.plan output',
      );
      final receipt = jsonDecode(onDisk) as Map<String, Object?>;
      expect(
        receipt['version'],
        packageVersion,
        reason: 'receipt carries packageVersion',
      );
      expect(
        receipt['artifact'],
        'lib/a.zfa.dart',
        reason: 'receipt names the normalized artifact path',
      );
      expect(
        receipt['sha256'],
        sha256.convert(utf8.encode(committed)).toString(),
      );
    });
  });
}

/// A minimal in-memory [PipelineFileSystem] for the gate tests.
class _MemoryFileSystem implements PipelineFileSystem {
  final Map<String, String> files = {};

  /// When set, [write] throws for this exact path, simulating a mid-batch I/O
  /// error.
  String? failWriteOn;

  /// When set, [write] throws for any path with this prefix — used to fail a
  /// receipt write by directory (zuraffa_codegen#2073).
  String? failWritePrefix;

  /// When set, the rollback write to this path throws after the batch already
  /// failed, simulating a restore that cannot un-write the file.
  String? failRestoreOn;

  bool _batchFailed = false;

  @override
  Future<String?> read(String path) async => files[path];

  @override
  Future<void> write(String path, String content) async {
    if (path == failWriteOn) {
      _batchFailed = true;
      throw StateError('simulated write failure for $path');
    }
    if (failWritePrefix != null && path.startsWith(failWritePrefix!)) {
      throw StateError('simulated write failure for $path');
    }
    if (_batchFailed && path == failRestoreOn) {
      throw StateError('simulated rollback failure for $path');
    }
    files[path] = content;
  }

  @override
  Future<void> delete(String path) async => files.remove(path);
}

/// A real-disk [PipelineFileSystem], so a committed batch can be handed to the
/// proof chain that reads the same tree.
class _DiskFileSystem implements PipelineFileSystem {
  _DiskFileSystem(this.root);

  final Directory root;

  File _file(String path) => File(p.join(root.path, path));

  @override
  Future<String?> read(String path) async {
    final file = _file(path);
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  @override
  Future<void> write(String path, String content) async {
    final file = _file(path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  @override
  Future<void> delete(String path) async {
    final file = _file(path);
    if (file.existsSync()) file.deleteSync();
  }
}

/// A [SourceFormatter] that always throws, to exercise Gate 3's fail-closed path.
class _ThrowingFormatter implements SourceFormatter {
  @override
  String formatDart(String source, {String? path}) =>
      throw StateError('cannot parse $path');
}

class _RejectingArchetypeValidator implements ArchetypeValidator {
  @override
  bool get available => true;

  @override
  List<ArchetypeDiagnostic> validate(String source, {required String path}) =>
      const [
        ArchetypeDiagnostic(
          code: 'ZORPHY_TEST_E001',
          message: 'archetype missing \$ prefix',
          fixHint: 'rename the class',
        ),
      ];
}

class _AcceptingArchetypeValidator implements ArchetypeValidator {
  @override
  bool get available => true;

  @override
  List<ArchetypeDiagnostic> validate(String source, {required String path}) =>
      const [];
}
