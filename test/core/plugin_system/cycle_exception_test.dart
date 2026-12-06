import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/cycle_exception.dart';

void main() {
  test('exposes the cycle as an unmodifiable list', () {
    final exception = CycleException<int>([1, 2, 3]);

    expect(exception.cycle, [1, 2, 3]);
    expect(() => exception.cycle.add(4), throwsUnsupportedError);
  });

  test('is an Exception', () {
    expect(CycleException<String>(['a']), isA<Exception>());
  });

  test('toString names each node in the cycle', () {
    final text = CycleException<String>(['a', 'b']).toString();

    expect(text, contains('A cycle was detected'));
    expect(text, contains('* a'));
    expect(text, contains('* b'));
  });
}
