import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/dart_type_namer.dart';

void main() {
  group('fieldName (camelCase + reserved-word escapes)', () {
    test('converts snake_case, kebab-case and SCREAMING forms', () {
      expect(DartTypeNamer.fieldName('order_items'), 'orderItems');
      expect(DartTypeNamer.fieldName('product-url'), 'productUrl');
      expect(DartTypeNamer.fieldName('ORDER_ITEMS'), 'orderItems');
      expect(DartTypeNamer.fieldName('SKU'), 'sku');
      expect(DartTypeNamer.fieldName('name'), 'name');
    });

    test('escapes Dart keywords and built-in type identifiers publicly', () {
      expect(DartTypeNamer.fieldName('class'), r'class$');
      expect(DartTypeNamer.fieldName('int'), r'int$');
      expect(DartTypeNamer.fieldName('void'), r'void$');
      expect(DartTypeNamer.fieldName('list'), r'list$');
      expect(DartTypeNamer.fieldName('in'), r'in$');
      expect(DartTypeNamer.fieldName('required'), r'required$');
      expect(DartTypeNamer.fieldName('is'), r'is$');
      expect(DartTypeNamer.fieldName('get'), r'get$');
      // A reserved word never escapes into a private member: zorphy cannot
      // express a private field as a public constructor parameter (#818).
      for (final word in const ['in', 'required', 'is', 'get']) {
        expect(DartTypeNamer.fieldName(word), isNot(startsWith('_')));
      }
    });
  });

  group('className (PascalCase + built-in collisions)', () {
    test('normalizes to PascalCase', () {
      expect(DartTypeNamer.className('product'), 'Product');
      expect(DartTypeNamer.className('ORDER_ITEMS'), 'OrderItems');
      expect(DartTypeNamer.className('my_type'), 'MyType');
    });

    test('every non-alphanumeric character splits a segment', () {
      // The split character class excludes the WHOLE non-alphanumeric range,
      // digits included in the kept set — not just the separators a schema
      // usually uses.
      expect(DartTypeNamer.className('foo+bar'), 'FooBar');
      expect(DartTypeNamer.className('foo+bar_baz'), 'FooBarBaz');
    });

    test('suffixes built-in Dart type collisions with a dollar suffix', () {
      expect(DartTypeNamer.className('string'), r'String$');
      expect(DartTypeNamer.className('int'), r'Int$');
      expect(DartTypeNamer.className('function'), r'Function$');
    });
  });

  test('isReserved names the words the namer escapes', () {
    expect(DartTypeNamer.isReserved('class'), isTrue);
    expect(DartTypeNamer.isReserved('try'), isTrue);
    expect(DartTypeNamer.isReserved('USD'), isFalse);
  });
}
