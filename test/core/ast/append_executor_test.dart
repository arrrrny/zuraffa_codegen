import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/append_executor.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/append_strategy.dart';

/// Records every source it saw and appends [suffix] once.
class _RecordingStrategy implements AppendStrategy {
  _RecordingStrategy(this.suffix, this.seen);

  final String suffix;
  final List<String> seen;

  @override
  String apply(String source) {
    seen.add(source);
    return source.contains(suffix) ? source : '$source$suffix';
  }
}

void main() {
  group('AppendExecutor', () {
    test('applies every strategy in order, threading the source through', () {
      final seen = <String>[];
      final executor = AppendExecutor([
        _RecordingStrategy('a', seen),
        _RecordingStrategy('b', seen),
      ]);

      expect(executor.execute('x'), 'xab');
      // The second strategy received the FIRST strategy's output.
      expect(seen, ['x', 'xa']);
    });

    test('an empty strategy list is the identity', () {
      const executor = AppendExecutor([]);
      expect(executor.execute('unchanged'), 'unchanged');
    });

    test('is idempotent whenever every strategy is', () {
      final seen = <String>[];
      final executor = AppendExecutor([
        _RecordingStrategy('a', seen),
        _RecordingStrategy('b', seen),
      ]);

      final once = executor.execute('x');
      final twice = executor.execute(once);
      expect(twice, once);
    });

    test('exposes its strategies in the order given', () {
      final first = _RecordingStrategy('a', []);
      final second = _RecordingStrategy('b', []);
      final executor = AppendExecutor([first, second]);
      expect(executor.strategies, [first, second]);
    });
  });
}
