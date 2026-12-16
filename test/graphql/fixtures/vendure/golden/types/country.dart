import 'package:zorphy_annotation/zorphy_annotation.dart';

import './language_code.dart';
import './region.dart';
import './region_translation.dart';

part 'country.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $Country {
  String get code;
  DateTime get createdAt;
  Object? get customFields;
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
