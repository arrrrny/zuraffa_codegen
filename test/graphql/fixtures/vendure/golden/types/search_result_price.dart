import 'package:zorphy_annotation/zorphy_annotation.dart';

import './price_range.dart';
import './single_price.dart';
part 'search_result_price.zorphy.dart';

@ZorphyUnion()
abstract class $SearchResultPrice implements SearchResultPriceGraphqlWire {}

abstract interface class SearchResultPriceGraphqlWire {
  static ZorphyBoundaryResult<SearchResultPriceGraphqlWire> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) => decodeSearchResultPriceFromGraphqlWire(wire);

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
}

@ZorphyValue()
abstract class $SearchResultPrice$PriceRange implements $SearchResultPrice {
  $PriceRange get priceRange;
}

@ZorphyValue()
abstract class $SearchResultPrice$SinglePrice implements $SearchResultPrice {
  $SinglePrice get singlePrice;
}

ZorphyBoundaryResult<SearchResultPrice> decodeSearchResultPriceFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'PriceRange':
      return PriceRange.fromWire(wire).fold(
        (value) => BoundaryOk<SearchResultPrice>(
          SearchResultPricePriceRange.fromTrusted(priceRange: value),
        ),
        (error) => BoundaryErr<SearchResultPrice>(
          targetType: 'SearchResultPrice',
          violations: error.violations,
        ),
      );
    case 'SinglePrice':
      return SinglePrice.fromWire(wire).fold(
        (value) => BoundaryOk<SearchResultPrice>(
          SearchResultPriceSinglePrice.fromTrusted(singlePrice: value),
        ),
        (error) => BoundaryErr<SearchResultPrice>(
          targetType: 'SearchResultPrice',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<SearchResultPrice>(
        targetType: 'SearchResultPrice',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of SearchResultPrice',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
