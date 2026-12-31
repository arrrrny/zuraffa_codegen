/// Content hashing primitives for the transaction layer.
///
/// A leaf module: it imports nothing from the transaction modules
/// `file_operation` or `conflict_detector`, so those can depend on it without
/// forming an import cycle (issue #2298).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// A stable, order-dependent 31-bit rolling hash of [content].
///
/// The pinned 31-bit hash — retained for API compatibility, with callers and
/// tests pinning its exact values. It is not collision-resistant and must not
/// guard a write; use [contentDigest] for that.
int hashContent(String content) {
  var hash = 0;
  for (final unit in content.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

/// The SHA-256 hex digest of [content], used for conflict detection so a
/// concurrent edit is caught unless an attacker finds a full 256-bit preimage.
String contentDigest(String content) =>
    sha256.convert(utf8.encode(content)).toString();
