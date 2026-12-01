/// The strategy seam for non-destructive AST appends.
///
/// An [AppendStrategy] is one idempotent, source-to-source transformation; the
/// [AppendExecutor] folds a list of them over a file. Concrete strategies live
/// beside this contract.
library;

/// One source-to-source append transformation.
///
/// Implementations MUST be idempotent: applying a strategy to its own output
/// changes nothing, so re-running an append never duplicates a member.
abstract interface class AppendStrategy {
  /// Returns [source] with this strategy's addition applied.
  String apply(String source);
}
