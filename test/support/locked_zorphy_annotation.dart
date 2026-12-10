import 'dart:io';

/// The `zorphy_annotation` version this checkout locks.
///
/// The throwaway fixtures the compiles-clean gates write must resolve exactly
/// the annotation package this repo's lockfile pins (AGENTS.md): a newer one
/// declares extensions that clash with `zuraffa_core`'s for the same members,
/// and the emitted code compiles under analysis but not under the VM.
///
/// Fails loudly rather than falling back: a silent default resolves a version
/// the lock never chose, which is the drift this helper exists to stop.
String lockedZorphyAnnotation() {
  final lock = File('pubspec.lock');
  if (!lock.existsSync()) {
    throw StateError(
      'pubspec.lock not found: run from the package root '
      '(the compiles-clean fixture must resolve the locked annotation version)',
    );
  }
  final match = RegExp(
    r'  zorphy_annotation:\n(?:.*\n)*?    version: "([^"]+)"',
  ).firstMatch(lock.readAsStringSync());
  final version = match?.group(1);
  if (version == null) {
    throw StateError(
      'could not read zorphy_annotation from pubspec.lock: '
      'the lock format changed, update lockedZorphyAnnotation()',
    );
  }
  return version;
}
