import 'package:zorphy_annotation/zorphy_annotation.dart';

import './language_code.dart';

part 'region_translation.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $RegionTranslation {
  DateTime get createdAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get updatedAt;
}
