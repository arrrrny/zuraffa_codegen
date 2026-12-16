import 'package:zorphy_annotation/zorphy_annotation.dart';
part 'string_operators.zorphy.dart';

@ZorphyValue()
abstract class $StringOperators {
  String? get contains;
  String? get eq;
  @ZorphyField(wireName: 'in')
  List<String>? get in$;
  bool? get isNull;
  String? get notContains;
  String? get notEq;
  List<String>? get notIn;
  String? get regex;
}
