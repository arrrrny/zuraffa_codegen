import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/cycle_exception.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/topological_sort.dart';

void main() {
  test('orders every node after the nodes it depends on', () {
    // a -> b -> c means a must come before b, b before c.
    final result = topologicalSort<int>(
      [1, 2, 3],
      (node) => <int, List<int>>{
        1: [2],
        2: [3],
        3: [],
      }[node]!,
    );

    expect(result, [1, 2, 3]);
  });

  test('keeps independent nodes and respects dependency order', () {
    final result = topologicalSort<String>(
      ['a', 'b', 'c'],
      (node) => <String, List<String>>{
        'a': ['b'],
        'b': [],
        'c': [],
      }[node]!,
    );

    expect(result.indexOf('a'), lessThan(result.indexOf('b')));
    expect(result, containsAll(['a', 'b', 'c']));
  });

  test('throws a CycleException when the graph is cyclical', () {
    expect(
      () => topologicalSort<int>(
        [1, 2],
        (node) => <int, List<int>>{
          1: [2],
          2: [1],
        }[node]!,
      ),
      throwsA(isA<CycleException<int>>()),
    );
  });

  test('secondarySort breaks ties by the comparator', () {
    final result = topologicalSort<int>(
      [3, 1, 2],
      (node) => const <int>[],
      secondarySort: (a, b) => a.compareTo(b),
    );

    expect(result, [1, 2, 3]);
  });

  test('secondarySort still throws on a cycle', () {
    expect(
      () => topologicalSort<int>(
        [1, 2],
        (node) => <int, List<int>>{
          1: [2],
          2: [1],
        }[node]!,
        secondarySort: (a, b) => a.compareTo(b),
      ),
      throwsA(isA<CycleException<int>>()),
    );
  });

  test(
    'CycleException reports only the cycle slice, not the full DFS stack',
    () {
      // a -> b -> c -> b: the cycle is b <-> c and 'a' only leads into it.
      // The DFS visits the last node first, so passing the nodes with 'a' last
      // puts 'a' on the ancestor stack when the b<->c cycle closes. Before the
      // fix the exception carries the whole [a, b, c] stack; after the fix it
      // carries just the cycle [b, c].
      expect(
        () => topologicalSort<String>(
          ['b', 'c', 'a'],
          (node) => <String, List<String>>{
            'a': ['b'],
            'b': ['c'],
            'c': ['b'],
          }[node]!,
        ),
        throwsA(
          isA<CycleException<String>>().having((e) => e.cycle, 'cycle', [
            'b',
            'c',
          ]),
        ),
      );
    },
  );
}
