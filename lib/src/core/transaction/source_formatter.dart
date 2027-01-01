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

  /// The single shared [DartFormatter] for every [formatDart] call (issue
  /// #2306), formatted at the emitted SDK floor — [sdkLanguageVersion] of
  /// [emittedSdkConstraint], the #2054 construction, NOT
  /// [DartFormatter.latestLanguageVersion] (which would revert #2054). The
  /// formatter is immutable after construction and `format` does not mutate it,
  /// so one instance is safe to reuse across calls; the per-call `uri` for
  /// diagnostics is still forwarded to `format`, so error messages keep their
  /// path.
  static final DartFormatter _formatter = DartFormatter(
    languageVersion: sdkLanguageVersion(emittedSdkConstraint),
  );

  @override
  String formatDart(String source, {String? path}) {
    return _formatter.format(source, uri: path);
  }
}
