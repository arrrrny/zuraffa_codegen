import 'dart:io';

import 'package:test/test.dart';

/// The `zorphy_annotation` version this checkout's lockfile pins.
///
/// A throwaway fixture package must resolve exactly the annotation package this
/// repo locks (AGENTS.md): the emitted code compiles under analysis with a newer
/// one but not under the VM, and the failure surfaces as an opaque compile error
/// deep inside a temp directory.
///
/// Both bootstrap suites build that fixture, so the pin lives here instead of
/// once per file — two copies of a pin is how one of them silently stops
/// matching the lock.
///
/// **There is no fallback.** A missing lockfile or an unparsable entry fails the
/// test with the reason, because the whole point of reading the lock is to
/// refuse a guess: a `^3.0.3` default would quietly resolve an annotation the
/// kernel cannot compile against, which is the defect this helper exists to
/// prevent.
String lockedZorphyAnnotation() {
  final lock = File('pubspec.lock');
  if (!lock.existsSync()) {
    fail(
      'pubspec.lock is missing, so the zorphy_annotation pin cannot be read. '
      'Run `dart pub get` first — this fixture must resolve the locked version.',
    );
  }
  final contents = lock.readAsStringSync();
  final match = RegExp(
    r'  zorphy_annotation:\n(?:.*\n)*?    version: "([^"]+)"',
  ).firstMatch(contents);
  final version = match?.group(1);
  if (version == null) {
    fail(
      'pubspec.lock has no parsable zorphy_annotation entry, so the fixture '
      'cannot be pinned to what this checkout resolves.',
    );
  }
  return version;
}
