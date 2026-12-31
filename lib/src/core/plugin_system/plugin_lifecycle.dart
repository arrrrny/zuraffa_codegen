/// Plugin lifecycle stages plus the validation verdict they report into.
library;

/// Where in a plugin's life an event is being delivered.
enum PluginLifecycleStage { validate, plan, generate, verify }

/// The verdict of one validation.
///
/// Reasons are collected rather than short-circuited, so one run reports
/// every problem instead of making the operator fix them one at a time.
class ValidationResult {
  const ValidationResult._(this.isValid, this.message, this.reasons);

  /// Nothing to report.
  factory ValidationResult.success([String? message]) =>
      ValidationResult._(true, message, const []);

  /// One or more problems, each with its own line.
  factory ValidationResult.failure(List<String> reasons, [String? message]) =>
      ValidationResult._(false, message, List.unmodifiable(reasons));

  /// Whether the decorated run may continue.
  final bool isValid;

  /// An optional one-line summary.
  final String? message;

  /// Every problem found, in the order reported.
  final List<String> reasons;

  /// Combine this result with [other], keeping every reason from both.
  ValidationResult merge(ValidationResult other) {
    final merged = <String>[...reasons, ...other.reasons];
    final summary = message ?? other.message;
    // An empty reason list is not the same as a valid result: a failure with
    // no reasons (a message-only verdict) must not merge into a success.
    if (isValid && other.isValid && merged.isEmpty) {
      return ValidationResult.success(summary);
    }
    return ValidationResult.failure(merged, summary);
  }
}
