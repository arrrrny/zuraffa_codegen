import 'package:zuraffa/zuraffa.dart';

import '../entities/product/product.dart';
import '../intents/product_intents.dart';

class GetProductUseCase {
  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) async => Result<Product, AppFailure>.ok(
    Product.fromTrusted(id: intent.id, name: 'product', price: 0),
  );
}
