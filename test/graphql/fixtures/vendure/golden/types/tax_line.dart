import 'package:zorphy_annotation/zorphy_annotation.dart';
part 'tax_line.zorphy.dart';

@ZorphyValue()
abstract class $TaxLine {
  String get description;
  double get taxRate;
}
