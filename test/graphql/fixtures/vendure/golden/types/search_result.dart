import 'package:zorphy_annotation/zorphy_annotation.dart';

import './currency_code.dart';
import './search_result_price.dart';
import './search_result_asset.dart';
part 'search_result.zorphy.dart';

@ZorphyValue()
abstract class $SearchResult {
  List<String> get collectionIds;
  CurrencyCode get currencyCode;
  String get description;
  List<String> get facetIds;
  List<String> get facetValueIds;
  SearchResultPriceGraphqlWire get price;
  SearchResultPriceGraphqlWire get priceWithTax;
  $SearchResultAsset? get productAsset;
  String get productId;
  String get productName;
  $SearchResultAsset? get productVariantAsset;
  String get productVariantId;
  String get productVariantName;
  double get score;
  String get sku;
  String get slug;
}
