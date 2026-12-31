/// The receipt digest verifier and writer (ZCG-013 / issue #47).
///
/// [ReceiptVerifier] is the single place a `.zfa/receipts/*.json` artifact's
/// SHA-256 digest is recomputed and compared. [ReceiptWriter] is its writing
/// half: the receipt layout, the JSON schema and the mutations a generation
/// batch stages. [ProofChainRunner] composes both; tests and the `zfa proof`
/// command can use them directly to answer "does this one receipt still match
/// its artifact?".
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../core/context/file_system.dart';
import '../core/transaction/file_operation.dart';
import '../version.dart';

part 'receipt_verifier.zorphy.dart';

/// A repo-relative path with every separator folded to POSIX `/`.
///
/// Windows emits `\` from `p.relative`; every POSIX comparison, allowlist key
/// and receipt key in the proof chain folds here once instead of at each call
/// site (zuraffa_codegen#2293). Pure string folding — no filesystem access — so
/// it is safe to apply to a path before it is compared or looked up.
String normalizeRepoPath(String path) => path.replaceAll(r'\', '/');

/// One receipt's verification verdict.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ReceiptCheck`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ReceiptCheck {
  /// Creates a verdict.
  const $ReceiptCheck({
    required this.artifact,
    required this.ok,
    required this.reason,
  });

  /// The artifact path the receipt pins.
  final String artifact;

  /// True when the on-disk digest matches the receipt.
  final bool ok;

  /// A one-line explanation; empty when [ok].
  final String reason;
}

/// Recomputes and compares receipt digests.
final class ReceiptVerifier {
  /// Creates a verifier over [root].
  const ReceiptVerifier({required this.root});

  /// The source tree the receipts live under.
  final String root;

  /// Reads the receipt at [receiptPath] and checks its artifact.
  ///
  /// Returns a [ReceiptCheck] with [ReceiptCheck.ok] false and a [reason] when
  /// the receipt is unreadable, names no artifact, names an artifact that
  /// escapes [root] (an absolute or `../` path), or the digest drifts. The
  /// artifact is resolved inside [root] and never read outside it. The bytes
  /// are decoded here and graded by [checkParsed], which is also the entry
  /// point the proof chain's single-pass drift phase uses, so a receipt can
  /// be read and decoded exactly once per run (issue #2308).
  ReceiptCheck check(String receiptPath) {
    final file = File(
      p.isAbsolute(receiptPath) ? receiptPath : p.join(root, receiptPath),
    );
    if (!file.existsSync()) {
      return ReceiptCheck.fromTrusted(
        artifact: receiptPath,
        ok: false,
        reason: 'receipt not found',
      );
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException {
      return ReceiptCheck.fromTrusted(
        artifact: receiptPath,
        ok: false,
        reason: 'receipt is not valid JSON',
      );
    }
    return checkParsed(decoded, receiptPath);
  }

  /// Verifies a receipt whose JSON is already [decoded], without re-reading or
  /// re-decoding the file.
  ///
  /// The proof chain's drift phase passes the decoded receipt its single pass
  /// over `.zfa/receipts/*.json` produced, so every receipt file is read and
  /// jsonDecode'd exactly once per [ProofChainRunner] run (issue #2308).
  /// [receiptPath] is the receipt's own path: it names the artifact in the
  /// verdicts of a receipt that names none, and it is what a non-object
  /// document is reported against.
  ReceiptCheck checkParsed(Object? decoded, String receiptPath) {
    if (decoded is! Map) {
      return ReceiptCheck.fromTrusted(
        artifact: receiptPath,
        ok: false,
        reason: 'receipt is not a JSON object',
      );
    }
    final artifact = decoded['artifact'];
    final expected = decoded['sha256'];
    if (artifact is! String || artifact.isEmpty) {
      return ReceiptCheck.fromTrusted(
        artifact: receiptPath,
        ok: false,
        reason: 'receipt names no artifact',
      );
    }
    // Fold the artifact to POSIX before resolving or pairing it: a receipt
    // written with Windows separators must resolve and pair like a POSIX one
    // (zuraffa_codegen#2293).
    final normalized = ReceiptWriter.normalizeArtifact(artifact);
    if (expected is! String || expected.isEmpty) {
      return ReceiptCheck.fromTrusted(
        artifact: normalized,
        ok: false,
        reason: 'receipt has no sha256 digest',
      );
    }
    // Resolve the artifact inside [root] and refuse it before any disk access
    // when it escapes: an absolute path or a `../` traversal would otherwise
    // read arbitrary files outside the tree the receipts belong to.
    final rootDir = p.canonicalize(root);
    final targetPath = p.canonicalize(
      p.isAbsolute(normalized) ? normalized : p.join(rootDir, normalized),
    );
    if (!p.isWithin(rootDir, targetPath)) {
      return ReceiptCheck.fromTrusted(
        artifact: normalized,
        ok: false,
        reason: 'artifact escapes project root',
      );
    }
    final target = File(targetPath);
    if (!target.existsSync()) {
      return ReceiptCheck.fromTrusted(
        artifact: normalized,
        ok: false,
        reason: 'artifact not found',
      );
    }
    final actual = sha256.convert(target.readAsBytesSync()).toString();
    if (actual != expected) {
      return ReceiptCheck.fromTrusted(
        artifact: normalized,
        ok: false,
        reason: 'digest drift (expected $expected, found $actual)',
      );
    }
    return ReceiptCheck.fromTrusted(artifact: normalized, ok: true, reason: '');
  }
}

/// Plans the `.zfa/receipts` mutations that pin the generated artifacts a
/// generation batch writes.
///
/// The layout and the receipt JSON schema live here, beside [ReceiptVerifier]
/// and [ProofChainRunner] that read them back. A transaction stays about
/// *when* bytes reach the disk: it takes [plan] as a batch extension and stages
/// whatever operations it returns into the same rollback scope.
final class ReceiptWriter {
  const ReceiptWriter._();

  /// Where the proof chain reads receipts from, repo-relative.
  static const String receiptDirectory = '.zfa/receipts';

  /// The generated-part suffix the proof chain pairs with a receipt.
  static const String generatedArtifactSuffix = '.zfa.dart';

  /// [artifact] as a repo-relative POSIX path, the key the proof chain uses.
  ///
  /// A `./`-prefixed or `dir/../` path normalizes to the same key the proof
  /// chain derives with `p.relative`, so its receipt is found instead of the
  /// artifact being reported missing.
  static String normalizeArtifact(String artifact) =>
      p.posix.normalize(normalizeRepoPath(artifact));

  /// One receipt path per artifact, named by the artifact path's digest.
  static String receiptPathFor(String artifact) =>
      '$receiptDirectory/'
      '${sha256.convert(utf8.encode(normalizeArtifact(artifact)))}.json';

  /// The receipt mutations pinning the generated artifacts in [written].
  ///
  /// `zfa proof check` pairs every `lib/**/*.zfa.dart` artifact with a
  /// `.zfa/receipts/*.json` entry carrying its `artifact` path and SHA-256;
  /// without one it reports `ZFA_RECEIPT_MISSING` (zuraffa_codegen#728). The
  /// commit is the only point where the final bytes exist, so it plans them
  /// here. A receipt is named by its artifact path's digest — one file per
  /// artifact, overwritten on regeneration — so a stale digest is never left
  /// behind to be reported as drift. Deleting an artifact *through this batch*
  /// deletes its receipt; an artifact removed out of band leaves the receipt
  /// behind, and the proof chain reports it as drift.
  static Future<List<FileOperation>> plan(
    FileSystem fileSystem,
    List<FileOperation> written,
  ) async {
    final receipts = <FileOperation>[];
    for (final operation in written) {
      final artifact = normalizeArtifact(operation.path);
      if (!artifact.endsWith(generatedArtifactSuffix)) continue;
      final receiptPath = receiptPathFor(artifact);
      final previous = await fileSystem.exists(receiptPath)
          ? await fileSystem.read(receiptPath)
          : null;
      if (operation.type == FileOperationType.delete) {
        if (previous != null) {
          receipts.add(
            FileOperation.delete(path: receiptPath, previousContent: previous),
          );
        }
        continue;
      }
      final content = operation.content;
      if (content == null) continue;
      final receipt = const JsonEncoder.withIndent('  ').convert({
        'artifact': artifact,
        'sha256': sha256.convert(utf8.encode(content)).toString(),
        'version': packageVersion,
      });
      receipts.add(
        previous == null
            ? FileOperation.create(path: receiptPath, content: receipt)
            : FileOperation.update(
                path: receiptPath,
                content: receipt,
                previousContent: previous,
              ),
      );
    }
    return receipts;
  }
}
