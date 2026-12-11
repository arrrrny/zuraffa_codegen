import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/strategies/method_append_strategy.dart';

void main() {
  const source = '''
class User {
  final String name;

  User(this.name);
}
''';

  group('MethodAppendStrategy', () {
    test('adds the method to the target class', () {
      const strategy = MethodAppendStrategy(
        className: 'User',
        methodName: 'age',
        methodSource: 'int age() => 1;',
      );
      final out = strategy.apply(source);
      expect(out, contains('int age() => 1;'));
      expect(out, contains('User(this.name);'));
    });

    test('is idempotent once the method is declared', () {
      const strategy = MethodAppendStrategy(
        className: 'User',
        methodName: 'age',
        methodSource: 'int age() => 2;',
      );
      final once = strategy.apply(source);
      expect(strategy.apply(once), once);
    });

    test('returns the source unchanged when the class is missing', () {
      const strategy = MethodAppendStrategy(
        className: 'Missing',
        methodName: 'age',
        methodSource: 'int age() => 1;',
      );
      expect(strategy.apply(source), source);
    });
  });
}
