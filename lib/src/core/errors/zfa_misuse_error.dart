/// The one error type for runtime misuse of the `zfa` surfaces.
///
/// A raw [StateError] tells an agent *that* something is wrong but never
/// *how to fix it*. [ZfaMisuseError] makes the remediation mandatory: there
/// is no constructor without a [fixHint], and [toString] renders the hint as
/// the same `--> fix:` line the CLI exit protocol uses, so an agent parsing
/// output gets an actionable next step instead of a bare stack frame.
library;

/// A runtime misuse of a `zfa` API, carrying a mandatory remediation hint.
class ZfaMisuseError implements Exception {
  /// A misuse with [message] describing the problem and [fixHint] the fix.
  ///
  /// [fixHint] is required: a misuse error without a remediation is the raw
  /// [StateError] this type exists to replace.
  const ZfaMisuseError(this.message, {required this.fixHint});

  /// What went wrong, in one line.
  final String message;

  /// The concrete next step that resolves the misuse.
  final String fixHint;

  @override
  String toString() => 'ZfaMisuseError: $message\n--> fix: $fixHint';
}
