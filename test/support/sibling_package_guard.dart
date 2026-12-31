import 'dart:io';

import 'package:test/test.dart';

import 'zuraffa_core_gate.dart';

/// Resolves the sibling workspace package [pkgName] from this package's
/// `.dart_tool/package_config.json`, or returns `null` when it is not present
/// or its root no longer exists.
///
/// This is the ONE shared guard every compiles-clean gate uses instead of a
/// local copy of the resolution plus a silent `markTestSkipped`. A missing
/// sibling package used to let the gate report green (`~skipped`) when the
/// workspace or an SDK tool was absent — a silent hole in CI. Under
/// `Platform.environment['CI'] == 'true'` the helper fails with
/// `Required sibling workspace <pkg> missing in CI` instead; outside CI it
/// still skips, preserving the local hermetic-run behavior.
///
/// Resolution is delegated to `zuraffa_core_gate.resolvedPackageRoot` so every
/// gate resolves a sibling exactly once and the copies cannot drift apart.
///
/// When the result is non-null the caller proceeds; when it is null the helper
/// has already skipped (non-CI) or failed (CI), so the caller returns.
Directory? requireSiblingPackageOrFailInCi(String pkgName) {
  final root = resolvedPackageRoot(pkgName);
  if (root != null) return root;
  if (Platform.environment['CI'] == 'true') {
    fail('Required sibling workspace $pkgName missing in CI');
  }
  markTestSkipped(
    '$pkgName package root not resolvable from package_config.json — '
    'the compiles-clean gate needs the resolved $pkgName dependency',
  );
  return null;
}
