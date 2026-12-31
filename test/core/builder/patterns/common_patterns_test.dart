import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';

/// The paired suite for `lib/src/core/builder/patterns/common_patterns.dart`.
///
/// Both patterns fail silently when they fail: a dropped parameter list still
/// emits a compilable method, and an `ArgumentError` with its arguments
/// shuffled still throws. So each is asserted by its shape, not by "it threw".
void main() {
  group('CommonPatterns.copyWithMethod', () {
    test('emits one nullable named parameter per field', () {
      final method = CommonPatterns.copyWithMethod(
        returnType: 'User',
        fields: const [
          PatternField(name: 'id', type: 'String'),
          PatternField(name: 'age', type: 'int'),
        ],
      );

      expect(method.optionalParameters, hasLength(2));
      expect(method.optionalParameters.map((p) => (p.name, p.named)), [
        ('id', true),
        ('age', true),
      ]);
      expect(method.optionalParameters.first.type?.symbol, 'String?');
      expect(method.optionalParameters.last.type?.symbol, 'int?');
    });

    test('an already-nullable field is not double-optional', () {
      final method = CommonPatterns.copyWithMethod(
        returnType: 'User',
        fields: const [
          PatternField(name: 'note', type: 'String?'),
          PatternField(name: 'id', type: 'String'),
        ],
      );
      expect(
        method.optionalParameters.first.type?.symbol,
        'String?',
      ); // not 'String??'
      expect(method.optionalParameters.last.type?.symbol, 'String?');
    });
  });

  group('CommonPatterns.fieldsClass', () {
    test('a field without an assignment is a stated ArgumentError', () {
      expect(
        () => CommonPatterns.fieldsClass(
          name: 'UserFields',
          entityType: 'User',
          fields: const [PatternField(name: 'id', type: 'String')],
        ),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.invalidValue, 'invalidValue', 'id')
              .having((e) => e.name, 'name', 'field')
              .having(
                (e) => e.message,
                'message',
                'fieldsClass requires an assignment for each field',
              ),
        ),
      );
    });
  });
}
