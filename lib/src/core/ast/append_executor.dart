/// Folds a list of [AppendStrategy] transformations over a source file.
///
/// The executor is the single place an AST merge is run: it applies each
/// strategy in order, threading the source through, so the whole merge is
/// idempotent whenever every strategy is.
library;

import 'strategies/append_strategy.dart';

/// Runs a sequence of append strategies over Dart source text.
class AppendExecutor {
  /// The strategies to apply, in order.
  final List<AppendStrategy> strategies;

  /// Creates an executor over [strategies].
  const AppendExecutor(this.strategies);

  /// Applies every strategy to [source] and returns the merged result.
  ///
  /// Because each [AppendStrategy] is idempotent, executing the same executor
  /// twice over its own output is a no-op the second time.
  String execute(String source) {
    var current = source;
    for (final strategy in strategies) {
      current = strategy.apply(current);
    }
    return current;
  }
}
