import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'product.zorphy.dart';

/// Product entity
@ZorphyEntity(principalKey: #id)
abstract class $Product {
  String get id;
  String get name;
  int get price;
}
