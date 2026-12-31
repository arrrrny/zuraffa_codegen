import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/type_reference_names.dart';

void main() {
  group('TypeReferenceNames.extract', () {
    test(
      'extracts a \$Entity Zorphy archetype reference — the reported defect: '
      'the old regex dropped the leading \$ and lost the import',
      () {
        expect(
          TypeReferenceNames.extract('\$Archetype'),
          contains('\$Archetype'),
        );
        expect(
          TypeReferenceNames.extract('List<\$Archetype>'),
          contains('\$Archetype'),
        );
        expect(
          TypeReferenceNames.extract('Future<Map<String, \$Entity>>'),
          contains('\$Entity'),
        );
      },
    );

    test('extracts a _Private type reference — the old regex dropped the '
        'leading _', () {
      expect(TypeReferenceNames.extract('_Private'), contains('_Private'));
      expect(
        TypeReferenceNames.extract('List<_Private>'),
        contains('_Private'),
      );
    });

    test('extracts a real multi-uppercase type', () {
      expect(
        TypeReferenceNames.extract('NavigationState?'),
        contains('NavigationState'),
      );
      expect(
        TypeReferenceNames.extract('Map<String, Money>'),
        contains('Money'),
      );
      expect(
        TypeReferenceNames.extract('Result<T, AppFailure>'),
        contains('AppFailure'),
      );
      expect(
        TypeReferenceNames.extract('Result<T, AppFailure>'),
        contains('Result'),
      );
    });

    test('does not pull dart:core built-ins', () {
      final names = TypeReferenceNames.extract('Map<String, NavigationState>');
      expect(names, isNot(contains('String')));
      expect(names, isNot(contains('Map')));
      expect(names, contains('NavigationState'));
      final scalars = TypeReferenceNames.extract('int');
      expect(scalars, isEmpty);
      expect(TypeReferenceNames.extract('String'), isEmpty);
      expect(TypeReferenceNames.extract('List<int>'), isEmpty);
    });

    test('does not pull generic type parameters T/K/E', () {
      expect(TypeReferenceNames.extract('List<T>'), isEmpty);
      expect(TypeReferenceNames.extract('Map<K, int>'), isEmpty);
      expect(TypeReferenceNames.extract('T'), isEmpty);
      final result = TypeReferenceNames.extract('Result<T, AppFailure>');
      expect(result, isNot(contains('T')));
      expect(result, contains('AppFailure'));
    });

    test('keeps a type parameter the caller accounts for as a real type', () {
      expect(
        TypeReferenceNames.extract('List<T>', knownType: {'T'}),
        contains('T'),
      );
    });

    test('nested generics yield each named type once, real types kept', () {
      final names = TypeReferenceNames.extract('Map<String, List<_Inner>>');
      expect(names.where((n) => n == '_Inner').length, 1);
      expect(names, contains('_Inner'));
      expect(names, isNot(contains('String')));
      expect(names, isNot(contains('Map')));
      expect(names, isNot(contains('List')));
    });

    test('returns nothing for an empty or blank type', () {
      expect(TypeReferenceNames.extract(''), isEmpty);
      expect(TypeReferenceNames.extract('   '), isEmpty);
    });
  });
}
