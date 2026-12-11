import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/append_executor.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/append_strategy.dart';

/// A minimal implementation: proves the interface is implementable with just
/// [apply].
class _UpperStrategy implements AppendStrategy {
  const _UpperStrategy();

  @override
  String apply(String source) => source.toUpperCase();
}

void main() {
  group('AppendStrategy', () {
    test('is implementable with a single apply method', () {
      const strategy = _UpperStrategy();
      expect(strategy.apply('abc'), 'ABC');
    });

    test('folds through AppendExecutor as an idempotent transformation', () {
      final executor = AppendExecutor([const _UpperStrategy()]);
      final once = executor.execute('abc');
      expect(once, 'ABC');
      expect(executor.execute(once), once);
    });
  });
}
