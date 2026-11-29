import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

void main() {
  test('tdd_verify library is importable', () {
    expect(Verdict.values, isNotEmpty);
    expect(parseModifiers(const ['quick']).quick, isTrue);
  });
}
