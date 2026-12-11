import 'package:test/test.dart';

import 'fixtures/store_product/entity/product.dart';

/// The create half of the sync path (zuraffa_codegen#411).
///
/// `ZorphyPatch` models a delta between two entities, so a create has no
/// `diff(prior, next)` to compose: the store-bound repository decodes the
/// entity's own wire as a patch setting every field. These assertions pin that
/// the expression really is the full upsert form against the generated
/// `ProductPatch` the compiles-clean fixture declares.
void main() {
  test('the entity wire decodes to a full, non-empty upsert patch', () {
    const product = Product.fromTrusted(id: 'p1', name: 'Pen', price: 3);

    final patch = ProductPatch.fromWire(product.toWire()).getOrThrow();

    expect(patch.isEmpty, isFalse);
    expect(patch.toWire(), containsPair('id', 'p1'));
    expect(patch.toWire(), containsPair('name', 'Pen'));
    expect(patch.toWire(), containsPair('price', 3));
  });

  test('the create patch carries every field onto the stored row', () {
    const product = Product.fromTrusted(id: 'p1', name: 'Pen', price: 3);

    final patched = ProductPatch.fromWire(
      product.toWire(),
    ).getOrThrow().apply(
      const Product.fromTrusted(id: 'p1', name: '', price: 0),
    );

    expect(patched.name, 'Pen');
    expect(patched.price, 3);
  });

  test('diffing an entity against itself is the empty patch', () {
    const product = Product.fromTrusted(id: 'p1', name: 'Pen', price: 3);

    // The update half: an unchanged save enqueues nothing because its patch
    // is empty.
    expect(ProductPatch.diff(product, product).isEmpty, isTrue);
  });
}
