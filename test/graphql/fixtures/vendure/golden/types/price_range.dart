import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
part 'price_range.zorphy.dart';

@ZorphyValue()
abstract class $PriceRange {
  ZfaMoney get max;
  ZfaMoney get min;
}
