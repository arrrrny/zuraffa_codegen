import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import './tax_line.dart';
part 'surcharge.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $Surcharge {
  DateTime get createdAt;
  String get description;
  String get id;
  ZfaMoney get price;
  ZfaMoney get priceWithTax;
  String? get sku;
  List<$TaxLine>? get taxLines;
  double get taxRate;
  DateTime get updatedAt;
}
