/// The formatting seam [GenerationTransaction] commits through.
///
/// Generated Dart is never written unformatted: a transaction formats every
/// `.dart` payload first, and a payload that cannot be parsed aborts the
/// whole batch. [DartFormatterSeam] is the only implementation the kernel
/// ships; tests substitute a fake so they never pay a real format.
library;

import 'package:dart_style/dart_style.dart';

/// The `sdk:` lower bound every emitted pubspec declares.
///
/// `dart format` resolves a file's language version from the nearest
/// pubspec's `sdk` lower bound, so this must track the formatter's own
/// [DartFormatter.latestLanguageVersion]: a hand-typed literal below it makes
/// the next format run rewrite the tall-style bytes the emitter just wrote
/// (issue #456).
String get emittedSdkConstraint => '^${DartFormatter.latestLanguageVersion}';

/// Formats Dart [source]. Throws when the source cannot be parsed.
abstract class SourceFormatter {
  String formatDart(String source, {String? path});
}

/// [SourceFormatter] backed by `package:dart_style`.
class DartFormatterSeam implements SourceFormatter {
  const DartFormatterSeam();

  @override
  String formatDart(String source, {String? path}) {
    return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
        .format(source, uri: path);
  }
}
