import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';

/// The principal-key value type the emitters branch on (zuraffa_codegen#400).
void main() {
  test('the scalar default is one String field named id', () {
    const key = EntityKey.scalar();

    expect(key.type, 'String');
    expect(key.components, ['id']);
    expect(key.composite, isFalse);
    expect(key.readName, 'getById');
  });

  test('a scalar key keeps the field type it is given', () {
    const key = EntityKey.scalar('int');

    expect(key.type, 'int');
    expect(key.composite, isFalse);
    expect(key.readName, 'getById');
  });

  test('two components are composite and read by key', () {
    const key = EntityKey(type: 'ListingKey', components: ['sellerId', 'sku']);

    expect(key.composite, isTrue);
    expect(key.readName, 'getByKey');
    expect(key.components, ['sellerId', 'sku']);
  });

  test('one component is never composite, whatever its type', () {
    const key = EntityKey(type: 'OrderId', components: ['orderId']);

    expect(key.composite, isFalse);
    expect(key.readName, 'getById');
  });
}
