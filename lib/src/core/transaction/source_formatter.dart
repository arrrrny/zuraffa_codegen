/// The formatting seam [GenerationTransaction] commits through.
///
/// Generated Dart is never written unformatted: a transaction formats every
/// `.dart` payload first, and a payload that cannot be parsed aborts the
/// whole batch. [DartFormatterSeam] is the only implementation the kernel
/// ships; tests substitute a fake so they never pay a real format.
library;

import 'package:dart_style/dart_style.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Formats Dart [source]. Throws when the source cannot be parsed.
abstract class SourceFormatter {
  String formatDart(String source, {String? path});
}

/// [SourceFormatter] backed by `package:dart_style`.
class DartFormatterSeam implements SourceFormatter {
  const DartFormatterSeam();

  @override
  String formatDart(String source, {String? path}) {
    return DartFormatter(
      languageVersion: sdkLanguageVersion(emittedSdkConstraint),
    ).format(source, uri: path);
  }
}
