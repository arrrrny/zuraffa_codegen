import 'package:zorphy_annotation/zorphy_annotation.dart';

import './language_code.dart';
import './region_translation.dart';

part 'region.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $Region {
  String get code;
  DateTime get createdAt;
  bool get enabled;
  String get id;
  LanguageCode get languageCode;
  String get name;
  $Region? get parent;
  String? get parentId;
  List<$RegionTranslation> get translations;
  String get type;
  DateTime get updatedAt;
}
