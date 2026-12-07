/// The receipt digest verifier (ZCG-013 / issue #47).
///
/// [ReceiptVerifier] is the single place a `.zfa/receipts/*.json` artifact's
/// SHA-256 digest is recomputed and compared. [ProofChainRunner] composes it;
/// tests and the `zfa proof` command can use it directly to answer "does this
/// one receipt still match its artifact?".
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'receipt_verifier.zorphy.dart';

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
  /// the receipt is unreadable, names no artifact, or the digest drifts.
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
    if (expected is! String || expected.isEmpty) {
      return ReceiptCheck.fromTrusted(
        artifact: artifact,
        ok: false,
        reason: 'receipt has no sha256 digest',
      );
    }
    final target = File(p.join(root, artifact));
    if (!target.existsSync()) {
      return ReceiptCheck.fromTrusted(
        artifact: artifact,
        ok: false,
        reason: 'artifact not found',
      );
    }
    final actual = sha256.convert(target.readAsBytesSync()).toString();
    if (actual != expected) {
      return ReceiptCheck.fromTrusted(
        artifact: artifact,
        ok: false,
        reason: 'digest drift (expected $expected, found $actual)',
      );
    }
    return ReceiptCheck.fromTrusted(artifact: artifact, ok: true, reason: '');
  }
}
